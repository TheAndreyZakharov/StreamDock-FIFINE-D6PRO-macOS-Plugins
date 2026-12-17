"""Pass synthetic EventKit snapshots through the native plugin, not a user's calendars."""
from datetime import datetime, timedelta, timezone
from io import BytesIO
import json
from pathlib import Path
import sys
import tempfile
from time import monotonic

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests"))
from PIL import Image
from protocol import emit, handshake, png, receive, run, wait

bundle = next((ROOT / "plugins/calendar").glob("*.sdPlugin"))
manifest = json.loads((bundle / "manifest.json").read_text())
now = datetime.now().astimezone()
tomorrow = (now + timedelta(days=1)).replace(hour=10, minute=0, second=0, microsecond=0)
def stamp(d): return d.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
data = {
    "eventsAuthorized": True, "eventsState": "ready",
    "remindersAuthorized": True, "remindersState": "timeout", "completedState": "ready",
    "eventSources": [{"id":"fixture-work","name":"Fixture work","color":"#ff2200"},
                     {"id":"fixture-study","name":"Fixture study","color":"#00dd33"}],
    "reminderSources":[{"id":"fixture-list","name":"Fixture list"}],
    "events": [
        {"id": "meeting", "source": "fixture-work", "title": "Fixture meeting",
         "start": stamp(tomorrow), "end": stamp(tomorrow+timedelta(minutes=30)), "allDay": False},
        {"id":"class","source":"fixture-study","title":"Fixture class",
         "start":stamp(tomorrow+timedelta(hours=2)),"end":stamp(tomorrow+timedelta(hours=3)),"allDay":False},
    ],
    "reminders": [], "completedReminders": [],
}

def check(sock, manifest):
    handshake(sock)
    action = next(x["UUID"] for x in manifest["Actions"] if x["UUID"].endswith(".tomorrow"))
    emit(sock, action, "fixture", "willAppear", settings={})
    deadline = monotonic() + 8
    while monotonic() < deadline:
        record = receive(sock)
        if record.get("event") == "sendToPropertyInspector" and record.get("context") == "fixture":
            snapshot = record["payload"]
            if snapshot.get("eventsState") == "ready":
                assert snapshot["eventsAuthorized"] is True
                assert snapshot["remindersState"] == "timeout"
                assert snapshot["eventSources"] == data["eventSources"]
                assert "events" not in snapshot and "reminders" not in snapshot, "do not disclose records to inspector"
                break
    else:
        raise AssertionError("No fixture status from native Calendar")
    def preview(**settings):
        emit(sock, action, "fixture", "didReceiveSettings", settings=settings)
        emit(sock, action, "fixture", "sendToPlugin", requestPreview=True)
        return png(wait(sock, "fixture", "sendToPropertyInspector", "keyPreview")["keyPreview"])
    assert preview(content="events") != preview(content="tasks"), "available event count differs from reminder timeout"
    assert preview(content="events") != preview(content="events", eventSources=[]), "selected calendar cannot be treated as all"
    assert preview(content="events", tomorrowDisplay="schedule") != preview(content="events", tomorrowDisplay="schedule", showFirstTitle=True)

    def edges(data):
        pixels = Image.open(BytesIO(data)).convert("RGB")
        return [pixels.getpixel((x, y)) for x in range(126) for y in range(126)
                if ((3 <= x <= 7 or 118 <= x <= 122) and 25 <= y <= 100)
                or ((3 <= y <= 7 or 118 <= y <= 122) and 25 <= x <= 100)]
    def channels(edge):
        red = sum(r > 205 and g < 80 and b < 65 for r,g,b in edge)
        green = sum(g > 170 and r < 70 and b < 100 for r,g,b in edge)
        return red, green

    mixed = channels(edges(preview(content="events")))
    keep_work = channels(edges(preview(content="events",eventSources=["fixture-work"])))
    disabled = channels(edges(preview(content="events",showCalendarColor=False)))
    assert mixed[0] > 50 and mixed[1] > 50, f"both source colors must be visible: {mixed}"
    assert keep_work[0] > 120 and keep_work[1] == 0, f"unselected source color must disappear: {keep_work}"
    assert disabled == (0,0), f"border must be toggleable: {disabled}"

with tempfile.TemporaryDirectory(dir=ROOT / "dist") as home:
    (Path(home) / "calendar-fixture.json").write_text(json.dumps(data))
    run(bundle, manifest, home, check)
print("Calendar native: selected counts, first-event privacy, source-colored borders and partial timeout rendered; no user account accessed")

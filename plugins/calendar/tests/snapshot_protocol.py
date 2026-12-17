"""Pass synthetic EventKit snapshots through the native plugin, not a user's calendars."""
from datetime import datetime, timedelta, timezone
import json
from pathlib import Path
import sys
import tempfile
from time import monotonic

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests"))
from protocol import emit, handshake, png, receive, run, wait

bundle = next((ROOT / "plugins/calendar").glob("*.sdPlugin"))
manifest = json.loads((bundle / "manifest.json").read_text())
now = datetime.now().astimezone()
tomorrow = (now + timedelta(days=1)).replace(hour=10, minute=0, second=0, microsecond=0)
def stamp(d): return d.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
data = {
    "eventsAuthorized": True, "eventsState": "ready",
    "remindersAuthorized": True, "remindersState": "timeout", "completedState": "ready",
    "eventSources": [{"id":"fixture-work","name":"Fixture calendar"}],
    "reminderSources":[{"id":"fixture-list","name":"Fixture list"}],
    "events": [
        {"id": "meeting", "source": "fixture-work", "title": "Fixture meeting",
         "start": stamp(tomorrow), "end": stamp(tomorrow+timedelta(minutes=30)), "allDay": False},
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

with tempfile.TemporaryDirectory(dir=ROOT / "dist") as home:
    (Path(home) / "calendar-fixture.json").write_text(json.dumps(data))
    run(bundle, manifest, home, check)
print("Calendar native: selected counts, first-event privacy, and partial timeout rendered; no user account accessed")

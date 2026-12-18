"""Pass synthetic EventKit snapshots through the native plugin, not a user's calendars."""
import argparse
from datetime import datetime, timedelta, timezone
from io import BytesIO
import json
from pathlib import Path
import sys
import tempfile
from time import monotonic

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests"))
from PIL import Image, ImageChops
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

def close_sdk(sock):
    # Finish the close handshake rather than closing a TCP socket with
    # queued unread PNG/status frames, which can replace the close with a
    # reset before URLSession sees it.
    sock.sendall(b"\x88\x02\x03\xe8")
    deadline = monotonic() + 8
    while True:
        remaining = deadline - monotonic()
        assert remaining > 0, "Calendar did not close the SDK connection"
        sock.settimeout(remaining)
        if not sock.recv(65536):
            return


def await_event_read(sock, key, after):
    deadline = monotonic() + 7
    while monotonic() < deadline:
        row = receive(sock)
        if row.get("context") == key and row.get("event") == "sendToPropertyInspector":
            if row["payload"].get("eventsReadAt", 0) > after:
                return
    raise AssertionError("Calendar did not refetch names after opt-in")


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
    concealed = preview(content="events", tomorrowDisplay="schedule")
    emit(sock, action, "fixture", "didReceiveSettings",
         settings={"content":"events","tomorrowDisplay":"schedule","showFirstTitle":True})
    await_event_read(sock, "fixture", snapshot["eventsReadAt"])
    emit(sock, action, "fixture", "sendToPlugin", requestPreview=True)
    revealed = png(wait(sock, "fixture", "sendToPropertyInspector", "keyPreview")["keyPreview"])
    assert concealed != revealed, "opted-in event title still not displayed after its own fetch"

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
    close_sdk(sock)

def decode(value):
    return Image.open(BytesIO(png(value))).convert("RGB")


def picture(sock, action, key):
    emit(sock, action, key, "sendToPlugin", requestPreview=True)
    return decode(wait(sock, key, "sendToPropertyInspector", "keyPreview")["keyPreview"])


def lit(frame, box):
    return sum(min(pixel) >= 215 for pixel in frame.crop(box).getdata())


def title_check(sock, manifest, fixture, capture, variants):
    handshake(sock)
    actions = {a["UUID"].rsplit(".", 1)[1]: a["UUID"] for a in manifest["Actions"]}
    anchor_action = actions["overview"]
    anchor_settings = {"appearance": {"motion":"off", "title":"UNCHANGED"}}
    emit(sock, anchor_action, "anchor", "willAppear", settings=anchor_settings)
    status = wait(sock, "anchor", "sendToPropertyInspector", "eventsState")
    assert status["error"] == bool(fixture.get("error"))
    assert status["eventsState"] == fixture.get("eventsState", "failed" if fixture.get("error") else "unknown")
    assert not any(k in status for k in ("events", "reminders", "completedReminders"))
    anchor = picture(sock, anchor_action, "anchor")

    for name, variant, settings in variants:
        action = actions[name]
        key = name + "-" + variant
        appearance = {"motion":"off", "size":120}
        settings = dict(settings, appearance=appearance)
        requested_name = (name == "next" and settings.get("privateTitle") is not True or
                          name == "tomorrow" and settings.get("showFirstTitle") is True)
        can_load_name = requested_name and fixture.get("eventsAuthorized") is True
        if can_load_name:
            emit(sock, anchor_action, "anchor", "sendToPlugin", requestStatus=True)
            previous_check = wait(sock, "anchor", "sendToPropertyInspector", "eventsReadAt")["eventsReadAt"]
        emit(sock, action, key, "willAppear", settings=settings)
        if can_load_name:
            await_event_read(sock, key, previous_check)
            on = picture(sock, action, key)
        else:
            on = decode(wait(sock, key, "setImage")["image"])
        emit(sock, action, key, "didReceiveSettings", settings=dict(settings, appearance=dict(appearance, showTitle=True)))
        explicit = decode(wait(sock, key, "setImage")["image"])
        assert not ImageChops.difference(on, explicit).getbbox(), ("legacy default not ON", key)
        assert lit(on, (24, 8, 102, 24)) > 28, ("heading absent", key)

        custom = dict(appearance, showTitle=True, title="CUSTOM HEADING")
        emit(sock, action, key, "didReceiveSettings", settings=dict(settings, appearance=custom))
        titled = decode(wait(sock, key, "setImage")["image"])
        assert ImageChops.difference(titled.crop((15,8,111,24)), on.crop((15,8,111,24))).getbbox(), key

        disabled = dict(custom, showTitle=False)
        saved = dict(settings, appearance=disabled)
        emit(sock, action, key, "sendToPlugin", settings={"appearance":disabled})
        assert wait(sock, key, "setSettings") == saved
        off = decode(wait(sock, key, "setImage")["image"])
        assert off.size == (126, 126)
        assert all(off.getpixel(p) == (0,0,0) for p in ((0,0),(125,0),(0,125),(125,125)))
        body = (12, 43, 114, 101)
        assert ImageChops.difference(off.crop(body), on.crop(body)).getbbox(), ("nothing reflowed", key)
        assert lit(off, (12, 43, 114, 82)) > 35, ("missing enlarged data", key)
        assert lit(off, (12, 102, 114, 115)) > 10, ("status/label cut off", key)
        # Neither the edit nor a reconnect may clear the per-key setting.
        assert not ImageChops.difference(off, picture(sock, action, key)).getbbox(), key
        assert not ImageChops.difference(anchor, picture(sock, anchor_action, "anchor")).getbbox(), key
        if can_load_name:
            emit(sock, anchor_action, "anchor", "sendToPlugin", requestStatus=True)
            previous_check = wait(sock, "anchor", "sendToPropertyInspector", "eventsReadAt")["eventsReadAt"]
        emit(sock, action, key, "willDisappear")
        emit(sock, action, key, "willAppear", settings=saved)
        if can_load_name:
            await_event_read(sock, key, previous_check)
            restored = picture(sock, action, key)
        else:
            restored = decode(wait(sock, key, "setImage")["image"])
        assert not ImageChops.difference(off, restored).getbbox(), ("not restored", key)
        emit(sock, action, key, "didReceiveSettings", settings=dict(saved, appearance=dict(disabled, title="OTHER")))
        without = decode(wait(sock, key, "setImage")["image"])
        assert not ImageChops.difference(off, without).getbbox(), ("custom title leaked", key)

        if key in {"tomorrow-schedule", "next-both"}:
            privacy = {"showFirstTitle":False} if name == "tomorrow" else {"privateTitle":True}
            emit(sock, action, key, "didReceiveSettings", settings=dict(saved, **privacy))
            private = decode(wait(sock, key, "setImage")["image"])
            delta = ImageChops.difference(off, private).getbbox()
            assert delta and delta[1] >= 61 and delta[3] <= 94, ("privacy no longer separate", key, delta)

        if key in {"today-split", "tomorrow-split", "overview-days", "overview-week", "overview-custom"}:
            assert lit(off,(83,50,109,66)) > 15 and lit(off,(83,75,109,93)) > 15, ("number column clipped",key)
        if key == "tomorrow-count":
            border = [(4, y) for y in range(35, 91)] + [(121,y) for y in range(35,91)]
            assert any(max(off.getpixel(p))>100 for p in border)
            assert all(off.getpixel(p) == on.getpixel(p) for p in border), "source colors changed"
        if capture:
            on.save(capture / f"calendar-{key}-on.png")
            off.save(capture / f"calendar-{key}-off.png")
        emit(sock, action, key, "willDisappear")


    # End the WebSocket explicitly rather than racing pending status frames.
    close_sdk(sock)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--capture", type=Path)
    args = parser.parse_args()
    if args.capture:
        args.capture.mkdir(parents=True,exist_ok=True)

    with tempfile.TemporaryDirectory(prefix="fifine-calendar-") as home:
        (Path(home) / "calendar-fixture.json").write_text(json.dumps(data))
        run(bundle, manifest, home, check)
    # Known synthetic appointments and tasks. Keep the first timed appointment
    # well clear of a countdown second boundary during the short SDK checks.
    today = now.replace(hour=12,minute=0,second=30,microsecond=0)
    next_event = (now+timedelta(days=1,minutes=5,seconds=30))
    ready = dict(data, remindersState="ready", reminderSources=[dict(data["reminderSources"][0],color="#3344ff")])
    ready["events"] = [
        {"id":"today","source":"fixture-work","title":"Today's Example","start":stamp(today),
         "end":stamp(today+timedelta(minutes=30)),"allDay":False},
        *data["events"],
        {"id":"long","source":"fixture-study","title":"Fixture longest private name",
         "start":stamp(next_event),"end":stamp(next_event+timedelta(hours=1)),"allDay":False},
        {"id":"allDay","source":"fixture-study","title":"All-day fixture","start":stamp(tomorrow.replace(hour=0)),
         "end":stamp(tomorrow.replace(hour=0)+timedelta(days=1)),"allDay":True}
    ]
    ready["reminders"] = [{"id":"today","source":"fixture-list","due":stamp(today)},
                          {"id":"future","source":"fixture-list","due":stamp(tomorrow)}]
    ready["completedReminders"] = [{"id":"done","source":"fixture-list","completed":stamp(today)}]
    variants = [
        ("today","count",{"todayMode":"total"}),
        ("today","split",{"todayMode":"total","todayDisplay":"split"}),
        ("today","progress",{"todayDisplay":"progress"}),
        ("tomorrow","count",{"allDay":True}),
        ("tomorrow","split",{"tomorrowDisplay":"split"}),
        ("tomorrow","schedule",{"tomorrowDisplay":"schedule","showFirstTitle":True}),
        ("next","both",{"eventSources":["fixture-study"]}),
        ("next","countdown",{"nextDisplay":"countdown","privateTitle":True}),
        ("next","none",{"eventSources":[]}),
        ("reminders","count",{"reminderMode":"all"}),
        ("reminders","next",{"reminderMode":"next"}),
        ("reminders","done",{"reminderMode":"completed"}),
        ("overview","days",{}),
        ("overview","week",{"overviewMode":"week"}),
        ("overview","deadline",{"overviewMode":"deadline"}),
        ("overview","custom",{"overviewMode":"custom","customDate":tomorrow.strftime("%Y-%m-%d")}),
    ]
    for fixture, checks in (
        (ready,variants),
        (data,[("tomorrow","partial",{"showFirstTitle":True}),("reminders","timeout",{})]),
        ({"error":True},[("overview","helper-error",{})]),
        ({"eventsState":"denied","remindersState":"denied"},[("today","denied",{})]),
    ):
        with tempfile.TemporaryDirectory(prefix="fifine-calendar-title-") as home:
            (Path(home) / "calendar-fixture.json").write_text(json.dumps(fixture))
            run(bundle, manifest, home, lambda sock,m:title_check(sock,m,fixture,args.capture,checks))
    print("Calendar native: 5 action title reflows, mixed sources, privacy, partial/error states and previews; no EventKit account accessed.")


if __name__ == "__main__":
    main()

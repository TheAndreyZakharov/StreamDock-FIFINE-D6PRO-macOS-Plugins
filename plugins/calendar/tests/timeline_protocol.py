"""Native offline tests for the two-day timeline and calendar source diagnostics."""
import json
from datetime import datetime, timedelta, timezone
from io import BytesIO
from pathlib import Path
import sys
import tempfile

from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests"))
from protocol import emit, handshake, png, run, wait

BUNDLE, = (ROOT / "plugins/calendar").glob("*.sdPlugin")
MANIFEST = json.loads((BUNDLE / "manifest.json").read_text())
ACTIONS = {a["UUID"].rsplit(".", 1)[1]: a["UUID"] for a in MANIFEST["Actions"]}
TODAY = datetime.now().astimezone().replace(hour=0,minute=0,second=0,microsecond=0)
TOMORROW = TODAY + timedelta(days=1)
RED = (255,34,0)
BLUE = (51,68,255)
GREEN = (0,221,51)
ASSETS = [("red","#ff2200"),("blue","#3344ff"),("green","#00dd33")]
BASE = {"overviewMode":"timeline","appearance":{"motion":"off","showTitle":False},"showCalendarColor":False}


def row(kind, day, start, end, *, title, all_day=False):
    def iso(value):
        return value.astimezone(timezone.utc).isoformat()
    return {"id":title,"source":kind,"title":title,"start":iso(day+timedelta(minutes=start)),
            "end":iso(day+timedelta(minutes=end)),"allDay":all_day}


def snapshot(titles):
    return {"eventsAuthorized":True,"eventsState":"ready","eventTitlesIncluded":True,
            "eventSources":[{"id":id,"name":"Fixture source "+id,"color":color} for id,color in ASSETS],
            "events":[row("red", TODAY, 570,690,title=titles[0]),row("blue", TODAY, 615,720,title=titles[1]),
                      row("red", TODAY, 1380,1530,title=titles[2]),row("blue", TOMORROW, 930,1065,title=titles[3]),
                      row("green", TOMORROW,0,1440,title=titles[4],all_day=True)],
            "remindersAuthorized":True,"remindersState":"ready","completedState":"ready",
            "reminderSources":[{"id":"fixture-list","name":"Fixture list"}],"reminders":[],"completedReminders":[]}


def image(uri):
    return Image.open(BytesIO(png(uri))).convert("RGB")


def preview(sock, action, ctx):
    emit(sock,action,ctx,"sendToPlugin",requestPreview=True)
    return image(wait(sock,ctx,"sendToPropertyInspector","keyPreview")["keyPreview"])


def hour(minute):
    return 125 - round(97 - (97-12)*minute/1440)


def pixel(frame, coord, target):
    got = frame.getpixel(coord)
    assert max(abs(a-b) for a,b in zip(got,target)) <= 10,(coord,got,target)


def status(sock, key, expected):
    state = wait(sock,key,"sendToPropertyInspector","eventScope")
    assert state["eventScope"] == expected,state
    assert all(item not in state for item in ("events","reminders","completedReminders","eventTitlesIncluded"))
    return state


def timeline(sock, _manifest):
    handshake(sock)
    action = ACTIONS["overview"]
    emit(sock,action,"timeline","willAppear",settings=BASE)
    status(sock,"timeline","ready")
    frame = preview(sock,action,"timeline")
    pixel(frame,(32,hour(645)),RED)   # Today, one overlapping event lane
    pixel(frame,(56,hour(645)),BLUE)  # Today, the other event lane
    pixel(frame,(44,hour(1410)),RED)  # Carry-over on today's side
    pixel(frame,(91,hour(45)),RED)   # Same event continued tomorrow
    pixel(frame,(90,hour(990)),BLUE)
    pixel(frame,(90,22),GREEN)       # Separate all-day band, not a timed block
    assert frame.getpixel((91,hour(500))) not in (RED,BLUE,GREEN)

    def select(name, settings, expected):
        emit(sock,action,name,"willAppear",settings=dict(BASE,**settings))
        emit(sock,action,name,"sendToPlugin",settings={})
        state = status(sock,name,expected)
        return preview(sock,action,name),state

    red,state = select("red-only",{"eventSources":["red"]},"ready")
    assert BLUE not in red.getdata() and GREEN not in red.getdata()
    partial,state = select("selected-part",{"eventSources":["blue","old-id"]},"selectionPartial")
    assert state["missingCalendars"] == 1 and RED not in partial.getdata()
    no_events,state = select("stale",{"eventSources":["old-id"]},"selectionMissing")
    assert state["missingCalendars"] == 1 and not any(c in no_events.getdata() for c in (RED,BLUE,GREEN))
    empty_selection,_ = select("none",{"eventSources":[]},"noneSelected")
    assert ImageChops.difference(no_events,empty_selection).getbbox(), "missing and explicitly empty look identical"
    no_allday,_ = select("no-allday",{"allDay":False},"ready")
    assert GREEN not in no_allday.getdata(), "all-day filter ignored"
    return frame


def unavailable(sock, _manifest, scope):
    handshake(sock)
    action = ACTIONS["today"]
    emit(sock,action,"status","willAppear",settings={"appearance":{"motion":"off"},"content":"events"})
    status(sock,"status",scope)
    return preview(sock,action,"status")


def invoke(data, test):
    result = []
    with tempfile.TemporaryDirectory(prefix="fifine-calendar-timeline-") as home:
        (Path(home)/"calendar-fixture.json").write_text(json.dumps(data))
        run(BUNDLE,MANIFEST,home,lambda sock,m:result.append(test(sock,m)))
    return result[0]


if __name__=="__main__":
    fixture=snapshot(["Placeholder A","Placeholder B","Placeholder C","Placeholder D","Placeholder E"])
    first=invoke(fixture,timeline)
    private=snapshot(["Different A","Different B","Different C","Different D","Different E"])
    assert ImageChops.difference(first,invoke(private,timeline)).getbbox() is None, "timeline depends on event names"
    zero=invoke(dict(fixture,events=[]),lambda sock,m:unavailable(sock,m,"ready"))
    for state in ("notDetermined","denied","restricted","writeOnly","timeout","noSources"):
        data=dict(fixture,events=[],eventsState=state,eventsAuthorized=state in ("timeout","noSources"))
        failure=invoke(data,lambda sock,m:unavailable(sock,m,state))
        assert ImageChops.difference(zero,failure).getbbox(), ("unavailable shows a zero",state)
    if len(sys.argv) == 2:
        path=Path(sys.argv[1]);path.parent.mkdir(parents=True,exist_ok=True);first.save(path)
    print("Calendar: source states, empty vs denied, privacy, local pixel alignment, overlaps, overnight + all-day bands passed.")

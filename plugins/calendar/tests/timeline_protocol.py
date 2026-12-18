"""Native offline tests for the two-day timeline and calendar source diagnostics."""
import json
from datetime import datetime, timedelta, timezone
from io import BytesIO
from pathlib import Path
import sys
import tempfile
from time import monotonic

from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests"))
from protocol import emit, handshake, png, receive, run, wait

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
                      row("green", TOMORROW,0,1440,title=titles[4],all_day=True),
                      *[row("green", TODAY+timedelta(days=d),480,530,title=f"Synthetic morning {d}")
                        for d in range(-6,7)]],
            "remindersAuthorized":True,"remindersState":"ready","completedState":"ready",
            "reminderSources":[{"id":"fixture-list","name":"Fixture list"}],"reminders":[],"completedReminders":[]}


def image(uri):
    return Image.open(BytesIO(png(uri))).convert("RGB")


def preview(sock, action, ctx):
    emit(sock,action,ctx,"sendToPlugin",requestPreview=True)
    return image(wait(sock,ctx,"sendToPropertyInspector","keyPreview")["keyPreview"])


def hour(minute):
    return 125 - round(101 - (101-5)*minute/1440)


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
    pixel(frame,(90,19),GREEN)       # Separate all-day band, not a timed block
    assert frame.getpixel((91,hour(600))) not in (RED,BLUE,GREEN)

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
    assert no_allday.getpixel((90,19)) != GREEN, "all-day filter ignored"

    today,_ = select("today-range",{"timelineRange":"today"},"ready")
    pixel(today,(16,hour(635)),RED)  # Single-day plot begins close to the left edge.
    pixel(today,(122,hour(645)),BLUE)
    assert today.getpixel((100,19)) != GREEN, "tomorrow's all-day strip leaked into today"
    tomorrow,_ = select("tomorrow-range",{"timelineRange":"tomorrow"},"ready")
    pixel(tomorrow,(16,hour(990)),BLUE)
    pixel(tomorrow,(122,hour(990)),BLUE)  # A solid long block reaches the right edge.
    pixel(tomorrow,(120,19),GREEN)
    week,_ = select("week-range",{"timelineRange":"week"},"ready")
    step=(124-14+1)/7
    for i in range(7):
        pixel(week,(round(14+step*(i+0.5)),hour(505)),GREEN)
    assert week.getpixel((125,hour(505))) == (0,0,0), "plot clipped at the right"
    assert len({x.tobytes() for x in (today,tomorrow,frame,week)}) == 4
    return {"Today":today,"Tomorrow":tomorrow,"Today and tomorrow":frame,"Current local week":week}



def decorations(sock, _manifest):
    handshake(sock)
    for name,action in ACTIONS.items():
        key="decoration-"+name
        initial={"motion":"off"}
        settings={"appearance":initial}
        emit(sock,action,key,"willAppear",settings=settings)
        if name=="today": status(sock,key,"ready")
        base=preview(sock,action,key)
        off=dict(initial,showTitle=True,showDecoration=False)
        emit(sock,action,key,"sendToPlugin",settings={"appearance":off})
        assert wait(sock,key,"setSettings")=={"appearance":off}
        plain=preview(sock,action,key)
        assert ImageChops.difference(base.crop((15,24,111,100)),plain.crop((15,24,111,100))).getbbox(), name
        assert ImageChops.difference(base.crop((23,7,103,22)),plain.crop((23,7,103,22))).getbbox() is None, ("title removed with decor",name)
        no_title=dict(off,showTitle=False)
        emit(sock,action,key,"didReceiveSettings",settings={"appearance":no_title})
        bare=preview(sock,action,key)
        assert ImageChops.difference(plain.crop((23,7,103,22)),bare.crop((23,7,103,22))).getbbox(), name
        assert bare.crop((23,10,103,24)).getbbox() is None, ("ornament still visible",name)
        emit(sock,action,key,"didReceiveSettings",settings={"appearance":dict(no_title,motion="experimental60")})
        wait(sock,key,"setImage")
        still=preview(sock,action,key)
        assert ImageChops.difference(bare,still).getbbox() is None, name
        from motion import collect
        assert not collect(sock,0.18), ("cosmetic animation still active",name)
        emit(sock,action,key,"willDisappear")
    return True


def auto_updates(sock, _manifest, home, original):
    handshake(sock)
    action=ACTIONS["overview"]
    key="auto"
    emit(sock,action,key,"willAppear",settings=BASE)
    status(sock,key,"ready")
    before=preview(sock,action,key)
    pixel(before,(32,hour(645)),RED)
    changed=dict(original,events=original["events"][1:])
    temporary=Path(home)/"updated.json"
    temporary.write_text(json.dumps(changed))
    temporary.replace(Path(home)/"calendar-fixture.json")
    start=monotonic()
    sock.settimeout(7)
    while monotonic()-start<7:
        event=receive(sock)
        if event.get("event")!="setImage" or event.get("context")!=key:
            continue
        after=image(event["payload"]["image"])
        if ImageChops.difference(before,after).getbbox():
            pixel(after,(32,hour(645)),BLUE)
            return monotonic()-start
    raise AssertionError("visible synthetic update never reached the key")


def unavailable(sock, _manifest, scope):
    handshake(sock)
    action = ACTIONS["today"]
    emit(sock,action,"status","willAppear",settings={"appearance":{"motion":"off"},"content":"events"})
    status(sock,"status",scope)
    return preview(sock,action,"status")


def invoke(data, test, expose_home=False):
    result = []
    with tempfile.TemporaryDirectory(prefix="fifine-calendar-timeline-") as home:
        (Path(home)/"calendar-fixture.json").write_text(json.dumps(data))
        def session(sock, manifest):
            result.append(test(sock,manifest,home,data) if expose_home else test(sock,manifest))
            sock.sendall(bytes.fromhex("880203e8"))
        run(BUNDLE,MANIFEST,home,session)
    return result[0]


if __name__=="__main__":
    fixture=snapshot(["Placeholder A","Placeholder B","Placeholder C","Placeholder D","Placeholder E"])
    first=invoke(fixture,timeline)
    private=snapshot(["Different A","Different B","Different C","Different D","Different E"])
    other=invoke(private,timeline)
    assert all(ImageChops.difference(first[k],other[k]).getbbox() is None for k in first), "timeline depends on event names"
    if len(sys.argv) == 2:
        path=Path(sys.argv[1]);path.parent.mkdir(parents=True,exist_ok=True)
        board=Image.new("RGB",(576,176),(13,19,26))
        text=ImageDraw.Draw(board)
        text.text((12,8),"MICRO CALENDAR / SYNTHETIC DATA / 126 PX KEY FRAMES / TITLE OFF",fill="white")
        for i,(name,frame) in enumerate(first.items()):
            x=12+i*141
            text.text((x,29),name,fill="white")
            board.paste(frame,(x,42))
        board.save(path)
    invoke(fixture,decorations)
    update_time=invoke(fixture,auto_updates,expose_home=True)
    zero=invoke(dict(fixture,events=[]),lambda sock,m:unavailable(sock,m,"ready"))
    for state in ("notDetermined","denied","restricted","writeOnly","timeout","noSources"):
        data=dict(fixture,events=[],eventsState=state,eventsAuthorized=state in ("timeout","noSources"))
        failure=invoke(data,lambda sock,m:unavailable(sock,m,state))
        assert ImageChops.difference(zero,failure).getbbox(), ("unavailable shows a zero",state)
    print(f"Calendar: all four 126px ranges, privacy, all-day/overlaps/overnight, independent decor on five actions and automatic fixture refresh ({update_time:.2f}s) passed.")

"""Offline SDK tests for both reset clocks, real frames, and read-only refresh."""
import argparse
import json
import os
from datetime import datetime, timezone
from pathlib import Path
import sys
import tempfile
import textwrap
import time

from PIL import ImageChops

sys.path.insert(0,str(Path(__file__).resolve().parents[3]/"tests"))
from protocol import ROOT, emit, handshake, run, wait
from layout_protocol_test import image

ACTION="com.theandreyzakharov.fifine.aiusage.countdown"
MODES=("rings","bars","concentric","semicircles")
EPOCH=datetime(2026,12,31,23,45,tzinfo=timezone.utc).timestamp()
SHORT=EPOCH+4500
LONG=EPOCH+388800
APPEARANCE={"motion":"off","accent":"#ff241f","showTitle":True}


def window(minutes, date=None, used=99):
    return dict(windowDurationMins=minutes,resetsAt=date,usedPercent=used)


def clock(sock, key):
    emit(sock,ACTION,key,"sendToPlugin")
    return wait(sock,key,"sendToPropertyInspector","resetCountdown")["resetCountdown"]


def preview(sock,key):
    emit(sock,ACTION,key,"sendToPlugin",requestPreview=True)
    return image(wait(sock,key,"sendToPropertyInspector","keyPreview")["keyPreview"])


def appear(sock,key,settings):
    emit(sock,ACTION,key,"willAppear",settings=settings)
    return image(wait(sock,key,"setImage")["image"])


def draw(sock,key,settings):
    emit(sock,ACTION,key,"didReceiveSettings",settings=settings)
    return image(wait(sock,key,"setImage")["image"])


def equal(a,b):
    return ImageChops.difference(a,b).getbbox() is None


def blue(pixel):
    r,g,b=pixel
    return b-g>42 and g-r>35 and b>140


def lilac(pixel):
    r,g,b=pixel
    return r-g>13 and b-r>29 and b>140


def glyphs(frame,crop,light=False):
    return sum((max(p)<140 if light else min(p)>135) for p in frame.crop(crop).getdata())


def legend(frame, known=(True,True), light=False):
    for index, (center,color) in enumerate(((99,blue),(113,lilac))):
        assert color(frame.getpixel((9,center))),(index,frame.getpixel((9,center)))
        assert glyphs(frame,(16,center-7,36,center+7),light)>11,("period",index)
        reading=glyphs(frame,(38,center-7,118,center+7),light)
        assert (reading>71 if known[index] else 4<reading<55),(index,reading,known)
    # No accidental bottom clipping or bars entering the legend.
    assert not any(blue(p) or lilac(p) for p in frame.crop((14,92,126,122)).getdata())


def mode_regions(frame,mode,headed):
    top=frame.crop((0,15,126,91))
    assert sum(blue(p) for p in top.getdata())>35,(mode,"short timing meter")
    assert sum(lilac(p) for p in top.getdata())>55,(mode,"long timing meter")
    if mode=="bars":
        a,b=(50,80) if headed else (45,75)
        # The configured usage shares are 1% and 97%, but 25% and
        # 64% of each clock remains. Check time-derived fill, not usage.
        assert blue(frame.getpixel((32,a))) and not blue(frame.getpixel((40,a)))
        assert lilac(frame.getpixel((74,b))) and not lilac(frame.getpixel((82,b)))
        groups=((12,a-22,114,a-4),(12,b-22,114,b-4))
    elif mode=="rings": groups=((13,35,53,74),(73,35,113,74))
    elif mode=="concentric": groups=((69,25,122,55),(69,56,122,81))
    else: groups=((41,45,87,66),(35,66,93,88))
    for area in groups:
        assert glyphs(frame,area)>25,(mode,area,"both countdown values must be readable")
    assert all(frame.getpixel(p)==(0,0,0) for p in ((0,0),(125,0),(125,125),(0,125)))


def all_modes(sock,manifest,capture):
    handshake(sock)
    base={"window":"long","appearance":APPEARANCE,"countdownLanguage":"ru"}
    anchor=appear(sock,"stable",dict(base,layout="semicircles"))
    prior=appear(sock,"edited",base)
    assert equal(prior,draw(sock,"edited",dict(base,layout="invalid"))), "default must remain rings"
    assert equal(prior,draw(sock,"edited",dict(base,window="short"))), "old single-window preference must not hide either timer"
    assert equal(prior,draw(sock,"edited",base))
    expected={"shortReset":"01.01 01:00","longReset":"05.01 11:45","stale":False}
    assert clock(sock,"edited")==expected
    shown=set()
    for mode in MODES:
        styles={True:None,False:None}
        for headed in (True,False):
            # Largest text/stroke also exercised in the headed state.
            style=dict(APPEARANCE,showTitle=headed,size=120,stroke=8)
            saved=dict(base,layout=mode,appearance=style)
            emit(sock,ACTION,"edited","sendToPlugin",settings={"layout":mode,"appearance":style})
            assert wait(sock,"edited","setSettings")==saved
            frame=image(wait(sock,"edited","setImage")["image"])
            assert clock(sock,"edited")==expected
            assert equal(frame,preview(sock,"edited")) and equal(anchor,preview(sock,"stable"))
            legend(frame);mode_regions(frame,mode,headed)
            # A previously saved Russian choice must produce the exact
            # same pixels as English, Auto, or a newly created key.
            for legacy in ("en","auto",None):
                variation=saved.copy()
                if legacy is None: variation.pop("countdownLanguage")
                else: variation["countdownLanguage"]=legacy
                assert equal(frame,draw(sock,"edited",variation)),(mode,headed,legacy)
            assert equal(frame,draw(sock,"edited",saved))
            styles[headed]=frame
            shown.add(frame.tobytes())
            assert equal(frame,draw(sock,"edited",dict(saved,appearance=dict(style,showDecoration=False))))
            emit(sock,ACTION,"edited","keyDown");emit(sock,ACTION,"edited","keyUp")
            emphasis=image(wait(sock,"edited","setImage")["image"])
            assert not equal(frame,emphasis)
            legend(emphasis);mode_regions(emphasis,mode,headed)
            assert clock(sock,"edited")==expected
            assert equal(emphasis,preview(sock,"edited"))
            emit(sock,ACTION,"edited","keyDown");emit(sock,ACTION,"edited","keyUp")
            assert equal(frame,image(wait(sock,"edited","setImage")["image"]))
            emit(sock,ACTION,"edited","willDisappear")
            assert equal(frame,appear(sock,"edited",saved))
            if capture: frame.save(capture/f"countdown-{mode}-{'title' if headed else 'expanded'}.png")
        assert glyphs(styles[True],(34,4,92,18))>45
        assert glyphs(styles[False],(34,4,92,14))==0
        assert not equal(styles[True],styles[False])
    assert len(shown)==8
    light=draw(sock,"edited",dict(base,layout="bars",appearance=dict(APPEARANCE,background="#ffffff",size=120,stroke=8)))
    legend(light,light=True)
    assert light.getpixel((0,0))==(255,255,255)
    if capture: light.save(capture/"countdown-bars-light.png")


def optional(sock,manifest,expected,known,capture,tag):
    handshake(sock)
    for mode in MODES:
        for show in (True,False):
            settings={"layout":mode,"appearance":dict(APPEARANCE,showTitle=show,size=120,stroke=8)}
            frame=appear(sock,"partial",dict(settings,countdownLanguage="ru"))
            assert clock(sock,"partial")==expected
            assert equal(frame,draw(sock,"partial",dict(settings,countdownLanguage="en"))),(mode,tag)
            assert equal(frame,draw(sock,"partial",settings)),(mode,tag)
            legend(frame,known)
            assert equal(frame,preview(sock,"partial"))
            # Status occupies its own bottom line, never either legend row.
            assert glyphs(frame,(25,120,101,126))>5 or expected["stale"]
            if mode=="semicircles" and not show and capture:
                frame.save(capture/f"countdown-{tag}.png")
            emit(sock,ACTION,"partial","willDisappear")


FAKE_SERVER='''
import json
import os
from pathlib import Path
import sys

home=Path(os.environ["FIFINE_ISOLATED_HOME"])
assert sys.argv[1:]==["app-server","--stdio"]
step=-1
for line in sys.stdin:
    packet=json.loads(line)
    method=packet["method"]
    with (home/"rpc.jsonl").open("a") as journal:
        journal.write(json.dumps(packet)+"\\n")
    if method=="initialized": continue
    if method=="initialize": response={"result":{}}
    elif method=="account/read":
        assert packet["params"]=={"refreshToken":False}
        step+=1
        account={"type":"chatgpt"}
        identity={0:"fixture-a",1:"fixture-a",2:"fixture-a",5:"fixture-b",6:"fixture-c"}.get(step)
        if identity: account["email"]=identity
        response={"result":{"account":None if step==7 else account}}
    elif method=="account/rateLimits/read":
        assert packet["params"]=={"excludeResetCreditDetails":True}
        if step in (1,4,6): response={"error":{"code":-32000,"message":"Fixture failed refresh"}}
        else:
            short={"windowDurationMins":300,"resetsAt":SHORT}
            long={"windowDurationMins":10080,"resetsAt":LONG}
            windows={"primary":short,"secondary":long} if step in (0,5) else (
                {"secondary":short} if step==2 else {"primary":long})
            response={"result":{"rateLimits":windows}}
    else: raise AssertionError("Unexpected non-read request: "+method)
    print(json.dumps({"id":packet["id"],**response}),flush=True)
'''


def passive(bundle,manifest):
    with tempfile.TemporaryDirectory(prefix="fifine-codex-passive-") as local:
        home=Path(local)
        helper=home/"fixture-codex"
        helper.write_text("#!"+sys.executable+"\n"+f"SHORT={SHORT}\nLONG={LONG}\n"+textwrap.dedent(FAKE_SERVER))
        helper.chmod(0o700)

        def check(sock,_):
            handshake(sock)
            appear(sock,"passive",{"appearance":{"motion":"off"},"countdownLanguage":"ru"})
            emit(sock,ACTION,"passive","propertyInspectorDidAppear")
            def expect(short,long,stale,status="Usage unavailable"):
                want={"shortReset":short,"longReset":long,"stale":stale}
                for _ in range(20):
                    reply=wait(sock,"passive","sendToPropertyInspector","resetCountdown")
                    if reply["resetCountdown"]==want and reply["status"]==status: return
                raise AssertionError((reply,want))
            def reads():
                return [m for m in map(json.loads,(home/"rpc.jsonl").read_text().splitlines())
                        if m["method"]=="account/rateLimits/read"]
            short,long="01.01 01:00","05.01 11:45"
            expect(short,long,False)
            assert len(reads())==1
            emit(sock,ACTION,"passive","keyDown");emit(sock,ACTION,"passive","keyUp")
            image(wait(sock,"passive","setImage")["image"])
            focus=preview(sock,"passive")
            assert len(reads())==1,"tap must not cause an RPC"
            emit(sock,ACTION,"passive","keyDown");time.sleep(.75);emit(sock,ACTION,"passive","keyUp")
            expect(short,long,True)
            assert len(reads())==2,"long press must request one passive refresh"
            assert equal(focus.crop((0,0,126,119)),preview(sock,"passive").crop((0,0,126,119)))
            for left,right in ((short,None),(None,long),(None,None),(short,long),(None,None)):
                emit(sock,ACTION,"passive","sendToPlugin",refresh=True)
                expect(left,right,False)
            emit(sock,ACTION,"passive","sendToPlugin",refresh=True)
            expect(None,None,False,status="Sign in to Codex CLI")
            deadline=time.monotonic()+2
            while time.monotonic()<deadline:
                journal=[json.loads(line) for line in (home/"rpc.jsonl").read_text().splitlines()]
                if sum(m["method"]=="account/read" for m in journal)==8: break
                time.sleep(.01)
            assert sum(m["method"]=="account/read" for m in journal)==8
            assert len(reads())==7
            assert set(m["method"] for m in journal)<={"initialize","initialized","account/read","account/rateLimits/read"}
        try:
            run(bundle,manifest,home,check)
        except Exception:
            journal=home/"rpc.jsonl"
            print("Synthetic Codex journal:",journal.read_text() if journal.exists() else "(no helper RPC)",file=sys.stderr)
            raise


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("fixture_bundle",type=Path)
    parser.add_argument("--capture",type=Path)
    args=parser.parse_args()
    manifest_file,=(ROOT/"plugins/ai_usage").glob("*.sdPlugin/manifest.json")
    manifest=json.loads(manifest_file.read_text())
    if args.capture: args.capture.mkdir(parents=True,exist_ok=True)
    os.environ["TZ"]="UTC"
    pair={"primary":window(10080,LONG,3),"secondary":window(300,SHORT,99)}
    def with_fixture(limits,check,epoch=EPOCH,age=0):
        os.environ["FIFINE_CODEX_LAYOUT_FIXTURE"]=json.dumps(
            {"_fixtureNow":epoch,"_fixtureAgeSeconds":age,"rateLimits":limits})
        with tempfile.TemporaryDirectory(prefix="fifine-codex-countdown-") as home:
            run(args.fixture_bundle,manifest,home,check)
    with_fixture(pair,lambda sock,m: all_modes(sock,m,args.capture))
    for limits,dates,known,tag,age in [
        ({"primary":window(10080,LONG)},(None,"05.01 11:45"),(False,True),"weekly-only",0),
        ({"secondary":window(300,SHORT)},("01.01 01:00",None),(True,False),"short-only",0),
        ({"primary":window(300,True),"secondary":window(10080.5,LONG)},(None,None),(False,False),"missing",0),
        (pair,("01.01 01:00","05.01 11:45"),(True,True),"stale",301),
        ({"primary":window(300,EPOCH-2),"secondary":window(10080,LONG)},("31.12 23:44","05.01 11:45"),(True,True),"due",301),
    ]:
        expected={"shortReset":dates[0],"longReset":dates[1],"stale":age>300}
        with_fixture(limits,lambda sock,m: optional(sock,m,expected,known,args.capture,tag),age=age)
    os.environ["TZ"]="America/New_York"
    # These are the two occurrences of 01:30 on the fall DST transition.
    fold10=datetime(2026,11,1,5,30,tzinfo=timezone.utc).timestamp()
    fold11=fold10+3600
    with_fixture({"primary":window(300,fold10),"secondary":window(10080,fold11)},
        lambda sock,m: optional(sock,m,{"shortReset":"01.11 01:30","longReset":"01.11 01:30","stale":True},
                  (True,True),None,"dst-fold"),epoch=fold10-3600,age=301)
    os.environ["TZ"]="UTC"
    os.environ["FIFINE_CODEX_LAYOUT_FIXTURE"]=json.dumps({"_fixtureNow":EPOCH})
    passive(args.fixture_bundle,manifest)
    print("Codex Countdown: 4 dual-time layouts, 126px legends, restored settings, English-only legacy LCDs, calendar/DST, sparse/stale data and read-only RPC passed.")


if __name__=="__main__":main()

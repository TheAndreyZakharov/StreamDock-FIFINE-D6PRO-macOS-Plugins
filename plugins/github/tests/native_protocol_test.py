#!/usr/bin/env python3
"""Test real GitHub key frames via an isolated WebSocket, without Keychain."""
import argparse
from datetime import datetime, timedelta, timezone
from io import BytesIO
import json
from pathlib import Path
import sys
import tempfile

from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests"))
from protocol import emit, handshake, png, run, wait
from motion import collect

SOURCE_BUNDLE, = (ROOT / "plugins/github").glob("*.sdPlugin")
MANIFEST = json.loads((SOURCE_BUNDLE / "manifest.json").read_text())
ACTIONS = {a["UUID"].rsplit(".", 1)[1]: a["UUID"] for a in MANIFEST["Actions"]}
DAY = datetime.now(timezone.utc).date()
ROWS = [{"date":str(DAY-timedelta(days=n)),"count":2} for n in range(380)]
COMMIT_DAYS = {i["date"]:7 for i in ROWS[:49]}
READY = {"status":"ready","login":"synthetic-only","complete":True,
         "lifetimeTotal":42_123,"days":ROWS,"commitDays":COMMIT_DAYS}


def image(uri):
    return Image.open(BytesIO(png(uri))).convert("RGB")


def frame(sock, key):
    return image(wait(sock, key, "setImage")["image"])


def preview(sock, action, key):
    emit(sock, action, key, "sendToPlugin", requestPreview=True)
    return image(wait(sock, key, "sendToPropertyInspector", "keyPreview")["keyPreview"])


def lit(img, region):
    return sum(min(pixel) >= 215 for pixel in img.crop(region).getdata())


def same(img, other, msg):
    assert ImageChops.difference(img, other).getbbox() is None, msg


def check_grid(img, commits=False, sunday=False, columns=7):
    # Expanded grid occupies up to 122 px, square cells stay centered and
    # retain the original column-major weekday placement.
    step = min(122 // columns, 122 // 7)
    x0 = (126 - step * columns) // 2
    y0 = (122 - step * 7) // 2 + 2
    for col in range(columns):
        for row in range(7):
            x = x0 + col*step + step//2
            y = 125 - (y0 + (6-row)*step + step//2)
            r,g,b = img.getpixel((x,y))
            current_row = (DAY.weekday()+1)%7 if sunday else 6
            future = sunday and col == columns-1 and row > current_row
            if future:
                assert (r,g,b) == (0,0,0), ("future cell filled",col,row)
                assert 0 < max(img.getpixel((x0+col*step+1,y))) < 38, ("future outline missing",col,row)
            else:
                assert 25 < r < 100 and g > b+50 and (g > 165 if commits else 95 < g < 144), (col,row,x,y,r,g,b)
            if not future and (col != columns - 1 or row != current_row):  # today's glow can touch its gutter
                assert max(img.getpixel((x0+col*step,y))) <= 4, ("cells fused",col,row)
    # Last columns and rows are real content, not padded/cropped from center.
    assert all(img.getpixel(p) == (0,0,0) for p in ((0,0),(125,0),(0,125),(125,125)))
    assert img.getpixel((125,65)) == img.getpixel((65,125)) == (0,0,0)


def sdk(sock, _manifest, fixture, cases, capture):
    handshake(sock)
    anchor = ACTIONS["overview"]
    emit(sock, anchor, "anchor", "willAppear", settings={"appearance":{"motion":"off"}})
    status = wait(sock,"anchor","sendToPropertyInspector","status")
    assert status["status"] == fixture["status"] and "days" not in status and "commitDays" not in status
    anchor_before = preview(sock,anchor,"anchor")
    for name, variant, options in cases:
        action, key = ACTIONS[name], name+"-"+variant
        settings = dict(options, appearance={"motion":"off"})
        emit(sock, action, key, "willAppear", settings=settings)
        legacy = frame(sock,key)
        show = dict(settings["appearance"], showTitle=True)
        emit(sock,action,key,"didReceiveSettings",settings=dict(settings,appearance=show))
        on = frame(sock,key)
        same(legacy,on,("legacy",key))

        custom = dict(show,title="MY TITLE")
        emit(sock,action,key,"didReceiveSettings",settings=dict(settings,appearance=custom))
        named = frame(sock,key)
        # Graph modes historically had no brand header. The opt-in custom
        # title is present and gets its own top band even in this layout.
        named_graph = name == "graph" and bool(fixture.get("days")) and options.get("source") != "missing"
        if fixture["status"] not in ("partial","offline") or name=="graph":
            assert ImageChops.difference(on.crop((32,2,94,22)),named.crop((32,2,94,22))).getbbox(), key
        if named_graph:
            assert lit(named,(28,1,98,15)) > 35, ("custom graph header clipped",key)

        off_style = dict(custom,showTitle=False)
        saved = dict(settings,appearance=off_style)
        emit(sock,action,key,"sendToPlugin",settings={"appearance":off_style})
        assert wait(sock,key,"setSettings")==saved
        off = frame(sock,key)
        assert ImageChops.difference(on.crop((8,32,118,116)),off.crop((8,32,118,116))).getbbox(), ("content did not reflow",key)
        same(off,preview(sock,action,key),("preview",key))
        same(anchor_before,preview(sock,anchor,"anchor"),("other key changed",key))
        emit(sock,action,key,"willDisappear")
        emit(sock,action,key,"willAppear",settings=saved)
        same(off,frame(sock,key),("restored",key))
        emit(sock,action,key,"didReceiveSettings",settings=dict(saved,appearance=dict(off_style,title="OTHER")))
        same(off,frame(sock,key),("title leaked",key))

        if variant in ("grid","commits","sunday","12-weeks") and fixture["status"] == "ready":
            check_grid(off, commits=variant=="commits", sunday=variant=="sunday",columns=12 if variant=="12-weeks" else 7)
        elif variant == "logo" and fixture["status"] == "ready":
            # The original transparent mark and the enlarged digits are both
            # visible in distinct bands, even while its halo remains around it.
            assert lit(off,(35,10,91,66)) > 550
            assert lit(off,(20,72,106,99)) > 95
            assert lit(off,(15,106,111,119)) > 24
        elif variant == "overlay" and fixture["status"] == "ready":
            assert lit(off,(37,51,89,75)) > 95
            assert off.getpixel((11,12))[1]>100 and off.getpixel((113,114))[1]>100
        elif name == "graph" and fixture["status"] in {"partial", "offline"} and fixture.get("days"):
            assert lit(off,(34,111,92,124)) > 10, ("semantic status lost",key)
        else:
            assert lit(off,(17,43,109,90)) > 35, ("enlarged label absent",key)
            if name != "overview" or fixture["status"] not in ("ready","partial","offline"):
                assert lit(off,(10,96,116,113)) > 12, ("caption clipped",key)
        # Decoration is independent of the title and the selected data source.
        # Leave a high motion rate selected: a plain key must still stop sending.
        plain_style = dict(off_style, showDecoration=False, motion="experimental60")
        emit(sock, action, key, "sendToPlugin", settings={"appearance":plain_style})
        plain_saved = dict(settings, appearance=plain_style)
        assert wait(sock, key, "setSettings") == plain_saved, key
        plain = frame(sock,key)
        same(plain,preview(sock,action,key),("plain preview",key))
        same(anchor_before,preview(sock,anchor,"anchor"),("plain sibling changed",key))
        if variant in ("grid","commits","sunday","12-weeks") and fixture["status"] == "ready":
            check_grid(plain, commits=variant=="commits", sunday=variant=="sunday",
                       columns=12 if variant=="12-weeks" else 7)
        elif variant == "logo" and fixture["status"] == "ready":
            assert lit(plain,(30,7,96,37)) == 0, "mark remains"
            assert lit(plain,(20,40,106,72)) > 120 and lit(plain,(15,84,111,102)) > 30
        elif variant == "overlay" and fixture["status"] == "ready":
            assert lit(plain,(37,51,89,75)) > 95
        elif name == "graph" and fixture["status"] in {"partial", "offline"} and fixture.get("days"):
            assert lit(plain,(34,111,92,124)) > 10, ("plain status lost",key)
        else:
            assert lit(plain,(17,43,109,90)) > 40, ("plain reading missing",key)
        emit(sock, action, key, "willDisappear")
        emit(sock, action, key, "willAppear", settings=plain_saved)
        same(plain,frame(sock,key),("plain restored",key))
        assert not collect(sock,0.18), ("plain animation still running",key)
        emit(sock,action,key,"didReceiveSettings",settings=saved)
        same(off,frame(sock,key),("decorations did not restore",key))

        if capture:
            on.save(capture / f"github-{key}-on.png")
            off.save(capture / f"github-{key}-off.png")
        emit(sock,action,key,"willDisappear")


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--fixture-bundle",required=True,type=Path)
    parser.add_argument("--capture",type=Path)
    args=parser.parse_args()
    if args.capture:
        args.capture.mkdir(parents=True,exist_ok=True)
    graph=lambda variant,**opts: ("graph",variant,dict(sunday=False,**opts))
    for fixture, cases in (
        (READY,[("count","today",{"period":"today"}),("count","lifetime",{"period":"lifetime"}),
                ("streak","current",{}),("streak","longest",{"longest":True}),("overview","summary",{}),
                graph("grid",layout="grid"),graph("overlay",layout="overlay"),graph("logo",layout="logo"),
                graph("commits",layout="grid",source="commits",weeks=12),graph("12-weeks",layout="grid",weeks=12),
                ("graph","sunday",{"layout":"grid","sunday":True})]),
        (dict(READY,status="partial",complete=False,days=ROWS[1:]),[graph("partial",layout="grid"),("count","partial",{"period":"lifetime"})]),
        (dict(READY,status="offline"),[graph("offline",layout="overlay"),("overview","offline",{})]),
        ({"status":"offline","commitDays":{}},[graph("no-daily-data",source="commits")]),
        ({"status":"needsAuth"},[("count","connect",{}),graph("connect"),("streak","connect",{}),("overview","connect",{})]),
        ({"status":"error"},[("overview","error",{})]),
    ):
        with tempfile.TemporaryDirectory(prefix="fifine-github-fixture-") as home:
            (Path(home)/"github-fixture.json").write_text(json.dumps(fixture))
            run(args.fixture_bundle,MANIFEST,home,lambda sock,m:sdk(sock,m,fixture,cases,args.capture))
    print("GitHub native: all four title and decoration reflows; quiet grids, totals, commits and status kept without Keychain access.")


if __name__=="__main__":
    main()

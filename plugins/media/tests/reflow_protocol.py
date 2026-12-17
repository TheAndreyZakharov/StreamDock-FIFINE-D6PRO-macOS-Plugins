"""Title reflow through the native SDK: Spotify, Media Canvas and all RGB IDs."""
import argparse
import hashlib
import io
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tests"))
from protocol import ROOT, d6pro_coordinates, emit, handshake, png, run, wait

appearance = {"motion": "off", "background": "#000000", "foreground": "#ffffff", "size": 100}


def entry(name):
    bundle, = (ROOT / "plugins" / name).glob("*.sdPlugin")
    return bundle, json.loads((bundle / "manifest.json").read_text())


def image(data):
    value = Image.open(io.BytesIO(data)).convert("RGB")
    assert value.size == (126,126)
    return value


def count(im, region, cond=lambda p: max(p) > 30):
    return sum(map(cond, im.crop(region).getdata()))


def preview(sock, action, context):
    emit(sock, action, context, "sendToPlugin", requestPreview=True)
    return png(wait(sock, context, "sendToPropertyInspector", "keyPreview")["keyPreview"])


def toggle(sock, action, context, initial, show):
    expected = dict(initial, appearance=dict(initial["appearance"], showTitle=show))
    emit(sock, action, context, "sendToPlugin", settings={"appearance": expected["appearance"]})
    actual = wait(sock, context, "setSettings")
    assert actual == expected, (actual,expected)
    return expected


def test_spotify(fixture_bundle, home, track, art):
    root = Path(home)
    (root/"spotify-fixture.json").write_text(json.dumps(dict(state=track,title="TRACK",
                                                             artist="ARTIST",id="synthetic")))
    purple = (109, 37, 154)
    if art:
        Image.new("RGB",(160,160),purple).save(root/"spotify-fixture-cover.png")
    _, manifest = entry("spotify")

    def check(sock, manifest):
        handshake(sock)
        action = manifest["Actions"][0]["UUID"]
        for layout in ("combined", "cover", "text"):
            for bars in (True,False):
                context = layout + str(bars)
                settings = dict(enabled=True,layout=layout,animateEqualizer=bars,appearance=appearance)
                emit(sock,action,context,"willAppear",settings=settings,coordinates=d6pro_coordinates(0,0))
                on = preview(sock,action,context)
                toggle(sock,action,context,settings,False)
                off = preview(sock,action,context)
                assert off != on, (track,art,layout,bars)
                a,b = image(on),image(off)
                if art and layout != "text" and track in ("playing","paused"):
                    is_art = lambda p: p[2] > 65 and p[0] > 45 and p[1] < min(p[0],p[2]) * 0.65
                    old_area = count(a,(0,0,126,126),is_art)
                    new_area = count(b,(0,0,126,126),is_art)
                    assert new_area > 1.12*old_area > 0,(layout,bars,old_area,new_area,a.getpixel((63,53)))
                    if layout == "cover" and not bars:
                        assert is_art(b.getpixel((0,0))) and is_art(b.getpixel((125,125)))
                    if layout == "combined":
                        assert count(b,(5,90,121,125),lambda p:min(p)>160)>90
                else:
                    assert count(b,(4,70,122,124),lambda p:min(p)>160)>count(a,(4,70,122,124),lambda p:min(p)>160)
                toggle(sock,action,context,settings,True)
                assert preview(sock,action,context) == on
                emit(sock,action,context,"willDisappear")
    run(fixture_bundle,manifest,home,check)


def test_rgb(home):
    bundle, manifest = entry("rgb")

    def check(sock, manifest):
        handshake(sock)
        for entry in manifest["Actions"]:
            action=entry["UUID"]
            context=action.rsplit(".",1)[-1]
            settings=dict(mode="on",effect="solid",color="#e33815",name="SUN",brightness=72,
                          appearance=appearance)
            emit(sock,action,context,"willAppear",settings=settings,coordinates=d6pro_coordinates(0,0))
            on=preview(sock,action,context)
            toggle(sock,action,context,settings,False)
            off=preview(sock,action,context)
            a,b=image(on),image(off)
            assert count(b,(0,34,22,89))>count(a,(0,34,22,89)),context
            light=lambda p:min(p)>150
            assert count(b,(35,49,92,78),light)>count(a,(35,49,92,78),light),context
            toggle(sock,action,context,settings,True)
            assert preview(sock,action,context)==on
            emit(sock,action,context,"willDisappear")
    run(bundle,manifest,home,check)


def test_media(home):
    folder=Path(home)/"Library/Application Support/FIFINEPluginSuite/media-canvas"
    canvas=Image.new("RGB",(630,378),(120,24,156))
    draw=ImageDraw.Draw(canvas)
    draw.rectangle((0,0,129,127),fill=(10,141,191))
    draw.rectangle((0,0,21,16),fill=(219,41,71))
    expected=canvas.crop((0,0,126,126))
    formats={"still":"png","sequence":"gif"}
    if shutil.which("ffmpeg"):
        formats["movie"]="mp4"
    for name,ext in formats.items():
        directory=folder/hashlib.sha256(f"unit-host:{name}".encode()).hexdigest()
        directory.mkdir(parents=True)
        target=directory/("media."+ext)
        if ext=="png":
            canvas.save(target)
        elif ext=="gif":
            canvas.save(target,save_all=True,append_images=[Image.new("RGB",canvas.size,(18,89,37))],
                        loop=0,duration=[110,200])
        else:
            subprocess.run(["ffmpeg","-hide_banner","-loglevel","error","-f","lavfi","-i",
                            "testsrc2=size=630x378:rate=6:duration=1","-pix_fmt","yuv420p",str(target)],check=True)
        config=dict(mediaName=target.name,fit="stretch",zoom=1,offsetX=0,offsetY=0,gap=0,speed=1,playing=False)
        (directory/"canvas.json").write_text(json.dumps(config))

    bundle,manifest=entry("media")

    def check(sock, manifest):
        handshake(sock)
        action=manifest["Actions"][0]["UUID"]
        context="guide"
        settings=dict(canvasId="guide",appearance=appearance)
        for positioned in (True,False):
            coordinates=d6pro_coordinates(0,0) if positioned else {}
            emit(sock,action,context,"willAppear",settings=settings,coordinates=coordinates)
            on=png(wait(sock,context,"setImage")["image"])
            toggle(sock,action,context,settings,False)
            off=png(wait(sock,context,"setImage")["image"])
            assert count(image(off),(1,65,125,123))>count(image(on),(1,65,125,123))
            toggle(sock,action,context,settings,True)
            assert png(wait(sock,context,"setImage")["image"])==on
            emit(sock,action,context,"willDisappear")

        emit(sock,action,context,"willAppear",settings=settings,coordinates=d6pro_coordinates(0,0))
        png(wait(sock,context,"setImage")["image"])
        toggle(sock,action,context,settings,False)
        no_title=png(wait(sock,context,"setImage")["image"])
        emit(sock,action,context,"sendToPlugin",pause=True)
        assert png(wait(sock,context,"setImage")["image"])==no_title
        emit(sock,action,context,"willDisappear")

        for name in formats:
            context=name
            settings=dict(canvasId=name,appearance=appearance)
            coords=d6pro_coordinates(0,0)
            emit(sock,action,context,"willAppear",settings=settings,coordinates=coords)
            on=png(wait(sock,context,"setImage")["image"])
            if name=="still":
                assert image(on).tobytes()==expected.tobytes()
            emit(sock,action,context,"sendToPlugin",refresh=True)
            preview_state=wait(sock,context,"sendToPropertyInspector","mediaName")
            assert preview_state["mediaName"]=="media."+formats[name] and preview_state["items"]==1
            assert (preview_state["isVideo"] if name=="movie" else preview_state["frameCount"]>0)
            off=toggle(sock,action,context,settings,False)
            emit(sock,action,context,"willAppear",settings=off,coordinates=coords)
            assert png(wait(sock,context,"setImage")["image"])==on,name
            emit(sock,action,context,"willDisappear")
    run(bundle,manifest,home,check)
    return ", ".join(formats.values())


parser=argparse.ArgumentParser()
parser.add_argument("--spotify-fixture",type=Path,help="run just the separately compiled Spotify fixture")
args=parser.parse_args()
if args.spotify_fixture:
    for track, art in (("playing",True),("playing",False),("paused",True),("closed",False)):
        with tempfile.TemporaryDirectory() as home:
            test_spotify(args.spotify_fixture,home,track,art)
    print("126×126 Spotify SDK title on/off/restored: artwork, fallback text, pause, offline and equalizer.")
else:
    with tempfile.TemporaryDirectory() as home:
        test_rgb(home)
    with tempfile.TemporaryDirectory() as home:
        formats=test_media(home)
    print("126×126 SDK title on/off/restored: all four RGB keys; "
          f"Media setup/paused/unpositioned, identical loaded {formats} pixels.")

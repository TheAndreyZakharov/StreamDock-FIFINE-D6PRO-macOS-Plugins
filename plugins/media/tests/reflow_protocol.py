"""Appearance reflow through the native SDK: Spotify, Media Canvas and RGB."""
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
from animated_wall import read_for, receive_walls
from motion import collect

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


def toggle(sock, action, context, initial, show, field="showTitle"):
    expected = dict(initial, appearance=dict(initial["appearance"], **{field:show}))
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
                plain_settings = toggle(sock,action,context,settings,False,"showDecoration")
                plain = image(preview(sock,action,context))
                assert all(max(p)-min(p)<3 for p in plain.getdata()), (track,layout,"artwork/record leaked")
                assert count(plain,(5,41,121,76),lambda p:min(p)>175)>55
                if track in ("playing","paused"):
                    assert count(plain,(5,77,121,95),lambda p:min(p)>175)>25
                toggle(sock,action,context,plain_settings,True,"showDecoration")
                assert preview(sock,action,context)==on, (track,layout,bars,"prior layout not restored")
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


def test_media(home, binary_bundle=None):
    folder=Path(home)/"Library/Application Support/FIFINEPluginSuite/media-canvas"
    canvas=Image.new("RGB",(630,378),(120,24,156))
    draw=ImageDraw.Draw(canvas)
    draw.rectangle((0,0,129,127),fill=(10,141,191))
    draw.rectangle((0,0,21,16),fill=(219,41,71))
    expected=canvas.crop((0,0,126,126))
    next_canvas=Image.new("RGB",canvas.size,(18,89,37))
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
            canvas.save(target,save_all=True,append_images=[next_canvas],
                        loop=0,duration=[110,200])
        else:
            subprocess.run(["ffmpeg","-hide_banner","-loglevel","error","-f","lavfi","-i",
                            "testsrc2=size=630x378:rate=6:duration=1","-pix_fmt","yuv420p",str(target)],check=True)
        config=dict(mediaName=target.name,fit="stretch",zoom=1,offsetX=0,offsetY=0,gap=0,speed=1,playing=False)
        (directory/"canvas.json").write_text(json.dumps(config))

    moving=folder/hashlib.sha256(b"unit-host:motion-test").hexdigest()
    moving.mkdir(parents=True)
    canvas.save(moving/"media.gif",save_all=True,append_images=[next_canvas],loop=0,duration=[350,350])
    (moving/"canvas.json").write_text(json.dumps(dict(
        mediaName="media.gif",fit="stretch",zoom=1,offsetX=0,offsetY=0,gap=0,
        speed=1,playing=True,waitForAll=True,fps=5)))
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
            plain_options=dict(settings,appearance=dict(appearance,motion="experimental60",showDecoration=False))
            emit(sock,action,context,"sendToPlugin",settings={"appearance":plain_options["appearance"]})
            assert wait(sock,context,"setSettings")==plain_options
            plain=png(wait(sock,context,"setImage")["image"])
            assert plain!=on and count(image(plain),(20,52,106,90),lambda p:min(p)>175)>80
            preview_state=wait(sock,context,"sendToPropertyInspector","guidePreview")
            assert png(preview_state["guidePreview"])==plain
            assert not collect(sock,0.22), "decorative guide kept animating"
            emit(sock,action,context,"willDisappear")
            emit(sock,action,context,"willAppear",settings=plain_options,coordinates=coordinates)
            assert png(wait(sock,context,"setImage")["image"])==plain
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
            assert preview_state["guidePreview"]=="", "loaded media was mistaken for the setup guide"
            off=toggle(sock,action,context,settings,False)
            off=toggle(sock,action,context,off,False,"showDecoration")
            emit(sock,action,context,"willAppear",settings=off,coordinates=coords)
            assert png(wait(sock,context,"setImage")["image"])==on,name
            emit(sock,action,context,"willDisappear")

        # A single tile's preference must not pause or skew the 15-piece wall.
        moving_settings=dict(canvasId="motion-test",appearance=appearance)
        for n in range(15):
            emit(sock,action,f"k{n}","willAppear",settings=moving_settings,coordinates=d6pro_coordinates(*divmod(n,5)))
        emit(sock,action,"k0","sendToPlugin",refresh=True)
        status=wait(sock,"k0","sendToPropertyInspector","ready")
        assert status["ready"] and status["playing"] and not status["guidePreview"], status
        toggle(sock,action,"k0",moving_settings,False,"showDecoration")
        status=wait(sock,"k0","sendToPropertyInspector","ready")
        assert status["ready"] and status["playing"] and not status["guidePreview"], status
        if not status["motionSuppressed"]:
            samples=receive_walls(read_for(sock,2.2),[canvas,next_canvas],"appearance-off GIF")
            assert {s[2] for s in samples}=={0,1}, "one key's decoration setting froze or broke its wall"
        else:
            print("Media wall motion suppressed by macOS policy; checked still-frame integrity and shared play state.")
        for n in range(15): emit(sock,action,f"k{n}","willDisappear")
    run(binary_bundle or bundle,manifest,home,check)
    return ", ".join(formats.values())


parser=argparse.ArgumentParser()
parser.add_argument("--spotify-fixture",type=Path,help="run just the separately compiled Spotify fixture")
parser.add_argument("--media-only",action="store_true")
parser.add_argument("--media-bundle",type=Path,help="test a staged Media executable directory")
args=parser.parse_args()
if args.spotify_fixture:
    for track, art in (("playing",True),("playing",False),("paused",True),("closed",False)):
        with tempfile.TemporaryDirectory() as home:
            test_spotify(args.spotify_fixture,home,track,art)
    print("126×126 Spotify SDK title and decoration on/off/restored: artwork, fallback text, pause, offline and equalizer.")
else:
    if not args.media_only:
        with tempfile.TemporaryDirectory() as home:
            test_rgb(home)
        print("126×126 SDK title on/off/restored: all four RGB keys.")
    with tempfile.TemporaryDirectory() as home:
        formats=test_media(home,args.media_bundle)
    print("126×126 Media SDK title/decoration: positioned and unset guides, exact preview, "
          f"identical loaded {formats} pixels and preserved shared GIF playback.")

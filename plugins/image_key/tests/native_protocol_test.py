#!/usr/bin/env python3
"""Drive the actual bundled executable through the local FIFINE SDK protocol."""
import argparse
import base64
import hashlib
from io import BytesIO
import json
from pathlib import Path
import plistlib
import random
import select
import sys
import tempfile
import time
import uuid

from PIL import Image, ImageDraw, PngImagePlugin, features

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tests"))
from protocol import emit, handshake, png, receive, run, wait

SOURCE, = (Path(__file__).resolve().parents[1]).glob("*.sdPlugin")
MANIFEST = json.loads((SOURCE/"manifest.json").read_text())
ACTION, = (a["UUID"] for a in MANIFEST["Actions"])
RED = (204,32,51)
BLUE = (34,53,192)
GREEN = (21,168,83)
PURPLE = (117,43,172)
BLACK = (0,0,0)


def sample(data):
    picture = Image.open(BytesIO(data)).convert("RGB")
    assert picture.size == (126,126)
    return picture


def tile(payload, field="image"):
    return sample(png(payload[field]))


def report(sock, key, **payload):
    emit(sock, ACTION, key, "sendToPlugin", **payload)


def preview(sock, key):
    report(sock, key, requestPreview=True)
    return tile(wait(sock, key, "sendToPropertyInspector", "keyPreview"), "keyPreview")


def status(sock, key):
    report(sock,key,requestStatus=True)
    return wait(sock,key,"sendToPropertyInspector","imageKey")["imageKey"]


def appear(sock, key, settings=None):
    emit(sock,ACTION,key,"willAppear",settings=settings or {})
    return tile(wait(sock,key,"setImage"))


def close(sock, key):
    emit(sock,ACTION,key,"willDisappear")


def quiet(sock, seconds):
    end=time.monotonic()+seconds
    while time.monotonic()<end and select.select([sock],[],[],max(0,end-time.monotonic()))[0]:
        yield receive(sock)


def fixtures():
    stream=BytesIO()
    image=Image.new("RGB",(252,126),RED)
    ImageDraw.Draw(image).rectangle((15,15,55,55),fill=(242,120,37))
    meta=PngImagePlugin.PngInfo()
    meta.add_text("Private","test-only-source-caption")
    image.save(stream,format="PNG",pnginfo=meta)
    one=stream.getvalue()
    stream=BytesIO()
    Image.new("RGB",(126,126),BLUE).save(stream,format="PNG")
    two=stream.getvalue()
    stream=BytesIO()
    first=Image.new("RGB",(126,126),GREEN)
    first.save(stream,format="GIF",save_all=True,append_images=[Image.new("RGB",(126,126),PURPLE)],
               loop=0,duration=[190,260])
    return one,two,stream.getvalue()


def ack(sock,key,uid,seq,command,**fields):
    report(sock,key,imageUpload={"id":uid,"request":seq,"type":command,**fields})
    seen=[]
    while True:
        packet=receive(sock)
        seen.append(packet)
        a=packet.get("payload",{}).get("imageUploadAck")
        if packet.get("context")==key and a and a["id"]==uid and a["request"]==seq:
            return a,seen


def load(sock,key,source,error=None,expect=None):
    uid=str(uuid.uuid4())
    a,_=ack(sock,key,uid,1,"begin",size=len(source))
    assert a.get("offset")==0 and not a.get("error"),a
    sequence=2
    # Exercise short offsets on tiny files and the actual browser slice size
    # for large inputs, without exceeding the real native request budget.
    chunk = 256 if len(source)<32768 else 32768
    for i in range(0,len(source),chunk):
        block=source[i:i+chunk]
        a,_=ack(sock,key,uid,sequence,"chunk",offset=i,data=base64.b64encode(block).decode())
        assert a.get("offset")==i+len(block) and not a.get("error"),a
        sequence+=1
    reply,frames=ack(sock,key,uid,sequence,"finish")
    if error:
        assert reply.get("error")==error,reply
        assert not any(m["context"]==key and m["event"] in ("setImage","setSettings") for m in frames)
        return
    assert reply.get("completed") and reply.get("offset")==len(source),reply
    # Native SDK sends settings and LCD before the acknowledgement. Tolerate
    # the host's async send completion order, but require every channel.
    wanted={}
    def collect(records):
        for m in records:
            if m.get("context")==key and m["event"] in ("setSettings","setImage"):
                wanted[m["event"]]=m["payload"]
    collect(frames)
    while len(wanted)<2:
        collect([receive(sock)])
    saved=wanted["setSettings"]
    assert set(saved)=={"placement","imageID"} and len(saved["imageID"])==64
    current=tile(wanted["setImage"])
    if expect is not None:
        assert current.getpixel((63,63))==expect,current.getpixel((63,63))
    return saved,current


def animated_file(mode,frames,durations,**options):
    stream=BytesIO()
    frames[0].save(stream,format=mode,save_all=True,append_images=frames[1:],
                   duration=durations,loop=0,**options)
    return stream.getvalue()


def animation_regressions(bundle):
    root=SOURCE.parents[2]
    gallery=root/"icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/vpn-off.gif"
    gallery_data=gallery.read_bytes()
    assert Image.open(BytesIO(gallery_data)).n_frames==48
    flats=[Image.new("RGB",(126,126),color) for color in (GREEN,PURPLE)]
    long=[]
    for i in range(238):
        frame=Image.new("RGB",(96,80),GREEN if i%2 else PURPLE)
        ImageDraw.Draw(frame).rectangle((i%83,10,i%83+9,20),fill=BLUE)
        long.append(frame)
    long_data=animated_file("GIF",long,[30,50]*119)
    assert len(long_data)<120_000 and Image.open(BytesIO(long_data)).n_frames==238
    rng=random.Random(48101)
    wide=(192,154)
    # Photographic high-entropy pixels exercise the encoded frame budget.
    palette=[rng.randrange(256) for _ in range(768)]
    detailed=[]
    for _ in range(170):
        img=Image.frombytes("P",wide,rng.randbytes(wide[0]*wide[1]))
        img.putpalette(palette)
        detailed.append(img)
    detailed_data=animated_file("GIF",detailed,75,optimize=False)
    assert len(detailed_data)>4_000_000
    too_many=animated_file("GIF",[Image.new("RGB",(2,2),GREEN if i%2 else PURPLE) for i in range(2049)],60)
    short=animated_file("GIF",flats,[20,30])
    apng=animated_file("PNG",flats,[190,260])
    inputs={"gallery":gallery_data,"long":long_data,"detailed":detailed_data,"short":short,"apng":apng}
    if features.check("webp_anim"):
        inputs["webp"]=animated_file("WEBP",flats,[190,260],lossless=True)

    saved={}
    with tempfile.TemporaryDirectory(prefix="image-key-motion-") as home:
        library=Path(home)/"Library/Application Support/FIFINEPluginSuite/image-key"

        def frames(records,kind):
            return {png(m["payload"]["image" if kind=="setImage" else "keyPreview"])
                    for m in records if m["event"]==kind and
                    ("image" if kind=="setImage" else "keyPreview") in m["payload"]}

        def interaction(sock, manifest):
            handshake(sock)
            assert appear(sock,"other").getbbox() is None
            _,other=load(sock,"other",fixtures()[1],expect=BLUE)
            for name,gif in inputs.items():
                assert appear(sock,name).getbbox() is None
                saved[name],_=load(sock,name,gif)
                state=status(sock,name)["status"]
                assert state in ("animated","sampled","paused"),(name,state)
                # Saved metadata has the full loop, even after temporal
                # resampling, and the older sibling stays completely dark.
                record=plistlib.loads((library/(saved[name]["imageID"]+".lcd")).read_bytes())
                assert record["version"]==2 and 2 <= len(record["frames"]) <= 192,(name,len(record["frames"]))
                assert sum(len(unit["fill"])+len(unit.get("fit", b"")) for unit in record["frames"])<=8*1024*1024
                if name in ("long","detailed"):
                    expected=119*.08 if name=="long" else 170*.07
                    assert abs(sum(f["delay"] for f in record["frames"])-expected)<0.02
                    assert record["sampled"],(name,len(record["frames"]))
                if name in ("short","apng","webp"):
                    assert all("fit" not in unit for unit in record["frames"])
                assert preview(sock,"other").tobytes()==other.tobytes()
                # No unsolicited motion stream before the panel subscribes.
                dormant=list(quiet(sock,.22))
                assert not frames(dormant,"sendToPropertyInspector"),name
                report(sock,name,watchPreview=True)
                report(sock,"missing-key",watchPreview=True)
                # No button action starts/stops/changes the existing loop.
                emit(sock,ACTION,name,"keyDown")
                emit(sock,ACTION,name,"keyUp")
                seen=list(quiet(sock,1.0))
                assert all(m["context"]==name and m["event"] in ("setImage","sendToPropertyInspector") for m in seen),name
                if state!="paused":
                    assert len(frames(seen,"setImage"))>=2,name
                    assert len(frames(seen,"sendToPropertyInspector"))>=2,name
                    assert len([m for m in seen if m["event"]=="sendToPropertyInspector"])<=11,name
                watch_off="propertyInspectorDidDisappear" if name in ("gallery","long") else "sendToPlugin"
                emit(sock,ACTION,name,watch_off,watchPreview=False)
                list(quiet(sock,.14))
                remaining=list(quiet(sock,.4))
                assert not frames(remaining,"sendToPropertyInspector"),name
                if state!="paused": assert frames(remaining,"setImage"),name
                if name=="gallery":
                    load(sock,"other",too_many,error="motionLimit")
                    assert preview(sock,"other").tobytes()==other.tobytes()
                close(sock,name)
                list(quiet(sock,.1))
                assert not list(quiet(sock,.12)),name
            assert preview(sock,"other").tobytes()==other.tobytes()

        run(bundle,MANIFEST,home,interaction)
        # A legacy cache might legitimately loop for >600 seconds, even
        # though the new importer limits newly uploaded files to ten minutes.
        def solid_png(color):
            out=BytesIO()
            Image.new("RGB",(126,126),color).save(out,format="PNG")
            return out.getvalue()
        fill,fit=solid_png(RED),solid_png(GREEN)
        legacy=plistlib.dumps({"version":1,"limited":False,"frames":[
            {"fill":fill,"fit":fit,"delay":10.0} for _ in range(62)
        ]},fmt=plistlib.FMT_BINARY)
        legacy_id=hashlib.sha256(legacy).hexdigest()
        (library/(legacy_id+".lcd")).write_bytes(legacy)

        def after_restart(sock, manifest):
            handshake(sock)
            appear(sock,"reloaded-detail",saved["detailed"])
            state=status(sock,"reloaded-detail")["status"]
            seen=list(quiet(sock,.65))
            if state!="paused": assert len(frames(seen,"setImage"))>=2
            assert not frames(seen,"sendToPropertyInspector")
            for mode,expected in (("fit",fit),("fill",fill)):
                emit(sock,ACTION,"legacy","willAppear",settings={"imageID":legacy_id,"placement":mode})
                assert png(wait(sock,"legacy","setImage")["image"])==expected
            assert status(sock,"legacy")["status"] in ("animated","paused")
        run(bundle,MANIFEST,home,after_restart)
    print("Image Key animation: 48-frame gallery GIF, long/detailed GIF resampling, 50 ms loop, APNG"
          + (", animated WebP" if "webp" in inputs else "")
          + ", LCD/inspector preview scoping and no animation while hidden passed.")



def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--bundle",type=Path,default=SOURCE)
    args=parser.parse_args()
    originals=fixtures()
    red_source,blue_source,gif_source=originals
    saved={}
    with tempfile.TemporaryDirectory(prefix="image-key-fixture-") as home:
        def interaction(sock, manifest):
            handshake(sock)
            for key in ("a","b"):
                assert appear(sock,key).getbbox() is None
            assert status(sock,"a")=={"status":"empty","placement":"fill","canClear":False}
            saved["a"],a=load(sock,"a",red_source,expect=RED)
            assert a.tobytes()==preview(sock,"a").tobytes()
            assert preview(sock,"b").getbbox() is None
            saved["b"],b=load(sock,"b",blue_source,expect=BLUE)
            assert saved["a"]["imageID"]!=saved["b"]["imageID"]
            assert preview(sock,"a").tobytes()==a.tobytes()
            assert preview(sock,"b").tobytes()==b.tobytes()
            # A copied key can reuse an immutable image, but nothing else.
            assert appear(sock,"copy",saved["a"]).tobytes()==a.tobytes()
            report(sock,"a",settings={"placement":"fit"})
            saved["a"]=wait(sock,"a","setSettings")
            fit=tile(wait(sock,"a","setImage"))
            assert saved["a"]["placement"]=="fit"
            assert fit.getpixel((63,4))==BLACK and a.getpixel((63,4))==RED
            assert fit.getpixel((63,63))==RED
            assert preview(sock,"a").tobytes()==fit.tobytes()
            assert preview(sock,"copy").tobytes()==a.tobytes()
            assert preview(sock,"b").tobytes()==b.tobytes()

            # Both kinds of hardware event are entirely inert on still keys.
            list(quiet(sock,0.1))
            for key in ("a","b","copy"):
                emit(sock,ACTION,key,"keyDown")
                emit(sock,ACTION,key,"keyUp")
            assert not list(quiet(sock,0.3)),"press/release produced an SDK event"

            # Capture exact restore behavior for a disconnected page and
            # then reject a foreign context and a corrupt upload.
            close(sock,"a")
            assert appear(sock,"a",saved["a"]).tobytes()==fit.tobytes()
            load(sock,"b",b"not an image",error="decode")
            assert preview(sock,"b").tobytes()==b.tobytes()
            uid=str(uuid.uuid4())
            q,_=ack(sock,"b",uid,1,"begin",size=24*1024*1024+1)
            assert q["error"]=="size"
            q,_=ack(sock,"b",uid,1,"begin",size=20)
            assert q["offset"]==0
            q,_=ack(sock,"a",uid,2,"chunk",offset=0,data="AAAA")
            assert q["error"]=="expired"
            q,_=ack(sock,"b",uid,2,"chunk",offset=2,data="AAAA")
            assert q["error"]=="interrupted"
            assert preview(sock,"b").tobytes()==b.tobytes()

            report(sock,"b",clearImage=True)
            assert wait(sock,"b","setSettings")=={"placement":"fill"}
            assert tile(wait(sock,"b","setImage")).getbbox() is None
            assert preview(sock,"b").getbbox() is None
            assert preview(sock,"a").tobytes()==fit.tobytes()
            assert preview(sock,"copy").tobytes()==a.tobytes()
            assert appear(sock,"unsafe",{"imageID":"../anything","placement":"fit"}).getbbox() is None
            close(sock,"unsafe")

            # Replacing an image is a new association, even for a previously
            # duplicated key. The old local asset can still be used by a
            # hidden profile. GIF loops are authored; key actions do not drive them.
            saved["gif"],_=load(sock,"copy",gif_source)
            assert preview(sock,"a").tobytes()==fit.tobytes()
            animated=status(sock,"copy")["status"]
            assert animated in ("animated","paused"),animated
            for _ in range(4):
                emit(sock,ACTION,"copy","keyDown")
                emit(sock,ACTION,"copy","keyUp")
            samples=list(quiet(sock,1.2))
            assert all(m["context"]=="copy" and m["event"]=="setImage" for m in samples),samples[:1]
            colors={tile(m["payload"]).getpixel((63,63)) for m in samples}
            if animated=="animated":
                assert colors=={GREEN,PURPLE},colors
            else:
                assert not colors,"GIF not suppressed"
            close(sock,"copy")
            list(quiet(sock,0.15))
            assert not list(quiet(sock,0.31)),"hidden key kept sending frames"
        run(args.bundle,MANIFEST,home,interaction)

        def restart(sock, manifest):
            handshake(sock)
            a=appear(sock,"new-context",saved["a"])
            assert a.getpixel((63,4))==BLACK and a.getpixel((63,63))==RED
            b=appear(sock,"clone-returned",saved["b"])
            assert b.getpixel((63,63))==BLUE
            assert appear(sock,"cleared").getbbox() is None
            original=appear(sock,"same-picture",saved["gif"])
            assert original.getpixel((63,63)) in (GREEN,PURPLE)
        run(args.bundle,MANIFEST,home,restart)

        library=Path(home)/"Library/Application Support/FIFINEPluginSuite/image-key"
        assets=list(library.iterdir())
        assert len(assets)==3 and all(p.suffix==".lcd" and len(p.stem)==64 for p in assets)
        for p in assets:
            assert not p.is_symlink() and b"test-only-source-caption" not in p.read_bytes()
            assert p.stat().st_size<=6*1024*1024
    animation_regressions(args.bundle)
    print("Image Key SDK: untouched press/release, isolated PNG previews and persistence, invalid/cross-key uploads and intrinsic GIF motion passed.")


if __name__=="__main__":
    main()

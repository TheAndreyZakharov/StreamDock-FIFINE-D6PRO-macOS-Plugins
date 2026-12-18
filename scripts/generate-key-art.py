#!/usr/bin/env python3
"""Build original standalone StreamDock art. Dependencies: Python + Pillow."""
import argparse
from concurrent.futures import ProcessPoolExecutor
from hashlib import sha256
from io import BytesIO
import json
import math
from pathlib import Path
import sys
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageSequence, ImageStat

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT/"icons/key-art"
sys.path.insert(0, str(SOURCE))
from art import Art, SIZE
from catalog import records, colors

PROJECT = "https://github.com/TheAndreyZakharov/StreamDock-FIFINE-D6PRO-macOS-Plugins"
PALETTES = {"multicolor":None, **json.loads((ROOT/"icons/palettes.json").read_text())}
SLUG = {"Navigation":"navigation","Folders":"folders","Device and network":"device",
        "Apps and utilities":"apps"}
ID_BASE = "com.theandreyzakharov.fifine.keyart"
HOWTO = """\
FIFINE Control Deck → configure your normal Folder, Page or Scene Shift action.
Right-click its icon → Upload Local File → choose a GIF inside icons/.
If GIF is rejected or stays still, pick the equally named PNG.
The .sdIconPack folder also follows the upstream Stream Dock icon library format.
If your FIFINE build does not recognize that format, use Upload Local File.
The artwork does not execute actions or sense device state. Pick Power or VPN
on/off manually, or use the matching images as states of a compatible action.
See README.md in the source repository for details.
"""

def dump(path, obj):
    path.write_text(json.dumps(obj, ensure_ascii=False, indent=2)+"\n",encoding="utf-8")

def png(im):
    bio=BytesIO()
    im.save(bio, format="PNG", optimize=True)
    return bio.getvalue()

def render(group,key,pair,i,n,*,vpn_slash=True):
    art=Art(*pair,i/n)
    if group=="Navigation": art.nav(key)
    elif group=="Folders": art.folder(key.removeprefix("folder-"))
    else: art.glyph(key,vpn_slash=vpn_slash)
    return art.finish()

def render_one(job):
    base,palette,fps,group,key,label=job
    pair=PALETTES[palette] or colors(key)
    n=fps*8//5
    # GIF uses centiseconds. Rounding absolute deadlines avoids cumulative drift.
    holds=[10*(round((i+1)*100/fps)-round(i*100/fps)) for i in range(n)]
    images=[render(group,key,pair,i,n) for i in range(n)]
    strip=Image.new("RGB",(SIZE,SIZE*8))
    for i in range(8):
        # Keep the VPN OFF orbit's existing quantized colors exactly; the
        # static slash must not change its palette or its moving highlight.
        at=i*n//8
        frame=render(group,key,pair,at,n,vpn_slash=False) if key=="vpn-off" else images[at]
        strip.paste(frame,(0,SIZE*i))
    q=strip.quantize(colors=144,method=Image.Quantize.FASTOCTREE)
    # Force black to be exactly black, not a near-black centroid.
    palette_rgb=q.getpalette()
    first=min(range(len(palette_rgb)//3), key=lambda j:sum(palette_rgb[3*j:3*j+3]))
    palette_rgb[3*first:3*first+3]=[0,0,0]
    q.putpalette(palette_rgb)
    frames=[im.quantize(palette=q,dither=Image.Dither.NONE) for im in images]
    target=Path(base)/"icons"/SLUG[group]
    gif=target/(key+".gif")
    frames[0].save(gif, save_all=True,append_images=frames[1:],duration=holds,loop=0,
                   optimize=True,disposal=1)
    (target/(key+".png")).write_bytes(png(images[0]))
    gif_sizes=check_asset(gif,images[0],fps)
    return (key,*gif_sizes)

def check_asset(gif,poster,fps):
    assert gif.stat().st_size<500_000, gif
    sizes,changes,holds=[],[],[]
    vpn=[] if gif.stem in ('vpn-on','vpn-off') else None
    power=[] if gif.stem in ('power-on','power-off') else None
    prev=None
    with Image.open(gif) as im:
        assert im.info.get("loop")==0 and im.size==(SIZE,SIZE),gif
        for frame in ImageSequence.Iterator(im):
            creation=frame.convert("RGB")
            if vpn is not None: vpn.append(creation)
            if power is not None: power.append(creation)
            assert all(not strip.getbbox() for strip in (
                creation.crop((0,0,128,8)),creation.crop((0,120,128,128)),
                creation.crop((0,0,8,128)),creation.crop((120,0,128,128)))), gif
            holds.append(frame.info["duration"])
            sizes.append(creation.getbbox())
            if prev is None:
                first=creation
                # Compare the key silhouette after GIF quantization.
                assert ImageChops.difference(creation,poster).convert("L").histogram()[0]>8000,gif
            else:
                changes.append(sum(ImageStat.Stat(ImageChops.difference(creation,prev)).mean))
            prev=creation
    assert sum(ImageStat.Stat(ImageChops.difference(first,prev)).mean)<=max(changes,default=0)*1.25, gif
    assert len(holds)>=fps*2//3 and all(h%10==0 and h>0 for h in holds), (gif,len(holds))
    assert sum(holds)==1600 and all(changes) and all(sizes),(gif,sum(holds))
    if vpn is not None: check_vpn(gif,vpn,poster,fps)
    if power is not None: check_power(gif,power,poster,fps)
    return gif.stat().st_size,len(holds)

def check_vpn(gif, frames, poster, fps):
    """Check the actual quantized animation in geometry and luma, not source timing."""
    n=len(frames)
    assert n==fps*8//5, (gif, "missing sweep frame")
    x,y=64,63
    gap=[(u,v) for v in range(SIZE) for u in range(SIZE)
         if 40.5<=math.hypot(u-x,v-y)<=43.5]
    word=(41,49,88,72)
    first_word=frames[0].crop(word).tobytes()
    for image in [poster,*frames]:
        pixels=image.load()
        assert all(pixels[p]==(0,0,0) for p in gap), (gif,"shield meets orbit")
        if gif.stem=="vpn-off":
            gray=image.convert("L").load()
            # The clean diagonal ends stay bright above and below the words;
            # its dark knockout keeps it distinct from the shield outline.
            for row in (44,46,48,75,78,81):
                col=round(40+(row-40)*44/46)
                assert gray[col,row]>62 and gray[col,row]-gray[col+5,row]>30, (gif,"missing slash",row)
    assert all(image.crop(word).tobytes()==first_word for image in frames), (gif,"moving lettering")

    # Three large separated ink components, at the V, P and N positions.
    paper=poster.crop(word)
    remaining={(i,j) for j in range(paper.height) for i in range(paper.width)
               if min(paper.getpixel((i,j)))>=205}
    letters=[]
    while remaining:
        queue=[remaining.pop()]
        component=[]
        while queue:
            i,j=queue.pop()
            component.append((i,j))
            for p in ((i-1,j),(i+1,j),(i,j-1),(i,j+1)):
                if p in remaining:
                    remaining.remove(p)
                    queue.append(p)
        if len(component)>30:
            left=min(p[0] for p in component)+word[0]
            right=max(p[0] for p in component)+word[0]
            letters.append((left+right)/2)
    assert len(letters)==3 and all(abs(a-b)<=1.5 for a,b in zip(sorted(letters),(49,64,79))), (gif,letters)

    angles=[math.radians(degrees) for degrees in range(360)]
    samples=[[(round(x+r*math.cos(theta)),round(y+r*math.sin(theta))) for r in (48.4,49,49.6)]
             for theta in angles]
    ring=[]
    for image in frames:
        gray=image.convert("L").load()
        ring.append([sum(gray[q] for q in points)/len(points) for points in samples])
    track=[min(light) for light in zip(*ring)]
    maximum=max(track)
    assert maximum>32, (gif,"no visible rail")
    gaps=sum(value<maximum*.45 for value in track)
    on=gif.stem=="vpn-on"
    assert (gaps==0 if on else gaps>=65), (gif,"indistinct solid/dashed track",gaps)

    phases=[]
    for ring_frame in ring:
        residual=[value-quiet for value,quiet in zip(ring_frame,track)]
        floor=.18*max(residual)
        weight=[max(0,value-floor) for value in residual]
        run=longest=0
        for value in weight*2: # the moving segment may cross 0 degrees
            run=run+1 if value>0 else 0
            longest=max(longest,run)
        assert 52<=longest<=132 and max(weight)>19, (gif,"not a visible moving arc",longest)
        phases.append(math.degrees(math.atan2(sum(w*math.sin(a) for w,a in zip(weight,angles)),
                                             sum(w*math.cos(a) for w,a in zip(weight,angles)))))
    steps=[(b-a+180)%360-180 for a,b in zip(phases,phases[1:]+phases[:1])]
    nominal=360/n
    assert abs(sum(steps)-360)<.01 and all(.5*nominal<step<1.5*nominal for step in steps), (gif,"arc didn't make one smooth revolution",steps)


def check_power(gif, frames, poster, fps):
    """The solid/broken glyph and fixed white word must survive quantization."""
    assert len(frames)==fps*8//5, (gif, "lost an animation frame")
    on=gif.stem=="power-on"
    word=(28,88,99,115)
    glyph_bottom=(63,75,66,80)
    first_word=frames[0].crop(word).tobytes()
    assert all(image.crop(word).tobytes()==first_word for image in frames), (gif,"moving lettering")
    paper=poster.crop(word).convert("L")
    columns=[max(paper.crop((x,0,x+1,paper.height)).getdata())>190 for x in range(paper.width)]
    assert sum(v and (i==0 or not columns[i-1]) for i,v in enumerate(columns))==(2 if on else 3), (gif,"illegible lettering")
    for image in [poster,*frames]:
        bottom=image.crop(glyph_bottom).convert("L")
        assert (min(bottom.getdata())>65 if on else not bottom.getbbox()), (gif,"missing solid/split glyph")
    luma=[sum(image.crop((90,45,95,52)).convert("L").getdata())/(5*7) for image in frames]
    assert max(luma)-min(luma)>15, (gif,"no moving highlight")


def write_pack(base,palette,fps,jobs,check,only):
    dest=base/f"{ID_BASE}.{palette}.sdIconPack"
    rows=records()
    if len({key for _,key,_ in rows})!=len(rows): raise ValueError("duplicate asset ID")
    if only:
        missing = [f"{SLUG[group]}/{key}.{ext}" for group,key,_ in rows if key not in only
                   for ext in ("gif","png") if not (dest/"icons"/SLUG[group]/f"{key}.{ext}").is_file()]
        if missing:
            raise ValueError(f"{palette}: --only requires an existing pack; missing {', '.join(missing[:3])}")
        with Image.open(dest/"icons/device/vpn-on.gif") as reference:
            if reference.n_frames != fps*8//5:
                raise ValueError(f"{palette}: --only must use the existing pack's frame rate")
    if not check:
        for group in SLUG: (dest/"icons"/SLUG[group]).mkdir(parents=True,exist_ok=True)
    work=[(str(dest),palette,fps,group,key,label) for group,key,label in rows if not only or key in only]
    if check:
        results=[]
        for group,key,_ in rows:
            p=dest/"icons"/SLUG[group]/key
            with Image.open(p.with_suffix(".png")) as poster:
                results.append((key,*check_asset(p.with_suffix(".gif"),poster.convert("RGB"),fps)))
    else:
        pool=ProcessPoolExecutor(max_workers=jobs)
        try:
            futures=[pool.submit(render_one,entry) for entry in work]
            results=[]
            failures=[]
            for future in futures:
                try:
                    results.append(future.result())
                except Exception as exc:
                    failures.append(str(exc))
            if failures:
                raise ValueError("\n".join(failures))
        finally:
            pool.shutdown()
        from shutil import copyfile
        copyfile(dest/"icons/navigation/scene-grid.png",dest/"icon.png")
        copyfile(ROOT/"LICENSE",dest/"license.txt")
        dump(dest/"manifest.json",{"Name":f"FIFINE Key Art · {palette.title()}","Version":"1.0",
             "Description":"Original black-background buttons for folders, navigation, apps and utilities.",
             "Author":"Andrey Zakharov","URL":PROJECT,"Icon":"icon.png","Images":"icons","License":"license.txt"})
        entries=[]
        for group,key,label in rows:
            for ext in ("gif","png"):
                entries.append({"path":f"{SLUG[group]}/{key}.{ext}",
                                "name":label if ext=="gif" else label+" (still)",
                                "tags":[group, palette, "animated" if ext=="gif" else "static",*key.split("-")]})
        dump(dest/"icons.json",entries)
        (dest/"HOW-TO.txt").write_text(HOWTO,encoding="utf-8")
    index=json.loads((dest/"icons.json").read_text())
    expected={f"{SLUG[group]}/{key}.{ext}" for group,key,_ in rows for ext in ("gif","png")}
    assert expected=={e["path"] for e in index}=={
        f.relative_to(dest/"icons").as_posix() for f in (dest/"icons").rglob("*")
        if f.suffix in {".png",".gif"}}
    print(f"{palette}: {len(results)} {'updated ' if only else ''}GIF + PNG pairs, max {max(q[1] for q in results):,} bytes; "
          f"min {min(q[2] for q in results)} frames",flush=True)
    return dest

def pair_preview(base,palette,check,key,fps):
    path=base/f"{key}-preview.gif"
    if check:
        with Image.open(path) as sheet:
            assert sheet.size==(300,167) and sheet.n_frames==fps*8//5 and sheet.info.get("loop")==0
            assert sum(frame.info["duration"] for frame in ImageSequence.Iterator(sheet))==1600
        return
    columns=[]
    durations=[]
    for state in ("on","off"):
        with Image.open(base/f"{ID_BASE}.{palette}.sdIconPack"/"icons/device"/f"{key}-{state}.gif") as asset:
            durations.append([frame.info["duration"] for frame in ImageSequence.Iterator(asset)])
            columns.append([frame.convert("RGB") for frame in ImageSequence.Iterator(asset)])
    assert durations[0]==durations[1], f"{key} GIFs must loop in sync"
    frames=[]
    for tiles in zip(*columns):
        sheet=Image.new("RGB",(300,167),(12,15,22))
        d=ImageDraw.Draw(sheet)
        for i,(tile,label) in enumerate(zip(tiles,(f"{key.upper()} ON",f"{key.upper()} OFF"))):
            x=11+i*150
            sheet.paste(tile,(x,10))
            d.text((x+64-d.textlength(label)/2,145),label,fill=(225,234,250))
        frames.append(sheet)
    strip=Image.new("RGB",(sheet.width,sheet.height*8))
    for i in range(8):
        strip.paste(frames[i*len(frames)//8],(0,sheet.height*i))
    palette_image=strip.quantize(colors=240,method=Image.Quantize.FASTOCTREE)
    encoded=[im.quantize(palette=palette_image,dither=Image.Dither.NONE) for im in frames]
    encoded[0].save(path,save_all=True,append_images=encoded[1:],duration=durations[0],loop=0,optimize=True,disposal=1)


def preview(base, palettes, check, fps):
    for key in ("vpn","power"):
        pair_preview(base,palettes[0],check,key,fps)
    labels=["page-prev","scene-next","back","folder-battery","folder-system",
            "folder-calendar","folder-network","folder-media","siri","vpn-on","vpn-off",
            "power-on","power-off","settings","maps","server","spotify"]
    dst=base/"preview.png"
    motion=base/"motion-preview.gif"
    if check:
        with Image.open(dst) as image: image.verify()
        with Image.open(motion) as image:
            assert image.n_frames>20 and image.info.get("loop")==0
        return
    # Pixel-native 128 px thumbnails with compact editorial labels.
    im=Image.new("RGB",(5*154+24,((len(labels)+len(palettes)+4)//5)*160+24),(12,15,22))
    d=ImageDraw.Draw(im)
    font=ImageFont.load_default()
    byid={key:SLUG[group] for group,key,_ in records()}
    for i,key in enumerate(labels+[p for p in palettes]):
        x=16+i%5*154
        y=16+i//5*160
        pal=key if i>=len(labels) else palettes[0]
        name="folder-system" if i>=len(labels) else key
        pack=base/f"{ID_BASE}.{pal}.sdIconPack"
        with Image.open(pack/"icons"/byid[name]/(name+".png")) as art:
            im.paste(art,(x,y))
        d.text((x,y+134),key,fill=(225,234,250),font=font)
    dst.write_bytes(png(im))
    highlighted=("page-prev","scene-next","back","folder-battery","folder-system",
                 "folder-calendar","folder-network","siri","vpn-on","server")
    groups={key:group for group,key,_ in records()}
    frames=[]
    for i in range(32):
        sheet=Image.new("RGB",(5*108+12,2*108+12),(12,15,22))
        for j,key in enumerate(highlighted):
            tile=render(groups[key],key,PALETTES[palettes[0]] or colors(key),i,32)
            sheet.paste(tile.resize((100,100),Image.Resampling.LANCZOS),(10+j%5*108,10+j//5*108))
        frames.append(sheet)
    frames[0].save(motion,format="GIF",save_all=True,append_images=frames[1:],duration=50,
                   loop=0,optimize=True,disposal=1)

def archive(path, base, files):
    with ZipFile(path,"w",compression=ZIP_DEFLATED,compresslevel=8) as bundle:
        for item in sorted(files):
            info=ZipInfo(item.relative_to(base).as_posix(),date_time=(2020,1,1,0,0,0))
            info.create_system=3
            info.external_attr=0o100644 << 16
            bundle.writestr(info,item.read_bytes(),compress_type=ZIP_DEFLATED,compresslevel=8)
    with ZipFile(path) as bundle:
        assert bundle.testzip() is None, path
    return f"{sha256(path.read_bytes()).hexdigest()}  {path.name}"

def zip_packs(base,packs,palettes,dest):
    dest.mkdir(parents=True,exist_ok=True)
    all_files=[]
    checks=[]
    for pack,palette in zip(packs,palettes):
        members=json.loads((pack/"icons.json").read_text())
        files=[pack/name for name in ("manifest.json","icons.json","icon.png","license.txt","HOW-TO.txt")]
        files += [pack/"icons"/item["path"] for item in members]
        checks.append(archive(dest/f"fifine-key-art-{palette}.zip",base,files))
        all_files.extend(files)
    galleries=[base/name for name in ("preview.png","motion-preview.gif","vpn-preview.gif","power-preview.gif")]
    checks.append(archive(dest/"fifine-key-art-all.zip",base,all_files+galleries))
    (dest/"SHA256SUMS").write_text("\n".join(checks)+"\n",encoding="ascii")

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--output",type=Path,default=SOURCE/"packs")
    p.add_argument("--zip-dir",type=Path)
    p.add_argument("--palette",action="append",choices=PALETTES)
    p.add_argument("--fps",type=int,choices=(20,30),default=30)
    p.add_argument("--jobs",type=int,choices=range(1,9),default=4)
    p.add_argument("--check",action="store_true",help="Decode and validate built output without writing")
    p.add_argument("--only",action="append",choices=[key for _,key,_ in records()],
                   help="Render selected assets in an existing pack and refresh its index/previews")
    a=p.parse_args()
    if a.check and a.zip_dir is not None:
        p.error("--check is read-only; omit --zip-dir")
    if a.check and a.only:
        p.error("--check validates every asset; omit --only")
    base=a.output.resolve()
    palettes=list(dict.fromkeys(a.palette or PALETTES))
    packs=[write_pack(base,palette,a.fps,a.jobs,a.check,a.only) for palette in palettes]
    preview(base,palettes,a.check,a.fps)
    if a.zip_dir is not None:
        zip_packs(base,packs,palettes,a.zip_dir)

if __name__=="__main__":
    main()

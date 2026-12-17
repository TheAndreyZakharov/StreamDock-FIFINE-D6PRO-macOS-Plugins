#!/usr/bin/env python3
"""Build original standalone StreamDock art. Dependencies: Python + Pillow."""
import argparse
from concurrent.futures import ProcessPoolExecutor
from hashlib import sha256
from io import BytesIO
import json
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
The artwork does not execute actions or sense VPN state. Pick VPN on/off manually
or assign the two pictures as separate states of a compatible action.
See README.md in the source repository for details.
"""

def dump(path, obj):
    path.write_text(json.dumps(obj, ensure_ascii=False, indent=2)+"\n",encoding="utf-8")

def png(im):
    bio=BytesIO()
    im.save(bio, format="PNG", optimize=True)
    return bio.getvalue()

def render(group,key,pair,i,n):
    art=Art(*pair,i/n)
    if group=="Navigation": art.nav(key)
    elif group=="Folders": art.folder(key.removeprefix("folder-"))
    else: art.glyph(key)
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
        strip.paste(images[i*n//8],(0,SIZE*i))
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
    prev=None
    with Image.open(gif) as im:
        assert im.info.get("loop")==0 and im.size==(SIZE,SIZE),gif
        for frame in ImageSequence.Iterator(im):
            creation=frame.convert("RGB")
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
    return gif.stat().st_size,len(holds)

def write_pack(base,palette,fps,jobs,check):
    dest=base/f"{ID_BASE}.{palette}.sdIconPack"
    rows=records()
    if len({key for _,key,_ in rows})!=len(rows): raise ValueError("duplicate asset ID")
    if not check:
        for group in SLUG: (dest/"icons"/SLUG[group]).mkdir(parents=True,exist_ok=True)
    work=[(str(dest),palette,fps,group,key,label) for group,key,label in rows]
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
    print(f"{palette}: {len(results)} GIF + PNG pairs, max {max(q[1] for q in results):,} bytes; "
          f"min {min(q[2] for q in results)} frames",flush=True)
    return dest

def preview(base, palettes, check):
    labels=["page-prev","scene-next","back","folder-battery","folder-system",
            "folder-calendar","folder-network","folder-media","siri","vpn-on","vpn-off",
            "settings","maps","server","spotify"]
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

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--output",type=Path,default=SOURCE/"packs")
    p.add_argument("--zip-dir",type=Path)
    p.add_argument("--palette",action="append",choices=PALETTES)
    p.add_argument("--fps",type=int,choices=(20,30),default=30)
    p.add_argument("--jobs",type=int,choices=range(1,9),default=4)
    p.add_argument("--check",action="store_true",help="Decode and validate built output without writing")
    a=p.parse_args()
    if a.check and a.zip_dir is not None:
        p.error("--check is read-only; omit --zip-dir")
    base=a.output.resolve()
    palettes=list(dict.fromkeys(a.palette or PALETTES))
    packs=[write_pack(base,palette,a.fps,a.jobs,a.check) for palette in palettes]
    preview(base,palettes,a.check)
    if a.zip_dir is not None:
        a.zip_dir.mkdir(parents=True,exist_ok=True)
        all_files=[]
        checks=[]
        for pack,palette in zip(packs,palettes):
            members=json.loads((pack/"icons.json").read_text())
            files=[pack/name for name in ("manifest.json","icons.json","icon.png","license.txt","HOW-TO.txt")]
            files += [pack/"icons"/item["path"] for item in members]
            checks.append(archive(a.zip_dir/f"fifine-key-art-{palette}.zip",base,files))
            all_files.extend(files)
        checks.append(archive(a.zip_dir/"fifine-key-art-all.zip",base,all_files+[base/"preview.png",base/"motion-preview.gif"]))
        (a.zip_dir/"SHA256SUMS").write_text("\n".join(checks)+"\n",encoding="ascii")

if __name__=="__main__":
    main()

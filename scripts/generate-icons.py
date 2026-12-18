#!/usr/bin/env python3
"""Original vector primitives for all D6 Pro library and action glyphs.
No font, network, cached bitmap, symbol-pack or placeholder values in the icons.
"""
import argparse
import colorsys
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
SCALE = 5
SIZE = 126
COLLECTIONS = json.loads((ROOT/'icons/palettes.json').read_text())
AA = getattr(Image, 'Resampling', Image).LANCZOS
PAPER = '#f3f7ff'
INK = '#000000'
PALETTE = {
    'activity': ('#ff638b', '#ffb365'),
    'ai_usage': ('#ad92ff', '#60e7ee'),
    'audio': ('#48d6ff', '#9aabff'),
    'battery': ('#65e5aa', '#d8f775'),
    'calendar': ('#ff776f', '#ffc48a'),
    'github': ('#5fdb82', '#b1ef7d'),
    'image_key': ('#5ce4d2', '#ffc182'),
    'media': ('#ff81ba', '#b2a0ff'),
    'rgb': ('#a17bff', '#6bffdc'),
    'spotify': ('#35e78f', '#affb77'),
    'system': ('#65a8ff', '#51ead7'),
    'weather': ('#ffc869', '#8ad9ff'),
    'poc': ('#90ccff', '#e1abff'),
}


def rgb(css):
    return tuple(bytes.fromhex(css[1:]))


def blend(first, second, k):
    return tuple(round(a*(1-k)+b*k) for a, b in zip(first, second))


def xy(*values):
    return tuple(round(v*SCALE) for v in values)


def point(x, y, radius, angle):
    rad = math.radians(angle)
    return x+radius*math.cos(rad), y+radius*math.sin(rad)


def spectrum(index, count):
    return tuple(round(c*255) for c in colorsys.hsv_to_rgb((index/count + 0.49) % 1, 0.64, 1))


def icon(family, symbol, variant=None):
    a, b = COLLECTIONS[variant] if variant else PALETTE[family]

    def prism(index, count):
        if variant:
            return blend(rgb(a),rgb(b),(1-math.cos(index*2*math.pi/count))/2)
        return spectrum(index,count)
    # All negative space is RGB zero. Lighting is confined to the glyph itself.
    im = Image.new('RGB', (SIZE*SCALE,SIZE*SCALE), INK)
    draw = ImageDraw.Draw(im)

    def circle(x, y, r, fill):
        draw.ellipse(xy(x-r,y-r,x+r,y+r),fill=fill)

    def rect(x1, y1, x2, y2, fill, radius=5, width=0):
        draw.rounded_rectangle(xy(x1,y1,x2,y2),radius=radius*SCALE,
                               fill=fill if not width else None,outline=fill if width else None,width=round(width*SCALE))

    def stroke(points, fill=PAPER, w=7, caps=True):
        draw.line([xy(*p) for p in points],fill=fill,width=round(w*SCALE),joint='curve')
        if caps:
            for p in [points[0],points[-1]]:
                circle(*p,w/2,fill)

    def arc(x,y,r,start,end,fill,w=7):
        count=max(3,math.ceil(abs(end-start)/3))
        stroke([point(x,y,r,start+i*(end-start)/count) for i in range(count+1)],fill,w)

    def ring(x,y,r,fill,w=7):
        arc(x,y,r,0,360,fill,w)

    def polygon(points,fill):
        draw.polygon([xy(*p) for p in points],fill=fill)

    def star(x,y,r,fill):
        polygon([point(x,y,r if i%2==0 else r*.34,i*45) for i in range(8)],fill)

    def check(x,y,r,fill,w=7):
        stroke([(x-r,y),(x-r*.27,y+r*.6),(x+r,y-r*.66)],fill,w)

    def cycle():
        arc(63,63,37,201,328,a,7)
        arc(63,63,37,21,148,b,7)
        stroke([(95,28),(95,45),(78,44)],a,7)
        stroke([(31,98),(31,81),(48,82)],b,7)

    def graph(heights,base=94,x=29,w=11,step=19):
        for i,h in enumerate(heights):
            rect(x+i*step,base-h,x+i*step+w,base,[a,b,PAPER][i%3],min(5,w//2))

    def clock(x,y,r,color=PAPER):
        ring(x,y,r,color,6)
        stroke([(x,y-r*.61),(x,y),(x+r*.45,y+r*.27)],color,6)

    def bolt(x,y,s,color):
        polygon([(x+dx*s,y+dy*s) for dx,dy in [(6,-23),(-15,4),(-3,4),(-7,23),(15,-5),(3,-5)]],color)

    def speaker():
        polygon([(25,52),(39,52),(58,36),(58,90),(39,74),(25,74)],PAPER)
        arc(57,63,20,-48,48,a,7)
        arc(57,63,38,-48,48,b,7)

    def waves(x, y, n=5, step=14):
        for i,h in enumerate([11,24,34,19,9][:n]):
            stroke([(x+i*step,y-h),(x+i*step,y+h)], [a,b,PAPER,b,a][i],8)

    def matrix(cols,rows,left,top,side,step):
        for y in range(rows):
            for x in range(cols):
                value=(x*17+y*7+4)%5
                color=[PAPER,b,a,blend(rgb(a),rgb(INK),.4),blend(rgb(a),rgb(INK),.7)][value]
                rect(left+x*step,top+y*step,left+x*step+side,top+y*step+side,color,3)

    def sun(x,y,r):
        circle(x,y,r,a)
        for angle in range(0,360,45):
            stroke([point(x,y,r+8,angle),point(x,y,r+15,angle)],a,5)

    def cloud(x,y,s=1):
        for dx,dy,r in [(-18,0,12),(0,-7,18),(19,0,12)]:
            circle(x+dx*s,y+dy*s,r*s,PAPER)
        rect(x-19*s,y,x+19*s,y+12*s,PAPER,1)

    def battery(x,y,w,h,amount):
        rect(x,y,x+w,y+h,PAPER,8,5)
        rect(x+w+3,y+h*.33,x+w+8,y+h*.67,PAPER,2)
        rect(x+9,y+9,x+9+max(3,(w-18)*amount),y+h-9,a,3)

    def calendar():
        rect(28,33,98,98,PAPER,11,6)
        rect(28,33,98,54,a,7)
        rect(28,43,98,54,a,1)
        for x in [45,81]:
            stroke([(x,26),(x,39)],PAPER,6)

    c = symbol
    if family == 'spotify':
        if c == 'plugin':
            ring(63,63,37,a,7)
            for i,h in enumerate([7,14,21,14,7]):
                x = 41+i*11
                stroke([(x,63-h),(x,63+h)],PAPER if i%2 else b,6)
        elif c == 'track':
            rect(24,27,102,99,a,12,6)
            circle(61,63,23,PAPER)
            circle(61,63,14,INK)
            circle(61,63,5,b)
            stroke([(87,37),(87,51),(78,66)],b,5)
    elif family == 'activity':
        if c == 'plugin':
            arc(63,63,35,-90,206,a,9)
            arc(63,63,22,-90,164,b,9)
            arc(63,63,9,-90,115,PAPER,8)
        elif c == 'time':
            arc(63,67,31,-90,225,a,7)
            stroke([(63,47),(63,67),(78,76)],PAPER,7)
            stroke([(55,23),(71,23)],b,6)
            stroke([(87,40),(93,34)],PAPER,6)
        elif c == 'application':
            rect(26,30,94,88,PAPER,10,6)
            stroke([(29,49),(90,49)],PAPER,5)
            circle(40,40,3,a)
            circle(85,81,25,INK)
            clock(85,81,19,a)
        elif c == 'goal':
            arc(59,67,33,-17,287,a,7)
            arc(59,67,19,-7,277,PAPER,6)
            circle(59,67,5,b)
            stroke([(59,67),(91,35)],b,6)
            polygon([(81,46),(81,31),(95,19),(95,31),(107,31),(94,45)],b)
        elif c == 'control':
            arc(63,63,36,-60,220,a,7)
            stroke([(52,48),(52,78)],PAPER,10)
            stroke([(74,48),(74,78)],PAPER,10)
            circle(53,28,4,b)
        elif c == 'graph':
            graph([29,48,39,65])
    elif family == 'ai_usage':
        if c == 'plugin':
            star(57,65,41,a)
            star(57,65,21,PAPER)
            star(88,34,15,b)
            star(93,88,10,b)
        elif c == 'dual':
            arc(44,60,22,-72,203,a,8)
            arc(83,66,22,100,374,b,8)
            circle(44,60,5,PAPER)
            circle(83,66,5,PAPER)
        elif c == 'single':
            arc(63,63,35,-90,185,a,9)
            star(63,63,22,PAPER)
            circle(39,38,5,b)
        elif c == 'countdown':
            for points in [[(36,30),(90,30)],[(36,96),(90,96)]]:
                stroke(points,a,7)
            stroke([(43,31),(43,43),(83,82),(83,95)],PAPER,6)
            stroke([(83,31),(83,43),(43,82),(43,95)],PAPER,6)
            polygon([(50,85),(63,73),(76,85)],b)
        elif c == 'overview':
            for i,width in enumerate([46,31,59]):
                y=41+i*22
                rect(30,y-5,96,y+5,blend(rgb(a),rgb(INK),.71))
                rect(30,y-5,30+width,y+5,[a,b,PAPER][i])
    elif family == 'audio':
        if c == 'plugin':
            arc(63,64,35,180,360,PAPER,7)
            rect(24,58,41,88,a,8)
            rect(85,58,102,88,a,8)
            for x,h in [(53,7),(63,16),(73,10)]:
                stroke([(x,70-h),(x,70+h)],b,5)
        elif c == 'input':
            rect(49,24,77,72,PAPER,14,6)
            arc(63,58,26,0,180,a,7)
            stroke([(63,84),(63,99)],a,6)
            stroke([(49,99),(77,99)],b,6)
        elif c == 'output':
            speaker()
        elif c == 'cycle':
            cycle()
            for x,h in [(52,7),(63,16),(74,11)]:
                stroke([(x,63-h),(x,63+h)],PAPER,6)
        elif c == 'toggle':
            arc(36,64,22,180,360,PAPER,5)
            rect(13,60,25,80,a,5)
            rect(47,60,59,80,a,5)
            rect(77,41,106,81,b,6)
            circle(91.5,68,8,INK)
            circle(91.5,52,3,PAPER)
            stroke([(40,29),(79,29)],a,5)
            stroke([(72,22),(79,29),(72,36)],a,5)
            stroke([(84,96),(45,96)],b,5)
            stroke([(52,89),(45,96),(52,103)],b,5)
        elif c == 'profile':
            for i,position in enumerate([47,79,55]):
                y=39+i*24
                stroke([(31,y),(95,y)],PAPER,5)
                circle(position,y,12,INK)
                ring(position,y,8,[a,b,a][i],6)
        elif c == 'lock':
            arc(63,50,20,180,360,a,7)
            stroke([(43,50),(43,59)],a,7)
            stroke([(83,50),(83,59)],a,7)
            rect(32,53,94,96,PAPER,10)
            for x,h in [(52,5),(63,11),(74,7)]:
                stroke([(x,75-h),(x,75+h)],INK,6)
        elif c == 'status':
            waves(35,63)
    elif family == 'battery':
        if c == 'plugin':
            arc(63,63,35,-58,232,a,7)
            bolt(63,63,1.23,b)
        elif c == 'device':
            battery(24,40,71,46,.83)
        elif c == 'carousel':
            cycle()
            bolt(63,63,.88,PAPER)
        elif c == 'overview':
            for i,w in enumerate([46,30,17]):
                y=34+i*22
                rect(30,y,91,y+15,blend(rgb(a),rgb(INK),.74))
                rect(30,y,30+w,y+15,[b,a,PAPER][i])
                rect(94,y+4,98,y+11,PAPER,2)
    elif family == 'calendar':
        if c in ('plugin','today','tomorrow'):
            calendar()
            if c == 'plugin':
                for x in [45,63,81]:
                    for y in [66,81]:
                        circle(x,y,5,a if x==63 and y==81 else PAPER)
            elif c == 'today':
                check(63,74,17,a,7)
            else:
                stroke([(44,74),(80,74)],a,7)
                stroke([(69,63),(80,74),(69,85)],a,7)
        elif c == 'next':
            clock(58,62,31)
            circle(85,83,20,INK)
            stroke([(79,71),(92,83),(79,95)],a,8)
        elif c == 'reminders':
            for i in range(3):
                y=39+i*24
                if i==0:
                    check(38,y,10,a,5)
                else:
                    ring(38,y,7,b,4)
                stroke([(60,y),(95,y)],PAPER,6)
        elif c == 'overview':
            rect(26,27,54,98,a,7)
            rect(63,27,100,56,PAPER,7)
            rect(63,65,100,98,b,7)
    elif family == 'github':
        if c == 'plugin':
            stroke([(43,38),(43,90)],a,7)
            stroke([(43,77),(83,56),(83,38)],a,7)
            for x,y in [(43,34),(83,34),(43,93)]:
                circle(x,y,12,PAPER);circle(x,y,5,INK)
        elif c == 'count':
            stroke([(28,63),(98,63)],PAPER,6)
            circle(63,63,26,INK)
            ring(63,63,21,a,7)
            stroke([(63,54),(63,72)],PAPER,5)
            stroke([(54,63),(72,63)],PAPER,5)
        elif c == 'graph':
            matrix(7,7,22,22,10,12)
        elif c == 'streak':
            polygon([(63,21),(81,44),(82,57),(92,48),(96,70),(87,91),(70,101),
                     (48,98),(33,83),(30,63),(42,42),(47,58),(58,44)],a)
            polygon([(62,59),(78,79),(72,93),(59,96),(49,86),(50,76)],PAPER)
        elif c == 'overview':
            matrix(3,3,27,30,10,14)
            for y in [35,49,63]:
                stroke([(76,y),(96,y)],PAPER,5)
            stroke([(29,91),(47,80),(68,90),(95,78)],b,6)
    elif family == 'image_key':
        if c == 'plugin':
            rect(23,32,103,94,a,12,6)
            circle(76,49,7,b)
            stroke([(35,81),(53,62),(66,75),(75,68),(91,81)],PAPER,5)
        elif c == 'image':
            rect(26,26,100,100,b,9,6)
            circle(75,47,7,PAPER)
            polygon([(37,86),(54,62),(75,86)],a)
            polygon([(65,86),(79,69),(89,86)],PAPER)
    elif family == 'media':
        if c == 'plugin':
            rect(24,33,102,93,a,12,6)
            polygon([(55,46),(81,63),(55,80)],PAPER)
        elif c == 'tile':
            for y in range(3):
                for x in range(5):
                    left=21+17*x;top=38+17*y
                    rect(left,top,left+15,top+15,blend(rgb(a),rgb(b),(x+y)/6),3)
            circle(63,63,20,INK)
            polygon([(57,51),(75,63),(57,75)],PAPER)
    elif family == 'rgb':
        if c == 'plugin':
            for i in range(18):
                circle(*point(63,63,35,i*20),5,prism(i,18))
            star(63,63,19,PAPER)
        elif c == 'toggle':
            arc(63,66,32,-50,230,b,8)
            stroke([(63,24),(63,60)],PAPER,8)
        elif c == 'preset':
            for i in range(3):
                x,y=point(63,64,21,120*i-90)
                circle(x,y,22,prism(i,3))
                circle(x,y,9,PAPER)
        elif c == 'effect':
            for i in range(12):
                j=i*30
                stroke([point(63,63,18,j-20),point(63,63,38,j)],prism(i,12),8)
        elif c == 'brightness':
            for i in range(8):
                angle=i*45
                stroke([point(63,63,30,angle),point(63,63,39,angle)],prism(i,8),6)
            ring(63,63,18,PAPER,6)
            draw.pieslice(xy(48,48,78,78),90,270,fill=PAPER)
    elif family == 'system':
        if c == 'plugin':
            rect(35,35,91,91,a,10,6)
            for n in [48,63,78]:
                for edge,out in [(35,25),(91,101)]:
                    stroke([(n,edge),(n,out)],b,5)
                    stroke([(edge,n),(out,n)],b,5)
            rect(51,51,75,75,PAPER,6)
        elif c == 'metric':
            arc(63,72,36,160,302,a,8)
            arc(63,72,36,319,380,b,8)
            stroke([(63,72),(79,52)],PAPER,7)
            circle(63,72,7,PAPER)
        elif c == 'overview':
            for i in range(4):
                x=29+38*(i%2);y=29+38*(i//2)
                rect(x,y,x+30,y+30,[a,PAPER,PAPER,b][i],7,6 if i in (1,2) else 0)
        elif c == 'graph':
            stroke([(28,34),(28,91),(99,91)],PAPER,6)
            stroke([(40,70),(55,50),(71,63),(96,35)],b,7)
            circle(96,35,6,a)
        elif c == 'carousel':
            cycle()
            stroke([(44,65),(53,65),(60,50),(67,76),(74,63),(82,63)],PAPER,5)
    elif family == 'weather':
        if c == 'plugin':
            sun(49,44,13)
            cloud(70,77,1.08)
        elif c == 'current':
            sun(63,63,22)
        elif c == 'forecast':
            cloud(63,56,1.17)
            for x in [44,63,82]:
                stroke([(x,81),(x-5,93)],b,6)
        elif c == 'metric':
            rect(43,27,65,83,PAPER,11,6)
            circle(54,82,18,PAPER)
            circle(54,82,11,a)
            stroke([(54,52),(54,82)],a,7)
            for i in range(3):
                stroke([(77,37+13*i),(90 if i!=1 else 85,37+13*i)],b,5)
        elif c == 'overview':
            sun(42,42,9)
            cloud(85,48,.6)
            for y,w in [(77,62),(92,40)]:
                stroke([(30,y),(30+w,y)],b,6)
        elif c == 'carousel':
            cycle()
            sun(63,63,8)
    elif family == 'poc':
        stroke([(44,37),(24,63),(44,89)],a,7)
        stroke([(82,37),(102,63),(82,89)],b,7)
        stroke([(71,33),(55,93)],PAPER,6)
    # A diagonal enamel highlight helps identify the same family at thumbnail size.
    # Apply it only to non-black pixels, keeping counters and the entire field black.
    image = im.resize((SIZE,SIZE),AA)
    pixels=image.load()
    for y in range(SIZE):
        for x in range(SIZE):
            pixel = pixels[x,y]
            if max(pixel)==0:
                continue
            d=max(0,min(1,(x*0.4+y*0.6-24)/80))
            light=(1-d)**2*0.30*min(1,max(pixel)/200)
            pixels[x,y]=blend(blend(pixel,(0,0,0),0.17*d*d),(255,255,255),light)
    return image


def entries(folder):
    path = ROOT/'research/poc' if folder=='poc' else ROOT/'plugins'/folder
    bundle, = path.glob('*.sdPlugin')
    metadata = json.loads((bundle/'manifest.json').read_text())
    if folder=='poc':
        return [('Prototype', bundle/'images/action.png')]
    return [(metadata['Name'], bundle/metadata['Icon'])] + [
        (action['Name'], bundle/action['Icon']) for action in metadata['Actions']]


def sheet(rows):
    # Labels belong to the contact sheet only, never the plugin bitmaps.
    width = max(1130, 62 + 154 * max(len(row)-1 for _,row in rows) + SIZE)
    height = max(1904, 82 + len(rows)*164)
    sheet = Image.new('RGB',(width,height),'#080c14')
    draw = ImageDraw.Draw(sheet)
    font = ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Bold.ttf',14)
    heading = ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Bold.ttf',27)
    action_count = sum(len(row)-1 for _,row in rows)
    draw.text((33,24),f'D6 PRO     /     BLACK     /     {len(rows)} PLUGINS     +     {action_count} ACTIONS',font=heading,fill=PAPER)
    for i,(family,row) in enumerate(rows):
        y=82+i*164
        for j,(label,image) in enumerate(row):
            x=31+j*154
            sheet.paste(image,(x,y))
            if j==0:
                draw.line((x+140,y+5,x+140,y+122),width=1,fill='#273542')
            label=label.replace('Contribution ', '').replace('Codex ', '').replace('GitHub Contributions','GitHub').replace('Headphones ↔ Speakers','Output Toggle')
            draw.text((x+63,y+141),label,font=font,anchor='mm',fill=PALETTE[family][0] if j==0 else '#bcc9d7')
    output = ROOT/'dist/ICONS.png'
    output.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(output)


def collection(image, family, path, check):
    # Generate each variant from vector geometry, not a hue-shifted thumbnail.
    for name in ['multicolor', *COLLECTIONS]:
        target = ROOT/'icons'/name/family/path.name
        value = image if name=='multicolor' else icon(family,path.stem,name)
        if check:
            with Image.open(target) as actual:
                if actual.size!=(SIZE,SIZE) or actual.convert('RGB').tobytes()!=value.tobytes():
                    raise SystemExit(f'Out of sync: {target}')
        else:
            target.parent.mkdir(parents=True,exist_ok=True)
            value.save(target)


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('family',nargs='?',default='all',choices=[*PALETTE,'all'])
    parser.add_argument('--check',action='store_true')
    args=parser.parse_args()
    rows=[]
    seen=set()
    for family in PALETTE if args.family=='all' else [args.family]:
        row=[]
        for label,path in entries(family):
            image=icon(family,path.stem)
            if any(image.getpixel(pt)!=(0,0,0) for pt in [(0,0),(0,125),(125,0),(125,125)]):
                raise SystemExit(f'Icon field is not black: {path.name}')
            pixels=image.tobytes()
            if pixels in seen or not image.getbbox():
                raise SystemExit(f'Blank or duplicate icon: {path.name}')
            seen.add(pixels)
            if args.check:
                with Image.open(path) as actual:
                    if actual.size!=(SIZE,SIZE) or actual.convert('RGB').tobytes()!=pixels:
                        raise SystemExit(f'Out of sync: {path}')
            else:
                image.save(path)
            if family != 'poc':
                collection(image,family,path,args.check)
            row.append((label,image))
        if family!='poc':
            rows.append((family,row))
    if args.family=='all':
        assert len(seen)==57
        if not args.check:
            sheet(rows)
    print(('Verified' if args.check else 'Generated'),len(seen),'unique 126x126 icons and',sum(len(row) for _,row in rows)*7,'collection PNGs')


if __name__ == '__main__':
    main()

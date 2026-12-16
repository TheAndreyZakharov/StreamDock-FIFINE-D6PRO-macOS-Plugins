#!/usr/bin/env python3
"""Generate black-background GitHub contribution icons."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

images = Path(__file__).resolve().parents[1] / 'plugins/github/com.theandreyzakharov.fifine.github.sdPlugin/images'
images.mkdir(parents=True,exist_ok=True)
font='/System/Library/Fonts/Supplemental/Arial Bold.ttf'
for mode,heading,value,footer,color in [
    ('count','GITHUB','2481','CONTRIBUTIONS','#65cf83'),
    ('graph','GITHUB','▦','8 WEEKS','#82d99b'),
    ('streak','STREAK','24','DAYS','#99e6af'),
    ('overview','GITHUB','12 / 45','TODAY / WEEK','#73c991'),
]:
    image=Image.new('RGB',(126,126),'#05070b')
    draw=ImageDraw.Draw(image)
    draw.ellipse((24,24,102,102),outline='#24392b',width=3)
    draw.arc((24,24,102,102),220,485,fill=color,width=4)
    if mode=='graph':
        for row in range(5):
            for col in range(8):
                draw.rectangle((13+col*13,36+row*11,21+col*13,43+row*11),fill=color if (row*3+col)%4 else '#25472d')
    for text,y,size,tint in [(heading,11,11,color),(value,47,25 if len(value)<6 else 19,'#ffffff'),(footer,109,9,color)]:
        if mode=='graph' and text==value: continue
        face=ImageFont.truetype(font,size)
        box=draw.textbbox((0,0),text,font=face)
        draw.text(((126-box[2]+box[0])/2,y),text,font=face,fill=tint)
    image.save(images/f'{mode}.png')

#!/usr/bin/env python3
"""Generate a black Media Canvas tile icon."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
path=Path(__file__).resolve().parents[1]/'plugins/media/com.theandreyzakharov.fifine.media.sdPlugin/images/tile.png'
path.parent.mkdir(parents=True,exist_ok=True)
im=Image.new('RGB',(126,126),'#05070b');d=ImageDraw.Draw(im)
for row in range(3):
 for col in range(5):
  x,y=15+col*20,28+row*20
  d.rectangle((x,y,x+17,y+17),outline='#3b7289',width=1)
d.rectangle((55,48,72,65),fill='#77d8ea')
f=ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Bold.ttf',11)
d.text((17,9),'MEDIA CANVAS',font=f,fill='#e9f6fa')
d.text((38,103),'5 × 3',font=f,fill='#77d8ea')
im.save(path)

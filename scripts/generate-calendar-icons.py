#!/usr/bin/env python3
"""Generate black-background Calendar action icons."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

images = Path(__file__).resolve().parents[1] / 'plugins/calendar/com.theandreyzakharov.fifine.calendar.sdPlugin/images'
images.mkdir(parents=True, exist_ok=True)
font = '/System/Library/Fonts/Supplemental/Arial Bold.ttf'
for mode, heading, value, footer, color in [
    ('today','TODAY','4','LEFT','#6ad7ee'),
    ('tomorrow','TOMORROW','5','EVENTS','#a99df1'),
    ('next','NEXT','14:30','MEETING','#7fe4ad'),
    ('reminders','TASKS','6','DUE TODAY','#ecc57d'),
    ('overview','CALENDAR','4 / 5','TODAY / NEXT','#8dc5ed'),
]:
    image = Image.new('RGB',(126,126),'#05070b')
    draw = ImageDraw.Draw(image)
    draw.ellipse((24,24,102,102),outline='#263640',width=3)
    draw.arc((24,24,102,102),220,485,fill=color,width=4)
    for text,y,size,tint in [(heading,11,11,color),(value,45,30 if len(value)<3 else 22,'#ffffff'),(footer,109,9,color)]:
        face=ImageFont.truetype(font,size)
        box=draw.textbbox((0,0),text,font=face)
        draw.text(((126-box[2]+box[0])/2,y),text,font=face,fill=tint)
    image.save(images / f'{mode}.png')

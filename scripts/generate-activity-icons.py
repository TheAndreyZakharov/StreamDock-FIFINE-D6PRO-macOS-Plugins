#!/usr/bin/env python3
"""Generate black-background Activity Tracker action icons."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

images = Path(__file__).resolve().parents[1] / 'plugins/activity/com.theandreyzakharov.fifine.activity.sdPlugin/images'
images.mkdir(parents=True, exist_ok=True)
font = '/System/Library/Fonts/Supplemental/Arial Bold.ttf'

for mode, heading, value, footer, color in [
    ('time', 'TODAY', '5h 42m', 'ACTIVE TIME', '#65d7ef'),
    ('application', 'APPLICATION', '2h 15m', 'TODAY', '#a6a1f2'),
    ('goal', 'GOAL', '71%', '5h 42m / 8h', '#72dca8'),
    ('graph', '7 DAYS', '', '32h 15m', '#65d7ef'),
    ('control', 'TRACKING', 'Ⅱ', 'TAP TO PAUSE', '#edbd75'),
]:
    image = Image.new('RGB', (126, 126), '#05070b')
    draw = ImageDraw.Draw(image)
    draw.ellipse((23, 23, 103, 103), outline='#26333d', width=3)
    draw.arc((23, 23, 103, 103), 225, 480, fill=color, width=4)
    if mode == 'graph':
        for i, height in enumerate([9, 20, 32, 25, 39, 17, 12]):
            x = 29 + i * 10
            draw.rounded_rectangle((x, 84-height, x+6, 84), radius=2, fill=color)
    for text, y, size, tint in [(heading, 12, 11, color), (value, 49, 20 if mode != 'control' else 31, '#ffffff'), (footer, 109, 9, color)]:
        face = ImageFont.truetype(font, size)
        box = draw.textbbox((0, 0), text, font=face)
        draw.text(((126 - box[2] + box[0]) / 2, y), text, font=face, fill=tint)
    image.save(images / f'{mode}.png')

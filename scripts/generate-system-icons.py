#!/usr/bin/env python3
"""Generate distinct System Monitor action icons on black key backgrounds."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

root = Path(__file__).resolve().parents[1]
images = root / 'plugins/system/com.theandreyzakharov.fifine.system.sdPlugin/images'
images.mkdir(parents=True, exist_ok=True)
font_path = '/System/Library/Fonts/Supplemental/Arial Bold.ttf'


def label(draw, y, text, size, color):
    font = ImageFont.truetype(font_path, size)
    box = draw.textbbox((0, 0), text, font=font)
    draw.text(((126 - (box[2] - box[0])) / 2, y), text, font=font, fill=color)


for mode, title, glyph, color in [
    ('metric', 'CPU', '32%', '#67d5ec'),
    ('overview', 'SYSTEM', 'CPU  RAM', '#b8a5f1'),
    ('graph', 'GRAPH', 'TREND', '#72d7a1'),
    ('carousel', 'CAROUSEL', 'NEXT', '#edbf79'),
]:
    image = Image.new('RGB', (126, 126), '#05070b')
    draw = ImageDraw.Draw(image)
    draw.ellipse((24, 25, 102, 103), outline='#233640', width=3)
    draw.arc((24, 25, 102, 103), 225, 495, fill=color, width=4)
    label(draw, 12, title, 11, '#d8e9ee')
    label(draw, 49, glyph, 24 if len(glyph) < 6 else 14, '#ffffff')
    label(draw, 109, 'MACOS', 9, color)
    image.save(images / f'{mode}.png')

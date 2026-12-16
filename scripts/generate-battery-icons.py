#!/usr/bin/env python3
"""Generate the three Battery Monitor action icons with a black background."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

root = Path(__file__).resolve().parents[1]
images = root / 'plugins/battery/com.theandreyzakharov.fifine.battery.sdPlugin/images'
images.mkdir(parents=True, exist_ok=True)
font_path = '/System/Library/Fonts/Supplemental/Arial Bold.ttf'


def font(size):
    return ImageFont.truetype(font_path, size)


def centered(draw, y, label, size, fill):
    box = draw.textbbox((0, 0), label, font=font(size))
    draw.text(((126 - (box[2] - box[0])) / 2, y), label, font=font(size), fill=fill)


for mode, symbol, color in [
    ('device', '78%', '#75e2a5'),
    ('carousel', '2/4', '#61c9ed'),
    ('overview', 'ALL', '#e4be7d'),
]:
    image = Image.new('RGB', (126, 126), '#05070b')
    draw = ImageDraw.Draw(image)
    draw.ellipse((24, 25, 102, 103), outline='#24404a', width=4)
    draw.arc((24, 25, 102, 103), 225, 510, fill=color, width=5)
    centered(draw, 12, mode.upper(), 12, '#d8e9ee')
    centered(draw, 48, symbol, 25, '#ffffff')
    centered(draw, 110, 'BATTERY', 9, color)
    image.save(images / f'{mode}.png')

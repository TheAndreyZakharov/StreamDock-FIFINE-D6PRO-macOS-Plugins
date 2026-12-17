#!/usr/bin/env python3
"""Generate readable Audio Switcher action icons on black backgrounds."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

root = Path(__file__).resolve().parents[1] / 'plugins/audio/com.theandreyzakharov.fifine.audio.sdPlugin/images'
root.mkdir(parents=True, exist_ok=True)
font = ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Bold.ttf', 11)
large = ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Bold.ttf', 33)
for name, title, glyph in [
    ('input', 'MIC INPUT', 'M'),
    ('output', 'OUTPUT', '♪'),
    ('cycle', 'CYCLE OUT', '↻'),
    ('profile', 'PROFILE', 'P'),
    ('lock', 'MIC LOCK', 'L'),
    ('status', 'AUDIO', '◉'),
]:
    image = Image.new('RGB', (126, 126), '#05070b')
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((4, 4, 121, 121), radius=15, outline='#245669', width=2)
    draw.ellipse((29, 28, 97, 96), outline='#59cde5', width=3)
    box = draw.textbbox((0, 0), glyph, font=large)
    draw.text(((126-(box[2]-box[0]))/2, 43), glyph, font=large, fill='#bceffc')
    box = draw.textbbox((0, 0), title, font=font)
    draw.text(((126-(box[2]-box[0]))/2, 103), title, font=font, fill='#eafaff')
    image.save(root / f'{name}.png')

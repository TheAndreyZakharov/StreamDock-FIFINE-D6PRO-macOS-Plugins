#!/usr/bin/env python3
"""Generate Codex limit action icons on black backgrounds."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

root = Path(__file__).resolve().parents[1] / 'plugins/ai_usage/com.theandreyzakharov.fifine.aiusage.sdPlugin/images'
root.mkdir(parents=True, exist_ok=True)
font = ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Bold.ttf', 12)
small = ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Bold.ttf', 10)
for name in ('dual', 'single', 'countdown', 'overview'):
    image = Image.new('RGB', (126, 126), '#05070b')
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((3, 3, 122, 122), radius=15, outline='#245669', width=2)
    d.text((40, 10), 'CODEX', font=font, fill='#f0fbff')
    if name == 'dual':
        for x, color in ((12, '#6bdc9b'), (68, '#e8c965')):
            d.arc((x, 38, x+46, 84), 40, 310, fill=color, width=4)
        d.text((22, 57), '5H', font=small, fill='white')
        d.text((78, 57), '7D', font=small, fill='white')
    elif name == 'single':
        d.arc((32, 33, 94, 95), 30, 320, fill='#6bdc9b', width=5)
        d.text((48, 58), '5H', font=font, fill='white')
    elif name == 'countdown':
        d.arc((32, 33, 94, 95), 30, 320, fill='#60cee8', width=5)
        d.text((39, 58), '2h18', font=small, fill='white')
    else:
        d.text((24, 49), '5H   78%', font=font, fill='#6bdc9b')
        d.text((24, 71), '7D   43%', font=font, fill='#e8c965')
    d.text((28, 103), name.upper(), font=small, fill='#8edff0')
    image.save(root / f'{name}.png')

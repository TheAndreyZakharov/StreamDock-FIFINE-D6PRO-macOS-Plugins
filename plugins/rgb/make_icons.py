from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import math

target = Path(__file__).parent / 'com.theandreyzakharov.fifine.rgb.sdPlugin/images'
target.mkdir(parents=True, exist_ok=True)
font = ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Bold.ttf', 18)
small = ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Bold.ttf', 13)
for name, caption, tint in [
    ('toggle', 'POWER', (0, 220, 190)),
    ('preset', 'COLOR', (77, 160, 255)),
    ('effect', 'EFFECT', (193, 103, 255)),
    ('brightness', 'LIGHT', (255, 190, 68)),
]:
    image = Image.new('RGB', (126, 126), (0, 0, 0))
    draw = ImageDraw.Draw(image)
    for i in range(23):
        angle = i * 2 * math.pi / 23 - math.pi / 2
        x = 63 + 44 * math.cos(angle)
        y = 60 + 44 * math.sin(angle)
        color = tint if i % 3 else tuple(round(c * .5) for c in tint)
        draw.ellipse((x-3, y-3, x+3, y+3), fill=color)
    box = draw.textbbox((0, 0), caption, font=font)
    draw.text(((126-(box[2]-box[0]))/2, 47), caption, font=font, fill='white')
    sub = 'D6 PRO'
    box = draw.textbbox((0, 0), sub, font=small)
    draw.text(((126-(box[2]-box[0]))/2, 106), sub, font=small, fill=tint)
    image.save(target / f'{name}.png')

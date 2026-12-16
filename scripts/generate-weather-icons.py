"""Generate the five dark, readable Weather action icons (development only)."""

from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "plugins/weather/com.theandreyzakharov.fifine.weather.sdPlugin/images"
OUT.mkdir(parents=True, exist_ok=True)
FONT = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 12)
BIG = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 30)


def base(label):
    image = Image.new("RGB", (126, 126), "#05070b")
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((5, 5, 120, 120), radius=20, outline="#27424f", width=2)
    draw.text((63, 106), label, font=FONT, fill="#d9ecf2", anchor="mm")
    return image, draw


image, d = base("CURRENT")
d.ellipse((25, 17, 100, 92), outline="#41c7eb", width=3)
d.ellipse((45, 30, 69, 54), fill="#ffd479")
d.ellipse((52, 54, 93, 73), fill="#c7e0ec")
d.ellipse((31, 57, 74, 76), fill="#c7e0ec")
d.rounded_rectangle((31, 61, 95, 76), radius=5, fill="#c7e0ec")
image.save(OUT / "current.png")

image, d = base("METRIC")
d.ellipse((24, 16, 102, 94), outline="#3bbfde", width=3)
d.polygon([(63, 30), (43, 61), (44, 71), (51, 78), (63, 81), (75, 78), (82, 71), (83, 61)], fill="#64c5ee")
d.text((63, 63), "%", font=BIG, fill="#07111b", anchor="mm")
image.save(OUT / "metric.png")

image, d = base("FORECAST")
d.rounded_rectangle((29, 26, 97, 84), radius=8, outline="#78cbec", width=3)
d.rectangle((31, 42, 95, 44), fill="#78cbec")
d.line((46, 21, 46, 34), fill="#dbeaf3", width=4)
d.line((80, 21, 80, 34), fill="#dbeaf3", width=4)
d.ellipse((46, 50, 66, 70), fill="#ffd479")
d.ellipse((54, 64, 80, 73), fill="#c9dfeb")
image.save(OUT / "forecast.png")

image, d = base("OVERVIEW")
for x, y, color in [(34, 30, "#ffd479"), (72, 30, "#64c5ee"), (34, 67, "#a4e0d0"), (72, 67, "#c4b2f8")]:
    d.rounded_rectangle((x, y, x + 24, y + 24), radius=5, fill=color)
image.save(OUT / "overview.png")

image, d = base("CAROUSEL")
d.arc((27, 24, 99, 96), 200, 20, fill="#3fc8e9", width=5)
d.arc((27, 24, 99, 96), 20, 200, fill="#ffd479", width=5)
d.polygon([(93, 29), (102, 40), (88, 42)], fill="#3fc8e9")
d.polygon([(33, 90), (23, 80), (38, 77)], fill="#ffd479")
d.ellipse((51, 48, 75, 72), fill="#dbeef5")
image.save(OUT / "carousel.png")

#!/usr/bin/env python3
"""Compare 58% / 29% native-loopback Battery and Codex previews by meter pixels.

Generate Battery PNGs by setting FIFINE_BATTERY_FRAMES for the Battery protocol
test. Supply the directory of Codex title-test PNGs as the second argument.
"""
import argparse
from pathlib import Path

from PIL import Image

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('battery', type=Path)
parser.add_argument('codex', type=Path)
args = parser.parse_args()


def meter(path: Path, mode: str):
    with Image.open(path) as png:
        assert png.size == (126, 126), path
        colors = png.convert('RGB').load()
        result = {}
        for y in range(126):
            for x in range(126):
                # Ignore reset-credit badges and the label-row swatches. The
                # latter aren't part of the actual semicircle progress paths.
                if x < 30 and y < 26 or mode == 'semicircles' and x < 15 and y > 78:
                    continue
                rgb = colors[x, y]
                if max(rgb) >= 100 and max(rgb) - min(rgb) >= 64:
                    result[x, y] = rgb
        return result


for mode in ('rings', 'bars', 'concentric', 'semicircles'):
    for title in ('on', 'off'):
        battery = meter(args.battery / f'{mode}-2-{title}.png', mode)
        codex = meter(args.codex / f'codex-title-dual-{mode}-{title}.png', mode)
        assert min(len(battery), len(codex)) > 200
        overlap = set(battery) & set(codex)
        similarity = len(overlap) / len(set(battery) | set(codex))
        color_error = sum(sum(abs(a-b) for a,b in zip(battery[point], codex[point])) for point in overlap)
        assert similarity >= 0.97 and color_error / (len(overlap) * 3) < 3, (mode, title, similarity)
        print(f'{mode}/{title}: {similarity:.1%} meter-pixel overlap')

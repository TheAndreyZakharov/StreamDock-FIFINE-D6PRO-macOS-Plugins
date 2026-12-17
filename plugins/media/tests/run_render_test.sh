#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
test_dir=$(mktemp -d "${TMPDIR:-/tmp}"/fifine-media-test.XXXXXX)
trap 'rm -rf "$test_dir"' EXIT
python3 - "$test_dir" <<'PY'
from pathlib import Path
from PIL import Image, ImageDraw
import sys
folder = Path(sys.argv[1])
image = Image.new('RGB', (630, 378), 'black')
draw = ImageDraw.Draw(image)
for row, color in enumerate(['red', 'green', 'blue']):
    draw.rectangle((0, row*126, 629, (row+1)*126-1), fill=color)
image.save(folder / 'stripes.png')
frames = []
for x in (5, 25):
    frame = Image.new('RGB', (40, 40), 'black')
    ImageDraw.Draw(frame).rectangle((x, 10, x+9, 19), fill='red')
    frames.append(frame)
frames[0].save(folder / 'moving.gif', save_all=True, append_images=frames[1:], duration=[100, 150], loop=0, optimize=True)
PY
swiftc -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$root/plugins/media/com.theandreyzakharov.fifine.media.sdPlugin/helper/PickerTransfer.swift" \
  "$root/plugins/media/com.theandreyzakharov.fifine.media.sdPlugin/native/CanvasMedia.swift" \
  "$root/plugins/media/com.theandreyzakharov.fifine.media.sdPlugin/native/CanvasVideo.swift" \
  "$root/plugins/media/tests/render_test.swift" -o "$test_dir/render-test"
"$test_dir/render-test" "$test_dir/stripes.png" "$test_dir/moving.gif"
swiftc -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$root/plugins/media/com.theandreyzakharov.fifine.media.sdPlugin/helper/PickerTransfer.swift" \
  "$root/plugins/media/tests/picker_transfer.swift" -o "$test_dir/picker-transfer"
"$test_dir/picker-transfer"

swiftc -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$root/plugins/media/com.theandreyzakharov.fifine.media.sdPlugin/native/WallPipe.swift" \
  "$root/plugins/media/tests/pipe_test.swift" -o "$test_dir/pipe-test"
"$test_dir/pipe-test"
if command -v ffmpeg >/dev/null; then
  ffmpeg -hide_banner -loglevel error -y -f lavfi -i 'testsrc2=size=630x378:rate=5:duration=2' \
    -c:v libx264 -pix_fmt yuv420p "$test_dir/moving.mp4"
  swiftc -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
    "$root/plugins/media/com.theandreyzakharov.fifine.media.sdPlugin/native/CanvasVideo.swift" \
    "$root/plugins/media/tests/video_test.swift" -o "$test_dir/video-test"
  "$test_dir/video-test" "$test_dir/moving.mp4"
fi

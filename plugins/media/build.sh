#!/usr/bin/env bash
set -euo pipefail
bundle="$(cd "$(dirname "$0")" && pwd)/com.theandreyzakharov.fifine.media.sdPlugin"
source "$(dirname "$0")/../../scripts/swift.sh"
app="$bundle/helper/FIFINE Media Picker.app"
mkdir -p "$bundle/bin" "$app/Contents/MacOS"
cp "$bundle/helper/Info.plist" "$app/Contents/Info.plist"
swiftc "${swift_flags[@]}" "$bundle/helper/PickerTransfer.swift" "$bundle/helper/main.swift" \
  -o "$app/Contents/MacOS/MediaPicker"
if [[ -d "$app/Contents/MacOS/MediaPicker.dSYM" ]]; then
  symbols=$(mktemp -d "${TMPDIR:-/tmp}/fifine-MediaPicker.XXXXXX")
  mv "$app/Contents/MacOS/MediaPicker.dSYM" "$symbols/"
fi
sign_local "$app"
swiftc "${swift_flags[@]}" \
  "$bundle/native/WallPipe.swift" "$bundle/native/CanvasMedia.swift" "$bundle/native/CanvasVideo.swift" "$(dirname "$0")/../../shared/DeckRuntime.swift" "$(dirname "$0")/../../shared/KeyMotion.swift" \
   "$bundle/helper/PickerTransfer.swift" "$bundle/native/PickerJob.swift" "$bundle/native/main.swift" -o "$bundle/bin/media"
sign_local "$bundle/bin/media"
echo "Built: $bundle/bin/media"

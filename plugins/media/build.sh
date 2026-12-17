#!/usr/bin/env bash
set -euo pipefail
bundle="$(cd "$(dirname "$0")" && pwd)/com.theandreyzakharov.fifine.media.sdPlugin"
source "$(dirname "$0")/../../scripts/swift.sh"
mkdir -p "$bundle/bin"
# Remove retired output left by an older source checkout.
if [[ -L "$bundle/helper" ]]; then
  echo "Unexpected symlink: $bundle/helper" >&2
  exit 1
fi
rm -rf -- "$bundle/helper/FIFINE Media Picker.app"
swiftc "${swift_flags[@]}" \
  "$bundle/native/WallPipe.swift" "$bundle/native/CanvasMedia.swift" "$bundle/native/CanvasVideo.swift" "$(dirname "$0")/../../shared/DeckRuntime.swift" "$(dirname "$0")/../../shared/KeyMotion.swift" \
   "$bundle/native/MediaUpload.swift" "$bundle/native/main.swift" -o "$bundle/bin/media"
sign_local "$bundle/bin/media"
echo "Built: $bundle/bin/media"

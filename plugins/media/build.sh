#!/usr/bin/env bash
set -euo pipefail
bundle="$(cd "$(dirname "$0")" && pwd)/com.theandreyzakharov.fifine.media.sdPlugin"
source "$(dirname "$0")/../../scripts/swift.sh"
mkdir -p "$bundle/bin"
swiftc "${swift_flags[@]}" \
  "$bundle/native/WallPipe.swift" "$bundle/native/CanvasMedia.swift" "$bundle/native/CanvasVideo.swift" "$(dirname "$0")/../../shared/DeckRuntime.swift" "$(dirname "$0")/../../shared/KeyMotion.swift" \
   "$bundle/native/main.swift" -o "$bundle/bin/media"
sign_local "$bundle/bin/media"
echo "Built: $bundle/bin/media"

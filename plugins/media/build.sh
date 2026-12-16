#!/usr/bin/env bash
set -euo pipefail
bundle="$(cd "$(dirname "$0")" && pwd)/com.theandreyzakharov.fifine.media.sdPlugin"
mkdir -p "$bundle/bin"
swiftc -O -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$bundle/native/CanvasMedia.swift" "$bundle/native/CanvasVideo.swift" "$bundle/native/main.swift" -o "$bundle/bin/media"
echo "Built: $bundle/bin/media"

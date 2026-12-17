#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")" && pwd)"
bundle="$root/com.theandreyzakharov.fifine.rgb.sdPlugin"
mkdir -p "$bundle/bin"
swiftc -O -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$root/native/RGBHID.swift" "$root/native/RGBEffects.swift" "$bundle/native/main.swift" \
  -o "$bundle/bin/rgb"
echo "Built: $bundle/bin/rgb"

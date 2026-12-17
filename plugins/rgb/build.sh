#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")" && pwd)"
bundle="$root/com.theandreyzakharov.fifine.rgb.sdPlugin"
source "$(dirname "$0")/../../scripts/swift.sh"
mkdir -p "$bundle/bin"
swiftc "${swift_flags[@]}" \
  "$root/native/RGBHID.swift" "$root/native/RGBEffects.swift" "$(dirname "$0")/../../shared/DeckRuntime.swift" "$(dirname "$0")/../../shared/KeyMotion.swift" \
   "$bundle/native/main.swift" \
  -o "$bundle/bin/rgb"
sign_local "$bundle/bin/rgb"
echo "Built: $bundle/bin/rgb"

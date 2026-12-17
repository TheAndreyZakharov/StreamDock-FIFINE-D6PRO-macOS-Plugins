#!/usr/bin/env bash
set -euo pipefail
bundle="$(cd "$(dirname "$0")" && pwd)/com.theandreyzakharov.fifine.audio.sdPlugin"
source "$(dirname "$0")/../../scripts/swift.sh"
mkdir -p "$bundle/bin"
swiftc "${swift_flags[@]}" \
  "$(dirname "$0")/native/AudioDevices.swift" "$(dirname "$0")/../../shared/DeckRuntime.swift" "$(dirname "$0")/../../shared/KeyMotion.swift" \
   "$bundle/native/OutputGlyph.swift" "$bundle/native/main.swift" -o "$bundle/bin/audio"
sign_local "$bundle/bin/audio"
echo "Built: $bundle/bin/audio"

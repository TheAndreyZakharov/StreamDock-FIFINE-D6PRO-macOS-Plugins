#!/usr/bin/env bash
set -euo pipefail
bundle="$(cd "$(dirname "$0")" && pwd)/com.theandreyzakharov.fifine.audio.sdPlugin"
mkdir -p "$bundle/bin"
swiftc -O -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$(dirname "$0")/native/AudioDevices.swift" "$bundle/native/main.swift" -o "$bundle/bin/audio"
echo "Built: $bundle/bin/audio"

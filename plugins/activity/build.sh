#!/usr/bin/env bash
set -euo pipefail
bundle="$(cd "$(dirname "$0")" && pwd)/com.theandreyzakharov.fifine.activity.sdPlugin"
mkdir -p "$bundle/bin"
swiftc -O -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$bundle/native/ActivityRecorder.swift" "$bundle/native/main.swift" -o "$bundle/bin/activity"
echo "Built: $bundle/bin/activity"

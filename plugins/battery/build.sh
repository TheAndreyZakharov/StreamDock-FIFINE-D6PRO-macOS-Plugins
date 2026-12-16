#!/usr/bin/env bash
set -euo pipefail

plugin_dir=$(cd "$(dirname "$0")" && pwd)
bundle="$plugin_dir/com.theandreyzakharov.fifine.battery.sdPlugin"
mkdir -p "$bundle/bin"
swiftc -O -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$bundle/native/main.swift" -o "$bundle/bin/battery"
echo "Built: $bundle/bin/battery"

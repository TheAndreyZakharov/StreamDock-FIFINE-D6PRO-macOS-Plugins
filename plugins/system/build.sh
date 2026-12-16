#!/usr/bin/env bash
set -euo pipefail

plugin_dir=$(cd "$(dirname "$0")" && pwd)
bundle="$plugin_dir/com.theandreyzakharov.fifine.system.sdPlugin"
mkdir -p "$bundle/bin"
swiftc -O -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$bundle/native/Metrics.swift" "$bundle/native/main.swift" -o "$bundle/bin/system"
echo "Built: $bundle/bin/system"

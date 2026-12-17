#!/usr/bin/env bash
set -euo pipefail

plugin_dir=$(cd "$(dirname "$0")" && pwd)
bundle="$plugin_dir/com.theandreyzakharov.fifine.system.sdPlugin"
source "$(dirname "$0")/../../scripts/swift.sh"
mkdir -p "$bundle/bin"
swiftc "${swift_flags[@]}" \
  "$bundle/native/Metrics.swift" "$bundle/native/TemperatureProbe.swift" "$(dirname "$0")/../../shared/DeckRuntime.swift" "$(dirname "$0")/../../shared/KeyMotion.swift" \
   "$bundle/native/main.swift" -o "$bundle/bin/system"
sign_local "$bundle/bin/system"
echo "Built: $bundle/bin/system"

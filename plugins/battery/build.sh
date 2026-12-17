#!/usr/bin/env bash
set -euo pipefail

plugin_dir=$(cd "$(dirname "$0")" && pwd)
bundle="$plugin_dir/com.theandreyzakharov.fifine.battery.sdPlugin"
source "$(dirname "$0")/../../scripts/swift.sh"
mkdir -p "$bundle/bin"
swiftc "${swift_flags[@]}" \
  "$(dirname "$0")/../../shared/DeckRuntime.swift" "$(dirname "$0")/../../shared/KeyMotion.swift" \
   "$bundle/native/DeviceRegistry.swift" "$bundle/native/BatteryOverview.swift" "$bundle/native/main.swift" -o "$bundle/bin/battery"
sign_local "$bundle/bin/battery"
echo "Built: $bundle/bin/battery"

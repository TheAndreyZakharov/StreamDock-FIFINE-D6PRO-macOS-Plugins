#!/usr/bin/env bash
set -euo pipefail
bundle="$(cd "$(dirname "$0")" && pwd)/com.theandreyzakharov.fifine.activity.sdPlugin"
source "$(dirname "$0")/../../scripts/swift.sh"
mkdir -p "$bundle/bin"
swiftc "${swift_flags[@]}" \
  "$bundle/native/ActivityRecorder.swift" "$bundle/native/ActivityHistory.swift" "$(dirname "$0")/../../shared/DeckRuntime.swift" "$(dirname "$0")/../../shared/KeyMotion.swift" \
   "$bundle/native/main.swift" -o "$bundle/bin/activity"
sign_local "$bundle/bin/activity"
echo "Built: $bundle/bin/activity"

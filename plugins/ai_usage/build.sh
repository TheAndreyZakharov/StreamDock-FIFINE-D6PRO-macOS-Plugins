#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")" && pwd)"
bundle="$root/com.theandreyzakharov.fifine.aiusage.sdPlugin"
source "$(dirname "$0")/../../scripts/swift.sh"
mkdir -p "$bundle/bin"
swiftc "${swift_flags[@]}" \
  "$root/native/UsageModel.swift" "$root/native/CodexUsageClient.swift" \
  "$(dirname "$0")/../../shared/DeckRuntime.swift" "$(dirname "$0")/../../shared/KeyMotion.swift" \
   "$bundle/native/SemicircleLayout.swift" "$bundle/native/ResetCountdown.swift" "$bundle/native/main.swift" -o "$bundle/bin/aiusage"
sign_local "$bundle/bin/aiusage"
echo "Built: $bundle/bin/aiusage"

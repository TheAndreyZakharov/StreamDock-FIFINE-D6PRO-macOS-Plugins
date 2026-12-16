#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")" && pwd)"
bundle="$root/com.theandreyzakharov.fifine.aiusage.sdPlugin"
mkdir -p "$bundle/bin"
swiftc -O -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$root/native/UsageModel.swift" "$root/native/CodexUsageClient.swift" \
  "$bundle/native/main.swift" -o "$bundle/bin/aiusage"
echo "Built: $bundle/bin/aiusage"

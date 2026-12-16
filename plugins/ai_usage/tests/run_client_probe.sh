#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
test_dir=$(mktemp -d /tmp/fifine-ai-client.XXXXXX)
trap 'rm -rf "$test_dir"' EXIT
swiftc -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$root/plugins/ai_usage/native/UsageModel.swift" \
  "$root/plugins/ai_usage/native/CodexUsageClient.swift" \
  "$root/plugins/ai_usage/tests/client_probe.swift" -o "$test_dir/client-probe"
"$test_dir/client-probe"

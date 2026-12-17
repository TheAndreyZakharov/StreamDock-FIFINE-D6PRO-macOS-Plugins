#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
test_dir=$(mktemp -d "${TMPDIR:-/tmp}"/fifine-ai-usage.XXXXXX)
trap 'rm -rf "$test_dir"' EXIT
swiftc -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$root/plugins/ai_usage/native/UsageModel.swift" \
  "$root/plugins/ai_usage/tests/model_test.swift" -o "$test_dir/model-test"
"$test_dir/model-test"

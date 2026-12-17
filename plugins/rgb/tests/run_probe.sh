#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
test_dir=$(mktemp -d /tmp/fifine-rgb-probe.XXXXXX)
trap 'rm -rf "$test_dir"' EXIT
swiftc -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$root/plugins/rgb/native/RGBHID.swift" \
  "$root/plugins/rgb/tests/probe.swift" -o "$test_dir/probe"
"$test_dir/probe"

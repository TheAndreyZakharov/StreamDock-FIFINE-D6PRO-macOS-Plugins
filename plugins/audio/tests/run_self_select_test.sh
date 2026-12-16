#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
test_dir=$(mktemp -d /tmp/fifine-audio-self-select.XXXXXX)
trap 'rm -rf "$test_dir"' EXIT
swiftc -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$root/plugins/audio/native/AudioDevices.swift" \
  "$root/plugins/audio/tests/self_select_test.swift" -o "$test_dir/self-select"
"$test_dir/self-select"

#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
swiftc -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$root/native/RGBHID.swift" "$root/native/RGBEffects.swift" \
  "$root/tests/visual_test.swift" -o "${TMPDIR:-/tmp}/fifine-rgb-visual-test"
"${TMPDIR:-/tmp}/fifine-rgb-visual-test"

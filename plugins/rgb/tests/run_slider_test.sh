#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
root="$PWD"
build=$(mktemp -d "${TMPDIR:-/tmp}/fifine-rgb-sliders.XXXXXX")
trap 'rm -rf "$build"' EXIT
bundle=(plugins/rgb/*.sdPlugin)
swiftc -D RGB_HID_FIXTURE -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  plugins/rgb/native/{RGBHID,RGBEffects}.swift shared/{DeckRuntime,KeyMotion}.swift \
  "$bundle/native/main.swift" plugins/rgb/tests/fixture_output.swift -o "$build/rgb-fixture"
python3 -B "$root/plugins/rgb/tests/slider_protocol.py" "$build/rgb-fixture"
swiftc -parse-as-library -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  plugins/rgb/tests/slider_inspector.swift -o "$build/rgb-inspector"
"$build/rgb-inspector"

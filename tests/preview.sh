#!/usr/bin/env bash
# Compose six unconfigured, non-account LCD states from the actual host frames.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p dist
work=$(mktemp -d "$PWD/dist/preview.XXXXXX")
trap 'rm -rf "$work"' EXIT
export FIFINE_TEST_WEATHER_FRAMES="$work" FIFINE_ISOLATED_HOME="$work/home"
swiftc -parse-as-library -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" tests/webkit.swift -o "$work/webkit"
"$work/webkit"
swiftc -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" tests/motion-policy.swift -o "$work/policy"
python3 -B tests/motion.py $("$work/policy") --preview dist/KeyMotion.gif

#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd)
app="$root/FIFINE Calendar Helper.app"
mkdir -p "$app/Contents/MacOS"
cp "$root/Info.plist" "$app/Contents/Info.plist"
swiftc -O -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" "$root/main.swift" \
  -o "$app/Contents/MacOS/CalendarHelper"
codesign --force --sign - "$app"
echo "Built: $app"

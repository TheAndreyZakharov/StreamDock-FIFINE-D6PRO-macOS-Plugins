#!/usr/bin/env bash
set -euo pipefail
bundle="$(cd "$(dirname "$0")" && pwd)/com.theandreyzakharov.fifine.calendar.sdPlugin"
app="$bundle/helper/FIFINE Calendar Helper.app"
mkdir -p "$bundle/bin" "$app/Contents/MacOS"
cp "$bundle/helper/Info.plist" "$app/Contents/Info.plist"
swiftc -O -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$bundle/helper/main.swift" -o "$app/Contents/MacOS/CalendarHelper"
codesign --force --sign - "$app"
swiftc -O -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$bundle/native/main.swift" -o "$bundle/bin/calendar"
echo "Built: $bundle/bin/calendar"

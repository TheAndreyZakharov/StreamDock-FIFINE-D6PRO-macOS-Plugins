#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
bundle="$root/plugins/calendar/com.theandreyzakharov.fifine.calendar.sdPlugin"
source "$root/scripts/swift.sh"
temp=$(mktemp -d "${TMPDIR:-/tmp}/fifine-calendar-inspector.XXXXXX")
trap 'rm -rf "$temp"' EXIT
copy="$temp/$(basename "$bundle")"
mkdir -p "$copy/inspector"
cp "$bundle/manifest.json" "$copy/"
cp "$bundle"/inspector/{index.html,index.js} "$copy/inspector/"
python3 -B "$root/scripts/inspector.py" "$copy"
swiftc "${swift_flags[@]}" -parse-as-library "$root/plugins/calendar/tests/timeline_inspector.swift" -o "$temp/inspector"
"$temp/inspector" "$copy"

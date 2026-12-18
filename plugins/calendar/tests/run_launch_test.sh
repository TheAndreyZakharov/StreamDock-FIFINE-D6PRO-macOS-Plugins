#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
bundle="$root/plugins/calendar/com.theandreyzakharov.fifine.calendar.sdPlugin"
source "$root/scripts/swift.sh"
# A separate Launch Services app must be in an ordinary system temp
# location, not the full suite's TMPDIR under the user's Documents.
# The isolated Swift cache and suite environment remain unchanged.
temp=$(mktemp -d /tmp/fifine-calendar-test.XXXXXX)
trap 'rm -rf "$temp"' EXIT
app="$temp/helper/CalendarTransportFixture.app"
mkdir -p "$app/Contents/MacOS" "$temp/bin"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>CalendarFixture</string>
<key>CFBundleIdentifier</key><string>com.theandreyzakharov.fifine.calendar-transport-fixture</string>
<key>CFBundleName</key><string>Calendar Transport Fixture</string>
<key>CFBundlePackageType</key><string>APPL</string><key>LSUIElement</key><true/>
</dict></plist>
PLIST
swiftc "${swift_flags[@]}" "$bundle"/Calendar{ReplySocket,PeerIdentity}.swift "$bundle/native/CalendarHelperLaunch.swift" \
    "$root/plugins/calendar/tests/launch_driver.swift" -o "$temp/bin/calendar"
sign_local "$temp/bin/calendar"
hash=$(codesign -dv --verbose=4 "$temp/bin/calendar" 2>&1 | sed -n 's/^CDHash=//p')
[[ "$hash" =~ ^[0-9a-f]{40}$ ]]
printf 'let bundledCalendarCDHash = "%s"\n' "$hash" > "$temp/CalendarBuildPeer.swift"
swiftc "${swift_flags[@]}" "$bundle"/Calendar{ReplySocket,PeerIdentity}.swift "$bundle/helper/CalendarCaller.swift" \
    "$temp/CalendarBuildPeer.swift" "$root/plugins/calendar/tests/launch_stub.swift" -o "$app/Contents/MacOS/CalendarFixture"
sign_local "$app"
"$temp/bin/calendar" "$app" || { cat "$temp/helper/fixture-diagnostic" 2>/dev/null || true; exit 1; }

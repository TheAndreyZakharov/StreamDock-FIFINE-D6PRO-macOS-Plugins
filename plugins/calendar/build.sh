#!/usr/bin/env bash
set -euo pipefail
bundle="$(cd "$(dirname "$0")" && pwd)/com.theandreyzakharov.fifine.calendar.sdPlugin"
app="$bundle/helper/FIFINE Calendar Helper.app"
source "$(dirname "$0")/../../scripts/swift.sh"
mkdir -p "$bundle/bin" "$app/Contents/MacOS"
swiftc "${swift_flags[@]}" \
  "$(dirname "$0")/../../shared/DeckRuntime.swift" "$(dirname "$0")/../../shared/KeyMotion.swift" \
  "$bundle"/Calendar{ReplySocket,PeerIdentity}.swift "$bundle"/native/*.swift -o "$bundle/bin/calendar"
sign_local "$bundle/bin/calendar"

# The helper only sends private data to this exact signed plug-in build.
identity=$(mktemp -d "${TMPDIR:-/tmp}/fifine-calendar-signature.XXXXXX")
trap 'rm -rf "$identity"' EXIT
hash=$(codesign -dv --verbose=4 "$bundle/bin/calendar" 2>&1 | sed -n 's/^CDHash=//p')
[[ "$hash" =~ ^[0-9a-f]{40}$ ]] || { echo 'Calendar: missing native code signature' >&2; exit 1; }
printf 'let bundledCalendarCDHash = "%s"\n' "$hash" > "$identity/CalendarBuildPeer.swift"
cp "$bundle/helper/Info.plist" "$app/Contents/Info.plist"
swiftc "${swift_flags[@]}" "$identity/CalendarBuildPeer.swift" \
  "$bundle"/Calendar{ReplySocket,PeerIdentity}.swift "$bundle"/helper/*.swift -o "$app/Contents/MacOS/CalendarHelper"
# swiftc emits sidecar symbols in Debug builds; never embed those in the signed app.
if [[ -d "$app/Contents/MacOS/CalendarHelper.dSYM" ]]; then
  symbols=$(mktemp -d "${TMPDIR:-/tmp}/fifine-CalendarHelper.XXXXXX")
  mv "$app/Contents/MacOS/CalendarHelper.dSYM" "$symbols/"
fi
sign_local "$app"
echo "Built: $bundle/bin/calendar"

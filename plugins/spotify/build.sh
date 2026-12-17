#!/usr/bin/env bash
set -euo pipefail
bundle="$(cd "$(dirname "$0")" && pwd)/com.theandreyzakharov.fifine.spotify.sdPlugin"
app="$bundle/helper/FIFINE Spotify Helper.app"
source "$(dirname "$0")/../../scripts/swift.sh"
mkdir -p "$bundle/bin" "$app/Contents/MacOS"
cp "$bundle/helper/Info.plist" "$app/Contents/Info.plist"
swiftc "${swift_flags[@]}" \
  "$bundle/helper/main.swift" -o "$app/Contents/MacOS/SpotifyHelper"
# swiftc emits sidecar symbols in Debug builds; never embed those in the signed app.
if [[ -d "$app/Contents/MacOS/SpotifyHelper.dSYM" ]]; then
  symbols=$(mktemp -d "${TMPDIR:-/tmp}/fifine-SpotifyHelper.XXXXXX")
  mv "$app/Contents/MacOS/SpotifyHelper.dSYM" "$symbols/"
fi
sign_local "$app"
swiftc "${swift_flags[@]}" \
  "$(dirname "$0")/../../shared/DeckRuntime.swift" "$(dirname "$0")/../../shared/KeyMotion.swift" \
   "$bundle/native/NowPlaying.swift" "$bundle/native/main.swift" -o "$bundle/bin/spotify"
sign_local "$bundle/bin/spotify"

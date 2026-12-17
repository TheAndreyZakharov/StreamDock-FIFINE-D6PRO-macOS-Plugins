#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
plugin="$root/plugins/spotify"
bundle="$plugin/com.theandreyzakharov.fifine.spotify.sdPlugin"
test_dir=$(mktemp -d "${TMPDIR:-/tmp}/fifine-spotify-equalizer.XXXXXX")
trap 'rm -rf "$test_dir"' EXIT
mkdir -p "$test_dir/bin"
source "$root/scripts/swift.sh"
swiftc "${swift_flags[@]}" -D FIFINE_SPOTIFY_EQUALIZER_TEST \
  "$root/shared/DeckRuntime.swift" "$root/shared/KeyMotion.swift" \
  "$bundle/helper/SpotifyReply.swift" "$bundle/native/NowPlaying.swift" "$bundle/native/main.swift" \
  -o "$test_dir/bin/spotify"
sign_local "$test_dir/bin/spotify"
python3 -B "$plugin/tests/equalizer_protocol.py" "$test_dir"
python3 -B "$root/plugins/media/tests/reflow_protocol.py" --spotify-fixture "$test_dir"

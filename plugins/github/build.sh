#!/usr/bin/env bash
set -euo pipefail
bundle="$(cd "$(dirname "$0")" && pwd)/com.theandreyzakharov.fifine.github.sdPlugin"
app="$bundle/helper/FIFINE GitHub Helper.app"
source "$(dirname "$0")/../../scripts/swift.sh"
mkdir -p "$bundle/bin" "$app/Contents/MacOS"
cp "$bundle/helper/Info.plist" "$app/Contents/Info.plist"
swiftc "${swift_flags[@]}" "$bundle/Window.swift" \
  "$bundle/helper/main.swift" "$bundle/helper/GitHubClient.swift" -o "$app/Contents/MacOS/GitHubHelper"
# swiftc emits sidecar symbols in Debug builds; never embed those in the signed app.
if [[ -d "$app/Contents/MacOS/GitHubHelper.dSYM" ]]; then
  symbols=$(mktemp -d "${TMPDIR:-/tmp}/fifine-GitHubHelper.XXXXXX")
  mv "$app/Contents/MacOS/GitHubHelper.dSYM" "$symbols/"
fi
sign_local "$app"
swiftc "${swift_flags[@]}" "$bundle/Window.swift" \
  "$(dirname "$0")/../../shared/DeckRuntime.swift" "$(dirname "$0")/../../shared/KeyMotion.swift" \
   "$bundle/native/GraphBoard.swift" "$bundle/native/main.swift" -o "$bundle/bin/github"
sign_local "$bundle/bin/github"

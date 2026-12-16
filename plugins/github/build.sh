#!/usr/bin/env bash
set -euo pipefail
bundle="$(cd "$(dirname "$0")" && pwd)/com.theandreyzakharov.fifine.github.sdPlugin"
app="$bundle/helper/FIFINE GitHub Helper.app"
mkdir -p "$bundle/bin" "$app/Contents/MacOS"
cp "$bundle/helper/Info.plist" "$app/Contents/Info.plist"
swiftc -O -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$bundle/helper/main.swift" "$bundle/helper/GitHubClient.swift" -o "$app/Contents/MacOS/GitHubHelper"
codesign --force --sign - "$app"
swiftc -O -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$bundle/native/main.swift" -o "$bundle/bin/github"

#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
bundle="$root/plugins/github/com.theandreyzakharov.fifine.github.sdPlugin"
fixture=$(mktemp -d "${TMPDIR:-/tmp}/fifine-github-title.XXXXXX")
trap 'rm -rf "$fixture"' EXIT
mkdir -p "$fixture/bin" "$fixture/images"
cp "$bundle/images/mark-github-16.svg" "$fixture/images/"
source "$root/scripts/swift.sh"
swiftc "${swift_flags[@]}" -D FIFINE_GITHUB_TITLE_TEST "$bundle/Window.swift" \
  "$root/shared/DeckRuntime.swift" "$root/shared/KeyMotion.swift" \
  "$bundle"/native/*.swift -o "$fixture/bin/github"
sign_local "$fixture/bin/github"
python3 -B "$root/plugins/github/tests/native_protocol_test.py" --fixture-bundle "$fixture" "$@"

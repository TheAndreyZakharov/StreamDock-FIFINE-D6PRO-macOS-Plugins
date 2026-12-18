#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
plugin="$root/plugins/ai_usage"
bundle="$plugin/com.theandreyzakharov.fifine.aiusage.sdPlugin"
test_dir=$(mktemp -d "${TMPDIR:-/tmp}/fifine-codex-layout.XXXXXX")
trap 'rm -rf "$test_dir"' EXIT
mkdir -p "$test_dir/bin"
source "$root/scripts/swift.sh"
swiftc "${swift_flags[@]}" -D FIFINE_CODEX_LAYOUT_TEST \
    "$plugin"/native/*.swift "$bundle"/native/*.swift \
    "$root/shared/DeckRuntime.swift" "$root/shared/KeyMotion.swift" \
    -o "$test_dir/bin/aiusage"
sign_local "$test_dir/bin/aiusage"
python3 -B "$plugin/tests/layout_protocol_test.py" "$test_dir" "$@"
python3 -B "$plugin/tests/countdown_protocol_test.py" "$test_dir" "$@"

# Generate the common dependency exactly as the release build does, but
# in the isolated fixture directory without modifying the checkout.
inspector_bundle="$test_dir/$(basename "$bundle")"
mkdir -p "$inspector_bundle/inspector"
cp "$bundle/manifest.json" "$inspector_bundle/"
cp "$bundle"/inspector/{index.html,index.js} "$inspector_bundle/inspector/"
python3 -B "$root/scripts/inspector.py" "$inspector_bundle"
swiftc "${swift_flags[@]}" -parse-as-library "$plugin/tests/title_inspector.swift" -o "$test_dir/title-inspector"
"$test_dir/title-inspector" "$inspector_bundle"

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

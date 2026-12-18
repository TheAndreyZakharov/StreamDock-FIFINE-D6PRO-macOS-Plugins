#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
plugin="$root/plugins/system"
bundle="$plugin/com.theandreyzakharov.fifine.system.sdPlugin"
test_dir=$(mktemp -d "${TMPDIR:-/tmp}/fifine-system-title.XXXXXX")
trap 'rm -rf "$test_dir"' EXIT
mkdir -p "$test_dir/bin"
source "$root/scripts/swift.sh"
# The regression must never exercise the production executable with a fake metric source.
strings "$bundle/bin/system" > "$test_dir/release-strings"
if grep -Eq 'system-fixture\.json|acceptFixture' "$test_dir/release-strings"; then
  echo "System production binary contains test fixture markers" >&2
  exit 1
fi
swiftc "${swift_flags[@]}" -D FIFINE_SYSTEM_TITLE_TEST \
  "$bundle/native/Metrics.swift" "$bundle/native/TemperatureProbe.swift" \
  "$root/shared/DeckRuntime.swift" "$root/shared/KeyMotion.swift" "$bundle/native/main.swift" \
  -o "$test_dir/bin/system"
sign_local "$test_dir/bin/system"
python3 -B "$plugin/tests/title_protocol.py" "$test_dir"
python3 -B "$plugin/tests/capabilities_protocol.py" "$test_dir"

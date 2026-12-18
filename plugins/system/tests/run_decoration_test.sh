#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
plugin="$root/plugins/system"
bundle="$plugin/com.theandreyzakharov.fifine.system.sdPlugin"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/fifine-decoration.XXXXXX")
trap 'rm -rf "$scratch"' EXIT
mkdir -p "$scratch/bin"
source "$root/scripts/swift.sh"
swiftc "${swift_flags[@]}" -D FIFINE_SYSTEM_TITLE_TEST \
  "$bundle/native/Metrics.swift" "$bundle/native/TemperatureProbe.swift" \
  "$root/shared/DeckRuntime.swift" "$root/shared/KeyMotion.swift" "$bundle/native/main.swift" \
  -o "$scratch/bin/system"
sign_local "$scratch/bin/system"
python3 -B "$plugin/tests/decoration_protocol.py" "$scratch"

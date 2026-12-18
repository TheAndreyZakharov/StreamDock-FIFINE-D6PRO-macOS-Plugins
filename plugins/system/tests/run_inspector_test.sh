#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
plugin="$root/plugins/system"
bundle="$plugin/com.theandreyzakharov.fifine.system.sdPlugin"
source "$root/scripts/swift.sh"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/fifine-system-inspector.XXXXXX")
trap 'rm -rf "$scratch"' EXIT
swiftc "${swift_flags[@]}" -parse-as-library "$plugin/tests/inspector_capabilities.swift" -o "$scratch/inspector"
sign_local "$scratch/inspector"
"$scratch/inspector" "$bundle/inspector/index.html"

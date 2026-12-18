#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
plugin="$root/plugins/system"
bundle="$plugin/com.theandreyzakharov.fifine.system.sdPlugin"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/fifine-decoration-webkit.XXXXXX")
trap 'rm -rf "$scratch"' EXIT
source "$root/scripts/swift.sh"
swiftc "${swift_flags[@]}" -parse-as-library "$plugin/tests/decoration_inspector.swift" -o "$scratch/inspector"
sign_local "$scratch/inspector"
"$scratch/inspector" "$root"

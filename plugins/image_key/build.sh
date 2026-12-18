#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
bundle="$root/plugins/image_key/com.theandreyzakharov.fifine.imagekey.sdPlugin"
source "$root/scripts/swift.sh"
mkdir -p "$bundle/bin"
swiftc "${swift_flags[@]}" "$root/shared/DeckRuntime.swift" "$bundle"/native/*.swift -o "$bundle/bin/imagekey"
sign_local "$bundle/bin/imagekey"
echo "Built: $bundle/bin/imagekey"

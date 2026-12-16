#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <plugin-name>" >&2
  exit 2
fi

plugin_name=$1
repo_root=$(cd "$(dirname "$0")/.." && pwd)
plugin_dir="$repo_root/plugins/$plugin_name"
shopt -s nullglob
bundles=("$plugin_dir"/*.sdPlugin)

if [[ ${#bundles[@]} -ne 1 || ! -f "${bundles[0]}/manifest.json" ]]; then
  echo "Expected exactly one .sdPlugin bundle in $plugin_dir" >&2
  exit 1
fi

if [[ -f "$plugin_dir/build.sh" ]]; then
  bash "$plugin_dir/build.sh"
fi

mkdir -p "$repo_root/dist"
archive="$repo_root/dist/$plugin_name-macOS-arm64.zip"
ditto -c -k --sequesterRsrc --keepParent "${bundles[0]}" "$archive"
shasum -a 256 "$archive" > "$archive.sha256"
echo "Packaged: $archive"

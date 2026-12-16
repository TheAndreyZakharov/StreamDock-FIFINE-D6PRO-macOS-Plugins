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

destination="$HOME/Library/Application Support/HotSpot/StreamDock/plugins"
mkdir -p "$destination"
target="$destination/$(basename "${bundles[0]}")"
if [[ -e "$target" ]]; then
  backup="$target.backup.$(date +%Y%m%d%H%M%S)"
  cp -R "$target" "$backup"
  echo "Backup: $backup"
fi
ditto "${bundles[0]}" "$target"
echo "Installed: $target"
echo "Restart FIFINE Control Deck to load the plugin."

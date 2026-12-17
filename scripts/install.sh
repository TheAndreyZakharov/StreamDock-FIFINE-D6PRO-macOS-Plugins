#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <plugin-name|all>" >&2
  exit 2
fi

plugin_name=$1
repo_root=$(cd "$(dirname "$0")/.." && pwd)
if [[ $plugin_name == all ]]; then
  for plugin in "$repo_root"/plugins/*; do
    [[ -d $plugin ]] || continue
    shopt -s nullglob
    bundles=("$plugin"/*.sdPlugin)
    [[ ${#bundles[@]} -eq 1 ]] || continue
    bash "$0" "$(basename "$plugin")"
  done
  exit 0
fi
if [[ ! $plugin_name =~ ^[a-z][a-z0-9_]*$ ]]; then
  echo "Invalid plugin name: $plugin_name" >&2
  exit 2
fi
plugin_dir="$repo_root/plugins/$plugin_name"
shopt -s nullglob
bundles=("$plugin_dir"/*.sdPlugin)

if [[ ${#bundles[@]} -ne 1 || ! -f "${bundles[0]}/manifest.json" ]]; then
  echo "Expected exactly one .sdPlugin bundle in $plugin_dir" >&2
  exit 1
fi

bash "$repo_root/scripts/build.sh" "$plugin_name"
python3 "$repo_root/scripts/validate.py" "$plugin_name"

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

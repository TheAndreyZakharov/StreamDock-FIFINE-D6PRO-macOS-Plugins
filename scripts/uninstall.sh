#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <plugin-name>" >&2
  exit 2
fi

plugin_name=$1
if [[ ! $plugin_name =~ ^[a-z][a-z0-9_]*$ ]]; then
  echo "Invalid plugin name: $plugin_name" >&2
  exit 2
fi

repo_root=$(cd "$(dirname "$0")/.." && pwd)
plugin_dir="$repo_root/plugins/$plugin_name"
shopt -s nullglob
bundles=("$plugin_dir"/*.sdPlugin)
if [[ ${#bundles[@]} -ne 1 || ! -f ${bundles[0]}/manifest.json ]]; then
  echo "Expected exactly one .sdPlugin bundle in $plugin_dir" >&2
  exit 1
fi

target="$HOME/Library/Application Support/HotSpot/StreamDock/plugins/$(basename "${bundles[0]}")"
if [[ ! -d $target ]]; then
  echo "Plugin is not installed: $plugin_name" >&2
  exit 1
fi

trash="$HOME/.Trash"
mkdir -p "$trash"
archive="$trash/$(basename "$target").removed.$(date +%Y%m%d%H%M%S).$$"
mv "$target" "$archive"
echo "Moved to Trash: $archive"
echo "User settings and shared plugin data were preserved. Restart FIFINE Control Deck to unload the plugin."

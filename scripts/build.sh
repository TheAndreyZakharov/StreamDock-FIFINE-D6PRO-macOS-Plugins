#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <plugin-name|all>" >&2
  exit 2
fi

repo_root=$(cd "$(dirname "$0")/.." && pwd)
if [[ $1 == all ]]; then
  for plugin in "$repo_root"/plugins/*; do
    [[ -d $plugin ]] || continue
    shopt -s nullglob
    bundles=("$plugin"/*.sdPlugin)
    [[ ${#bundles[@]} -eq 1 ]] || continue
    bash "$0" "$(basename "$plugin")"
  done
  exit 0
fi

plugin_name=$1
if [[ ! $plugin_name =~ ^[a-z][a-z0-9_]*$ ]]; then
  echo "Invalid plugin name: $plugin_name" >&2
  exit 2
fi
plugin_dir="$repo_root/plugins/$plugin_name"
shopt -s nullglob
bundles=("$plugin_dir"/*.sdPlugin)
if [[ ${#bundles[@]} -ne 1 || ! -f ${bundles[0]}/manifest.json ]]; then
  echo "Expected exactly one .sdPlugin bundle in $plugin_dir" >&2
  exit 1
fi
if [[ -f $plugin_dir/build.sh ]]; then
  bash "$plugin_dir/build.sh"
else
  code_path=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("CodePath", ""))' "${bundles[0]}/manifest.json")
  if [[ -z $code_path || ! -f ${bundles[0]}/$code_path ]]; then
    echo "Missing build.sh or valid CodePath for $plugin_name" >&2
    exit 1
  fi
  echo "Validated static plugin: $plugin_name"
fi

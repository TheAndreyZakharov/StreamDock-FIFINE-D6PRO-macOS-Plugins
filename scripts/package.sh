#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <plugin-name|all>" >&2
  exit 2
fi
bash "$here/build.sh" "$1"
if [[ $1 != all ]]; then python3 "$here/validate.py" "$1"; fi
python3 -B "$here/distribute.py" package "$1"

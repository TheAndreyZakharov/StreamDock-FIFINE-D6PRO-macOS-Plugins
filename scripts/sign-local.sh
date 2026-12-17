#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
if [[ $# != 1 ]]; then
  echo "Usage: $0 <plugin-name|all>" >&2
  exit 2
fi
# Builds use the common sign_local function; verified ad-hoc signatures are retained.
bash "$here/build.sh" "$1"
python3 "$here/validate.py" "$1"

#!/usr/bin/env bash
# Run the public entrypoints against a disposable HOME, not the live Control Deck installation.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p dist
temporary=$(mktemp -d "$PWD/dist/install-test.XXXXXX")
trap 'rm -rf "$temporary"' EXIT
export HOME="$temporary/home"
mkdir -p "$HOME"
target="$HOME/Library/Application Support/HotSpot/StreamDock/plugins"
./scripts/install.sh all
python3 - "$target" <<'PY'
import sys
from pathlib import Path
root = Path(sys.argv[1])
assert len(list(root.glob('*.sdPlugin'))) == 11
assert not list(root.rglob('*.swift'))
assert not list(root.rglob('*.dSYM'))
PY
weather="$target/com.theandreyzakharov.fifine.weather.sdPlugin"
touch "$weather/obsolete"
./scripts/install.sh weather
[[ ! -e $weather/obsolete ]]
backups=("$weather".backup.*/obsolete)
[[ ${#backups[@]} == 1 && -e ${backups[0]} ]]
./scripts/uninstall.sh weather
[[ ! -e $weather && -d "$target/com.theandreyzakharov.fifine.audio.sdPlugin" ]]
restorable=("$HOME/.Trash/com.theandreyzakharov.fifine.weather.sdPlugin".removed.*/manifest.json)
[[ ${#restorable[@]} == 1 && -e ${restorable[0]} ]]
echo "Temporary HOME: full install, stale-file-free update, backup and recoverable single uninstall OK"

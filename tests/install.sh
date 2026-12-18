#!/usr/bin/env bash
# Run the public entrypoints against a disposable HOME, not the live Control Deck installation.
set -euo pipefail
if [[ $# -gt 1 || (${1:-} != '' && ${1:-} != --built) ]]; then
  echo "Usage: $0 [--built]" >&2
  exit 2
fi
reuse=${1:-}
install_plugin() {
  if [[ $reuse == --built ]]; then
    python3 -B scripts/distribute.py install "$1"
  else
    ./scripts/install.sh "$1"
  fi
}
cd "$(dirname "$0")/.."
mkdir -p dist
temporary=$(mktemp -d "$PWD/dist/install-test.XXXXXX")
trap 'rm -rf "$temporary"' EXIT
# Pillow can be installed in the regular user's site-packages. Preserve only
# the dependency search path, not the actual home used by the installed app.
pillow_site=$(python3 -B -c 'from pathlib import Path; import PIL; print(Path(PIL.__file__).resolve().parent.parent)')
export HOME="$temporary/home"
mkdir -p "$HOME"
target="$HOME/Library/Application Support/HotSpot/StreamDock/plugins"
install_plugin all
python3 - "$target" <<'PY'
import sys
from pathlib import Path
root = Path(sys.argv[1])
assert len(list(root.glob('*.sdPlugin'))) == 12
image_key = root/'com.theandreyzakharov.fifine.imagekey.sdPlugin'
assert (image_key/'bin/imagekey').is_file()
assert (image_key/'inspector/index.html').is_file()
assert (image_key/'ru.json').is_file()
assert not (image_key/'helper').exists()
assert not list(root.rglob('*.swift'))
assert not list(root.rglob('*.dSYM'))
PY
weather="$target/com.theandreyzakharov.fifine.weather.sdPlugin"
touch "$weather/obsolete"
install_plugin weather
[[ ! -e $weather/obsolete ]]
backups=("$weather".backup.*/obsolete)
[[ ${#backups[@]} == 1 && -e ${backups[0]} ]]
./scripts/uninstall.sh weather
[[ ! -e $weather && -d "$target/com.theandreyzakharov.fifine.audio.sdPlugin" ]]
restorable=("$HOME/.Trash/com.theandreyzakharov.fifine.weather.sdPlugin".removed.*/manifest.json)
[[ ${#restorable[@]} == 1 && -e ${restorable[0]} ]]
image_key="$target/com.theandreyzakharov.fifine.imagekey.sdPlugin"
PYTHONPATH="$pillow_site${PYTHONPATH:+:$PYTHONPATH}" python3 -B plugins/image_key/tests/native_protocol_test.py --bundle "$image_key"
# Installing/uninstalling the bundle must not touch the local picture library.
assets="$HOME/Library/Application Support/FIFINEPluginSuite/image-key"
mkdir -p "$assets"
printf 'disposable local library canary\n' >"$assets/retained.lcd"
install_plugin image_key
grep -Fxq 'disposable local library canary' "$assets/retained.lcd"
./scripts/uninstall.sh image_key
grep -Fxq 'disposable local library canary' "$assets/retained.lcd"
[[ ! -e $image_key && -d "$target/com.theandreyzakharov.fifine.media.sdPlugin" ]]
restorable=("$HOME/.Trash/com.theandreyzakharov.fifine.imagekey.sdPlugin".removed.*/manifest.json)
[[ ${#restorable[@]} == 1 && -e ${restorable[0]} ]]
echo "Temporary HOME: 12 packages, stale-file-free update, backup and recoverable uninstall of Weather/Image Key OK"

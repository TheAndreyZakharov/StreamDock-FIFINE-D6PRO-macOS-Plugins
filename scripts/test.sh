#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for tool in python3 swiftc node codesign; do
  command -v "$tool" >/dev/null || { echo "Missing test dependency: $tool" >&2; exit 1; }
done
python3 -c 'import PIL'
mkdir -p dist
export TMPDIR="$(mktemp -d "$PWD/dist/tests.XXXXXX")/"
trap 'rm -rf "$TMPDIR"' EXIT
export FIFINE_ISOLATED_HOME="$TMPDIR/home"
if [[ ${1:-} != --built ]]; then ./scripts/build.sh all; fi
python3 scripts/validate.py all
# Synthetic title-test data must not be available in the release executables.
github_binary=(plugins/github/*.sdPlugin/bin/github)
if LC_ALL=C grep -aFq 'github-fixture.json' "${github_binary[0]}"; then
  echo "GitHub production binary contains a test fixture reader" >&2
  exit 1
fi
python3 scripts/generate-icons.py --check
python3 -B tests/inspector_locale.py
for js in plugins/*/*.sdPlugin/inspector/*.js plugins/weather/*.sdPlugin/plugin/*.js; do node --check "$js"; done
node plugins/weather/tests/model.test.js
node plugins/weather/tests/runtime.test.js
for test in activity/tests/run_recorder_period_test.sh ai_usage/tests/run_model_test.sh \
  ai_usage/tests/run_layout_test.sh \
  github/tests/run_graphql_client_test.sh github/tests/run_title_test.sh \
  rgb/tests/run_packet_test.sh rgb/tests/run_slider_test.sh media/tests/run_render_test.sh; do
  bash "plugins/$test"
done
python3 -B plugins/activity/tests/native_protocol_test.py
python3 -B plugins/rgb/tests/decoration_protocol.py
swiftc -module-cache-path "$TMPDIR/fifine-swift-modules" plugins/system/*.sdPlugin/native/Metrics.swift \
  plugins/system/tests/metrics_test.swift -o "$TMPDIR/metrics"
"$TMPDIR/metrics"
bash plugins/system/tests/run_title_test.sh
bash plugins/system/tests/run_inspector_test.sh
bash plugins/system/tests/run_decoration_test.sh
bash plugins/system/tests/run_decoration_inspector_test.sh
swiftc -module-cache-path "$TMPDIR/fifine-swift-modules" plugins/battery/*.sdPlugin/native/DeviceRegistry.swift \
  plugins/battery/tests/registry.swift -o "$TMPDIR/registry"
"$TMPDIR/registry"
python3 -B plugins/battery/tests/native_protocol_test.py
swiftc -module-cache-path "$TMPDIR/fifine-swift-modules" shared/{DeckRuntime,KeyMotion}.swift \
  plugins/audio/native/AudioDevices.swift plugins/audio/*.sdPlugin/native/OutputGlyph.swift \
  plugins/audio/tests/glyph_test.swift -o "$TMPDIR/glyphs"
"$TMPDIR/glyphs"
python3 -B plugins/audio/tests/toggle_protocol.py
python3 -B plugins/audio/tests/title_protocol.py
swiftc -module-cache-path "$TMPDIR/fifine-swift-modules" shared/{DeckRuntime,KeyMotion}.swift \
  plugins/spotify/*.sdPlugin/helper/SpotifyReply.swift plugins/spotify/*.sdPlugin/native/NowPlaying.swift plugins/spotify/tests/model.swift -o "$TMPDIR/spotify-test"
"$TMPDIR/spotify-test"
bash plugins/spotify/tests/run_equalizer_test.sh
bash plugins/calendar/tests/run_stats.sh
python3 -B plugins/calendar/tests/snapshot_protocol.py
bash plugins/calendar/tests/run_launch_test.sh
python3 -B plugins/calendar/tests/timeline_protocol.py
bash plugins/calendar/tests/run_inspector_test.sh
python3 tests/protocol.py
python3 -B tests/media_wall.py
python3 -B plugins/media/tests/upload_protocol.py
python3 -B plugins/media/tests/reflow_protocol.py
python3 -B plugins/image_key/tests/native_protocol_test.py
swiftc -module-cache-path "$TMPDIR/fifine-swift-modules" shared/{DeckRuntime,KeyMotion}.swift \
  tests/decoration.swift -o "$TMPDIR/decoration"
"$TMPDIR/decoration"
swiftc -module-cache-path "$TMPDIR/fifine-swift-modules" tests/motion-policy.swift -o "$TMPDIR/motion-policy"
python3 -B tests/motion.py $("$TMPDIR/motion-policy")
python3 -B tests/animated_wall.py $("$TMPDIR/motion-policy")
swiftc -parse-as-library -module-cache-path "$TMPDIR/fifine-swift-modules" tests/webkit.swift -o "$TMPDIR/webkit"
"$TMPDIR/webkit"
swiftc -parse-as-library -module-cache-path "$TMPDIR/fifine-swift-modules" \
  plugins/weather/tests/title_layout.swift -o "$TMPDIR/weather-title-layout"
"$TMPDIR/weather-title-layout"
echo "Offline suite passed."

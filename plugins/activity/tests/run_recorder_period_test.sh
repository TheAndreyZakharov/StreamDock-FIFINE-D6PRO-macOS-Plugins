#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
swiftc -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" \
  "$root/com.theandreyzakharov.fifine.activity.sdPlugin/native/ActivityRecorder.swift" \
  "$root/com.theandreyzakharov.fifine.activity.sdPlugin/native/ActivityHistory.swift" \
  "$root/tests/recorder_period_test.swift" -o "${TMPDIR:-/tmp}/fifine-activity-period-test"
"${TMPDIR:-/tmp}/fifine-activity-period-test"

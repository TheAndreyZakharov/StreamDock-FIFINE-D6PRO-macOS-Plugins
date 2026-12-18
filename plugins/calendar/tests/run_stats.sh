#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
mkdir -p dist
scratch=$(mktemp -d "$PWD/dist/calendar-stats.XXXXXX")
trap 'rm -rf "$scratch"' EXIT
swiftc -parse-as-library -module-cache-path "$scratch/cache" plugins/calendar/*.sdPlugin/native/{CalendarStats,CalendarTimeline,CalendarSnapshotCache}.swift \
  plugins/calendar/tests/stats.swift -o "$scratch/stats"
"$scratch/stats"

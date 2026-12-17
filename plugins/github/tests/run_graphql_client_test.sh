#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
source="$root/plugins/github/com.theandreyzakharov.fifine.github.sdPlugin/helper/GitHubClient.swift"
test_file="$root/plugins/github/tests/graphql_client_test.swift"
output="${TMPDIR:-/tmp}/fifine-github-graphql-test"
swiftc -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" "$source" "$root"/plugins/github/*.sdPlugin/Window.swift "$test_file" -o "$output"
"$output"
swiftc -module-cache-path "$TMPDIR/fifine-swift-modules" "$root"/shared/{DeckRuntime,KeyMotion}.swift \
  "$root"/plugins/github/*.sdPlugin/{Window.swift,native/GraphBoard.swift} \
  "$root/plugins/github/tests/graph_test.swift" -o "$output-board"
"$output-board" "$root"/plugins/github/*.sdPlugin/images/mark-github-16.svg

#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
source="$root/plugins/github/com.theandreyzakharov.fifine.github.sdPlugin/helper/GitHubClient.swift"
test_file="$root/plugins/github/tests/graphql_client_test.swift"
output="${TMPDIR:-/tmp}/fifine-github-graphql-test"
swiftc -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules" "$source" "$test_file" -o "$output"
"$output"

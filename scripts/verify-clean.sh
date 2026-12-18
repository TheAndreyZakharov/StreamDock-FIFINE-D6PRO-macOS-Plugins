#!/usr/bin/env bash
# Build/test exactly the tracked commit. Never package working-tree edits or
# install into the live Control Deck directory. Keep reports and ZIPs in dist.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
commit=$(git rev-parse --verify HEAD)
mkdir -p "$root/dist"
out=$(mktemp -d "$root/dist/verified-${commit:0:8}.XXXXXX")
src="$out/source"
mkdir -p "$src" "$out/tmp"
git archive --format=tar "$commit" | tar -x -C "$src"
printf '%s\n' "$commit" > "$out/COMMIT"
printf 'Commit: %s\nEvidence: %s\n' "$commit" "$out"
cd "$src"
export TMPDIR="$out/tmp/" PYTHONDONTWRITEBYTECODE=1
# The suite sets FIFINE_ISOLATED_HOME. The install smoke test sets its own
# disposable HOME. Packaging verifies extracted files, not the source tree.
./scripts/test.sh > "$out/suite.log" 2>&1 || { tail -28 "$out/suite.log"; exit 1; }
./tests/install.sh > "$out/install.log" 2>&1 || { tail -28 "$out/install.log"; exit 1; }
./scripts/package.sh all > "$out/package.log" 2>&1 || { tail -28 "$out/package.log"; exit 1; }
(cd dist && shasum -a 256 -c SHA256SUMS.txt) > "$out/checksums.log"
test "$(wc -l < "$out/checksums.log" | tr -d ' ')" = 13
printf 'Verified 12 individual packages and 1 development collection: %s/dist\n' "$src"

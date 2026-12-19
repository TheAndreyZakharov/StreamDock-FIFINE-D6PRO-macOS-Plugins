#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd)
dist="$repo_root/dist"
output="$dist/release-ready"

mkdir -p "$dist"
if [[ -L $output ]]; then
  echo "Refusing symlink output: $output" >&2
  exit 1
fi

# Rebuilds, validates, packages and verifies every extracted ZIP.
bash "$repo_root/scripts/package.sh" all

plugins=$(python3 -B "$repo_root/scripts/validate.py" --names)
stage=$(mktemp -d "$dist/.release-ready.XXXXXX")
cleanup() { [[ -z ${stage:-} || ! -d $stage ]] || rm -rf "$stage"; }
trap cleanup EXIT

archives=(AllPlugins-Development-macOS-arm64.zip)
for plugin in $plugins; do
  archives+=("$plugin-macOS-arm64.zip")
done

for archive in "${archives[@]}"; do
  for file in "$archive" "$archive.sha256"; do
    source="$dist/$file"
    [[ -f $source && ! -L $source ]] || { echo "Missing release file: $source" >&2; exit 1; }
    cp "$source" "$stage/$file"
  done
done

(
  cd "$stage"
  shasum -a 256 "${archives[@]}" > SHA256SUMS.txt
  shasum -a 256 -c SHA256SUMS.txt
  for archive in "${archives[@]}"; do
    shasum -a 256 -c "$archive.sha256"
  done
)

file_count=$(find "$stage" -maxdepth 1 -type f | wc -l | tr -d ' ')
expected_count=$(( ${#archives[@]} * 2 + 1 ))
[[ $file_count -eq $expected_count ]] || {
  echo "Expected $expected_count release files, found $file_count" >&2
  exit 1
}

rm -rf "$output"
mv "$stage" "$output"
stage=
printf 'Release bundle ready: %s\n' "$output"
printf 'Archives: %s (12 individual plugins + complete development suite)\n' "${#archives[@]}"
printf 'Files: %s (ZIPs, per-archive SHA-256 files, and SHA256SUMS.txt)\n' "$expected_count"

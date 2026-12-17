# Sourced by every native plugin build. The deployment target must match its manifest.
case "${CONFIGURATION:-Release}" in
  Debug)   swift_flags=(-Onone -g) ;;
  Release) swift_flags=(-O) ;;
  *) echo "CONFIGURATION must be Debug or Release" >&2; exit 2 ;;
esac
minimum=$(python3 -c 'import json,sys; print(next(o["MinimumVersion"] for o in json.load(open(sys.argv[1]))["OS"] if o["Platform"] == "mac"))' "$bundle/manifest.json")
swift_flags+=(-target "arm64-apple-macosx$minimum" -module-cache-path "${TMPDIR:-/tmp}/fifine-swift-modules")

sign_local() {
  if ! codesign --verify --strict "$1" 2>/dev/null; then
    codesign --force --sign - "$1"
  fi
  codesign --verify --strict "$1"
}

# Spotify Now Playing

Build `./scripts/build.sh spotify` and install the standalone bundle via `./scripts/install.sh spotify` when ready. Restart Control Deck and add **Now Playing**. Open Spotify for Mac, then choose **Connect Spotify** on that key. Approve the macOS Automation request only if you want to share the current playback details. After a denial, check System Settings → Privacy & Security → Automation, then choose **Retry access**. The responsible process can depend on the host and local signing.

- **Cover, track and artist** keeps the artwork intact above two white text lines. Long titles use an ellipsis rather than microscopic type.
- **Cover only** displays the larger artwork. **Track and artist only** makes no cover requests for that key. A missing or rejected image falls back to text.
- Press the key to cycle the layouts. Playback never changes. **Hide track while paused** replaces identifying details with a paused state. **Disconnect** disables that key; it does not change macOS permissions.

The separate ad-hoc signed helper uses [NSAppleScript](https://developer.apple.com/documentation/foundation/nsapplescript) with an [Automation purpose string](https://developer.apple.com/documentation/bundleresources/information-property-list/nsappleeventsusagedescription). It checks for a running `com.spotify.client` before reading it, does not launch a closed app or use a web account, and cannot read a browser-only player. No tokens or microphone access. A shared check runs every four seconds while enabled keys are visible. Album images are downloaded with an ephemeral HTTPS session from the allowlisted Spotify CDN hosts, without redirects or cookies. Images over 3 MB or 4096 pixels per side are rejected. Track metadata and artwork are held in memory, not written to settings, logs or disk. The host receives rendered PNGs, including previews.

Offline tests exercise metadata, rejected URLs, cancellation, pause privacy, the real artwork renderer, the native host protocol and the inspector. They never ask Spotify or macOS for access. Live Spotify scripting, real CDN responses and physical LCD output still need confirmation.

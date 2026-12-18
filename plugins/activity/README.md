# Activity Tracker for FIFINE Control Deck

Activity Tracker records time spent actively using this Mac. It reads time since the last keyboard, mouse, or tablet input through Core Graphics and the foreground application's bundle ID through `NSWorkspace`. It never records key contents, window titles, documents, or screen content. Its data stays in `~/Library/Application Support/FIFINEPluginSuite/activity.sqlite3`.

## Install

Run `./scripts/install.sh activity` from the repository root and restart FIFINE Control Deck. The script builds the native Swift plugin and backs up any existing installation. `./scripts/package.sh activity` creates an arm64 ZIP and SHA-256 checksum in `dist/`.

## Actions

Under **Appearance**, turn off **Show decoration** to enlarge the readout without the animated icon. Goals, graphs, and tracking status stay visible. **Show title** remains a separate per-key setting.

- **Activity Time** shows active hours and minutes for today, yesterday, this or last week, this or last month, this year, the last 7/30 days, the current uninterrupted session or lifetime. It can cycle Today / Week / Month on press.
- **Application Time** shows the same selected period for one application. The inspector lists recently recorded application bundle IDs. Select an app after it has accumulated activity.
- **Activity Goal** shows progress toward an optional daily or weekly target chosen in the inspector.
- **Activity Graph** shows active time over the last seven days.
- **Activity Control** pauses or resumes recording on a key press. Its inspector sets a global 1–60 minute AFK timeout; the default is five minutes. The most recently loaded Activity Control setting applies if several control keys specify different values.

Tracking runs only while Control Deck and the plugin are running. It does not count samples while the macOS user session is locked or switched out, or until a full sample has passed after unlock. The LCD shows `SESSION LOCKED` for an inactive session. An interval over five seconds between samples is discarded, so sleep or process suspension is not counted. A sample crossing midnight is split between both calendar days. Time past the AFK timeout is excluded; the grace period up to the timeout is included. The current session resets on pause, lock, AFK, suspension or restart. The seven-day graph now totals all displayed days. A missing input reading or foreground app is not recorded. Paused state resets when the plugin restarts. Categories are not implemented. No login item is installed.

**Activity Control → Local activity history:** choose a local CSV or versioned JSON backup via the macOS save panel. JSON import adds only missing `(day, application bundle ID)` pairs and never overwrites or double-counts a locally recorded day. Backups may identify the apps you use; share them only deliberately. The default is to keep all days. Keeping 7, 30, 90 or 365 days includes today. Shortening retention, removing one app/day, clearing one app, or clearing the whole history requires a separate native confirmation. A short key press only pauses or resumes. **Start new session** resets the session total without deleting saved days.

Turn off **Appearance → Show title** on any action to give its readings, graph or controls more room. Each key remembers its own setting, and app, period and tracking context stays visible.

## Verification

`bash plugins/activity/tests/run_recorder_period_test.sh` checks SQLite period totals, seven-day history, midnight accounting, and session-state gating. `python3 plugins/activity/tests/native_protocol_test.py` checks native registration, PNG output for all five actions, and settings against a local WebSocket host. The installed 0.2.2 process was observed recording active time in the user's SQLite database. The package checksum passed. The plugin still needs a live Control Deck key and physical LCD check; the database observation does not prove the key display is correct.

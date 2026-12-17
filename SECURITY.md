# Security and privacy

Only install bundles from a source you trust. Local ad-hoc signing lets macOS verify integrity; it is not developer authentication or notarization. Never turn off Gatekeeper or SIP. Builds and installs need no root privileges.

Native plugins use a loopback StreamDock WebSocket. Key settings are not secret storage. Calendar data stays inside the helper and renderer, except for the labels rendered on your keys or preview. Use Hide event titles when sharing a screen. The user grants Calendar and Reminders independently. A GitHub token belongs only in the secure native dialog and Keychain, not a plugin setting or log. Disconnect removes the local Keychain item; revoke it separately on GitHub. Select only a trusted Codex CLI executable. The AI plugin does not need your password or browser session.

The suite stores device bindings, selected media copies, activity totals and contribution counts under `~/Library/Application Support/FIFINEPluginSuite/`. Weather uses web-view storage for coordinates and weather cache; selecting a city sends that query and coordinates to Open-Meteo. Removing a plugin preserves local data. Activity uses foreground bundle IDs and time since input, not the contents of keystrokes. Audio can change system defaults only in response to a requested switch or an explicitly enabled lock. RGB sends reports only after a key press.

Portable action profiles export only documented presentation settings; they intentionally exclude credentials, device/app bindings, grants and private titles. In contrast, an explicit Activity JSON/CSV backup contains app identifiers and daily totals. Treat it as personal data. Restores insert only missing day/application pairs. No login item is installed as part of packaging or these tests.

When reporting a problem, include plugin version, macOS version, Control Deck build, reproduction steps and redacted errors. Do not attach Keychain contents, account responses, private calendar data, serials, full activity databases or private media.

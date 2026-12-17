# FIFINE D6 Pro macOS Plugins

Independent plugins for FIFINE Control Deck on macOS. Each plugin is packaged as its own `.sdPlugin` bundle and can be installed separately. The [development plan](docs/DEVELOPMENT_PLAN.md) is the source of requirements and tracks work that remains.

| Plugin | Folder | Current scope |
| --- | --- | --- |
| Weather | [`plugins/weather`](plugins/weather/README.md) | Current conditions, forecasts, metrics, overview, carousel |
| Battery Monitor | [`plugins/battery`](plugins/battery/README.md) | Mac and detected device batteries, overview, carousel |
| System Monitor | [`plugins/system`](plugins/system/README.md) | CPU, memory, storage, network, graphs |
| Activity Tracker | [`plugins/activity`](plugins/activity/README.md) | Active time, app time, periods, goals, seven-day graph |
| Calendar | [`plugins/calendar`](plugins/calendar/README.md) | Events and reminders through EventKit |
| GitHub Contributions | [`plugins/github`](plugins/github/README.md) | Counts, graph, and streaks through GitHub GraphQL |
| Media Canvas | [`plugins/media`](plugins/media/README.md) | One image, GIF, or video across 15 keys |
| Audio Switcher | [`plugins/audio`](plugins/audio/README.md) | Device selection, cycle, profiles, optional microphone lock |
| AI Usage Monitor | [`plugins/ai_usage`](plugins/ai_usage/README.md) | Real Codex limit windows through the local App Server |
| RGB Controller | [`plugins/rgb`](plugins/rgb/README.md) | HID color, effects, brightness; physical color command confirmed |

## Install

Build and install one plugin, for example:

```sh
./scripts/install.sh weather
```

Replace `weather` with a folder name from the table. Restart FIFINE Control Deck to load an installed or updated bundle. The installer backs up an existing bundle in the same plugin directory before copying the update. No `sudo` is required. Each plugin's README describes its setup and permissions.

Use `./scripts/build.sh all` to build all ten plugins, `./scripts/package.sh all` to create ten separate archives, or `./scripts/install.sh all` to install the full set. RGB Controller is experimental: one color command was visually confirmed on the attached D6 Pro, while its Control Deck key actions and animations still need physical checks.

`python3 scripts/validate.py all` checks all ten manifests, 41 unique action IDs, 126 × 126 icons, inspector files, and arm64 native entrypoints. Packaging and installation run the same validation for each selected plugin.

To remove one plugin, run `./scripts/uninstall.sh <plugin-name>`. It moves only that installed bundle to the user's Trash so it can be restored; saved settings, SQLite data, and Keychain items are retained. Restart FIFINE Control Deck to unload the plugin.

To create an independent ZIP archive and SHA-256 file:

```sh
./scripts/package.sh weather
```

The archives are written to `dist/`. This source tree and its generated archives are still under development. Several actions have passed local protocol tests, while full verification on the connected physical D6 Pro and prolonged use remain open in the plan. Calendar needs the user's macOS data-access permission; GitHub needs a valid user-provided token in Keychain.

## Commit rules

All commits must list `TheAndreyZakharov <andrey.connections@gmail.com>` as both author and committer. Do not add co-authors, `Co-authored-by` trailers, AI attribution, or other contributor credit. Sign every commit with the owner's signing key and verify the signature before pushing.

Commit every completed change, including fixes, features, documentation, configuration, and refactoring. Use a clear, specific message. Push every completed commit to the tracked remote branch and verify the push. See the [full rules at the beginning of the plan](docs/DEVELOPMENT_PLAN.md).

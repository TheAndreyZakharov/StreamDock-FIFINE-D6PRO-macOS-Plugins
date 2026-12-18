# System Monitor for FIFINE Control Deck

System Monitor renders live macOS metrics on black LCD key images. It has four actions: **System Metric**, **System Overview**, **Metric Graph**, and **Metric Carousel**. An accent animates around the number; the graph keeps up to 60 samples in memory. All keys share one native Swift collector.

## Install

Run `./scripts/install.sh system` from the repository root, then restart FIFINE Control Deck. The installer builds the native executable and backs up any previous plugin installation. `./scripts/package.sh system` creates an arm64 ZIP and SHA-256 checksum in `dist/`.

## Actions and settings

- **System Metric:** choose CPU user/kernel/idle, active core count, GPU load, system thermal state, Low Power Mode, free/used/total/wired/compressed memory, swap, root volume capacity, network throughput, load averages, uptime or battery telemetry.
- **System Overview:** show up to four live readings in selection order, with no placeholders for missing readings.
- **Metric Graph:** choose a metric and view 5–60 recent samples with its current value.
- **Metric Carousel:** choose several metrics and step through currently readable pages with the key. Optional automatic rotation takes 3–60 seconds per page.

For network values, select an `en*` interface in the inspector. Automatic selection uses `en0` if present, otherwise the first `en*` interface. The speed is the change in that interface's byte counters between collections, not an Internet speed test. Binary units are GiB and KiB/s or MiB/s. If the selected interface goes away, no other interface is silently substituted. An interface whose counters do not change reports zero. Missing interfaces, counter resets and the first sample do not produce artificial zeroes.

CPU comes from Mach host CPU ticks. RAM comes from Mach VM page counts and is an **approximation** based on free and inactive pages (speculative pages already count as free); it will not exactly match Activity Monitor's memory pressure. Root volume capacity comes from Foundation, load average from `getloadavg`, uptime from `ProcessInfo`, and network counters from `getifaddrs`. Collection runs every two seconds without privileged helpers, root access or network calls. Standard metrics use public APIs.

The read-only [IOKit registry API](https://developer.apple.com/documentation/iokit/1514293-ioregistryentrycreatecfproperty/) is queried at six-second intervals while active. Optional properties include IOAccelerator utilization and AppleSmartBattery temperature, charge, cycle count, estimated health (raw/design capacity), voltage, current and signed battery watts (V × A). These vendor keys vary across hardware and OS releases. Missing values are never substituted with a different metric. System thermal state is not a Celsius reading; battery power is not SoC power. Fan RPM, process metrics and extra volumes remain open.

**CPU/GPU temperatures** are a separate, optional capability, not a conversion of thermal pressure or a renamed battery reading. Opening the inspector or showing a key with a saved CPU/GPU temperature selects a short-lived, read-only sensor probe. It runs at most once per six seconds, with a one-minute retry interval after an empty result. It dynamically resolves undocumented IOKit HID temperature events (Apple vendor page 0xff00, usage 5; [reference declarations](https://github.com/exelban/stats/blob/master/Modules/Sensors/bridge.h) and [sensor naming](https://github.com/exelban/stats/blob/master/Modules/Sensors/readers.swift)). No keyboard/mouse events, accessory commands, fan controls, persistent daemons or elevated privileges. It uses only named pACC/eACC and GPU MTR thermometers. Average and hottest refer to the *current valid sensors*, not a historical peak. Sensor names and private APIs vary or disappear, especially on newer silicon. A timeout or empty result does not invent a Celsius reading. On hosts that never report those readings, the inspector doesn't offer them when making a new selection. On the tested Mac, GPU utilization and macOS thermal state are available, but CPU/GPU Celsius, battery temperature and numerical battery health were not exposed.

The memory selector also exposes active, inactive and purgeable VM pages, estimated available RAM (free + inactive), swap free/total and disk used in GiB. Categories such as purgeable and active may overlap; do not add them together. Battery charging is taken from the explicit charging flag.

The metric selector lists data the current Mac has reported, and marks previously exposed readings that are temporarily missing with a dash. Saved choices are left intact. In Overview and Carousel, unavailable saved choices appear in a separate inspector list where you can remove them explicitly. On the key, a returning reading rejoins the saved order; a carousel that's already showing another reading waits for its next step. A key bound to one metric (including Graph) keeps that metric and distinguishes sampling, a lost interface, a never-exposed reading, and a previously exposed reading with no current data. It clears the graph while the reading is missing so it doesn't show stale data.

## Verification

`python3 plugins/system/tests/native_protocol_test.py` starts a local StreamDock-compatible WebSocket host and checks native registration, image output, all four actions, and settings. The collector was exercised on the local Apple Silicon Mac. `bash plugins/system/tests/run_title_test.sh` verifies the four key types, including transitions from missing to available and back, graph reset, valid zero/false values, and retained selections using a fixture-only native build. `bash plugins/system/tests/run_inspector_test.sh` verifies the shipped inspector with a simulated SDK in WebKit. The app must be restarted after installation for the new plugin to load; a physical key and LCD check is still pending.

On any key, turn off **Appearance → Show title** to give the icon and reading more room. The setting applies only to that key and is on by default.

Under **Appearance**, **Show decoration** controls the optional illustration and its animation for that key. Hide the animated illustration independently of the title. Live percentages keep a static bar, history plots get more room, and overview readings are larger. **Show title** is a separate setting. Both are on by default.

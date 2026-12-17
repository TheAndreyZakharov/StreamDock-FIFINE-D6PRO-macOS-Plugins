# System Monitor for FIFINE Control Deck

System Monitor renders live macOS metrics on black LCD key images. It has four actions: **System Metric**, **System Overview**, **Metric Graph**, and **Metric Carousel**. An accent animates around the number; the graph keeps up to 60 samples in memory. All keys share one native Swift collector.

## Install

Run `./scripts/install.sh system` from the repository root, then restart FIFINE Control Deck. The installer builds the native executable and backs up any previous plugin installation. `./scripts/package.sh system` creates an arm64 ZIP and SHA-256 checksum in `dist/`.

## Actions and settings

- **System Metric:** choose CPU user/kernel/idle, active core count, GPU load, system thermal state, Low Power Mode, free/used/total/wired/compressed memory, swap, root volume capacity, network throughput, load averages, uptime or battery telemetry.
- **System Overview:** choose up to four metrics, in selection order.
- **Metric Graph:** choose a metric and view 5–60 recent samples with its current value.
- **Metric Carousel:** choose several metrics and step through them with the key. Optional automatic rotation takes 3–60 seconds per page.

For network values, select an `en*` interface in the inspector. Automatic selection uses `en0` if present, otherwise the first `en*` interface. The speed is the change in that interface's byte counters between collections, not an Internet speed test. Binary units are GiB and KiB/s or MiB/s. If the selected interface goes away, no other interface is silently substituted. It can be zero on a disconnected interface. Counters are checked for resets, and temporarily unavailable readings show `N/A`.

CPU comes from Mach host CPU ticks. RAM comes from Mach VM page counts and is an **approximation** based on free and inactive pages (speculative pages already count as free); it will not exactly match Activity Monitor's memory pressure. Root volume capacity comes from Foundation, load average from `getloadavg`, uptime from `ProcessInfo`, and network counters from `getifaddrs`. Collection runs every two seconds without privileged helpers, root access, external APIs, or private system APIs.

The read-only [IOKit registry API](https://developer.apple.com/documentation/iokit/1514293-ioregistryentrycreatecfproperty/) is queried at six-second intervals while active. Optional properties include IOAccelerator utilization and AppleSmartBattery temperature, charge, cycle count, estimated health (raw/design capacity), voltage, current and signed battery watts (V × A). These vendor keys vary across hardware and OS releases. Missing values stay N/A. System thermal state is not a Celsius reading; battery power is not SoC power. CPU/GPU die sensors, fan RPM, process metrics and extra volumes remain open.

## Verification

`python3 plugins/system/tests/native_protocol_test.py` starts a local StreamDock-compatible WebSocket host and checks native registration, image output, all four actions, and settings. The collector was exercised on the local Apple Silicon Mac. A visual image preview was inspected. The app must be restarted after installation for the new plugin to load; a physical key and LCD check is still pending.

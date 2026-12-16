# System Monitor for FIFINE Control Deck

System Monitor renders live macOS metrics on black LCD key images. It has four actions: **System Metric**, **System Overview**, **Metric Graph**, and **Metric Carousel**. A thin accent animates around the number; the graph keeps up to 60 samples in memory. All keys share one native Swift collector.

## Install

Run `./scripts/install.sh system` from the repository root, then restart FIFINE Control Deck. The installer builds the native executable and backs up any previous plugin installation. `./scripts/package.sh system` creates an arm64 ZIP and SHA-256 checksum in `dist/`.

## Actions and settings

- **System Metric:** choose CPU usage, approximate RAM usage or used GB, free GB or used percentage on the root volume, download/upload speed, 1-minute load average, or uptime.
- **System Overview:** see CPU, RAM, root volume free space, and download speed on one key.
- **Metric Graph:** choose a metric and view its recent samples with its current value.
- **Metric Carousel:** choose several metrics and step through them with the key. Optional automatic rotation takes 3–60 seconds per page.

For network values, select an `en*` interface in the inspector. Automatic selection uses `en0` if present, otherwise the first `en*` interface. The speed is the change in that interface's byte counters between collections, not an Internet speed test. It can be zero on a disconnected interface. Counters are checked for resets, and temporarily unavailable readings show `N/A`.

CPU comes from Mach host CPU ticks. RAM comes from Mach VM page counts and is an **approximation** based on free, inactive, and speculative pages; it will not exactly match Activity Monitor's memory pressure. Root volume capacity comes from Foundation, load average from `getloadavg`, uptime from `ProcessInfo`, and network counters from `getifaddrs`. Collection runs every two seconds without privileged helpers, root access, external APIs, or private system APIs.

Hardware temperatures, GPU load, detailed process statistics, storage I/O, every-core CPU data, and other metrics in the development plan are not implemented in this version. The root volume reading does not describe every attached disk. Network interface selection is explicit because a reliable automatic active-interface result was unavailable in the tested environment.

## Verification

`python3 plugins/system/tests/native_protocol_test.py` starts a local StreamDock-compatible WebSocket host and checks native registration, image output, all four actions, and settings. The collector was exercised on the local Apple Silicon Mac. A visual image preview was inspected. The app must be restarted after installation for the new plugin to load; a physical key and LCD check is still pending.

# Control Deck research log

## Verified environment (2026-12-16)

- macOS 27.0.1, Apple Silicon (`arm64`).
- FIFINE Control Deck 2.10.179.426 is installed at `/Applications/fifine Control Deck.app`.
- The app reports `D6 PRO_0B11` as connected and displays a 5 × 3 key grid.
- The app log reports D6 Pro firmware `V3.D6.1.009` for the connected device.
- User plugins are loaded from `~/Library/Application Support/HotSpot/StreamDock/plugins/`.
- Installed plugins use `.sdPlugin` directories with a root `manifest.json`. The installed Weather plugin uses `CodePath` for an HTML/JavaScript runtime; the installed audio switcher uses `CodePathMac` for a native executable.
- The official [StreamDock Plugin SDK](https://github.com/MiraboxSpace/StreamDock-Plugin-SDK) includes JavaScript, Node.js, Python, C++, Qt, and Vue templates. Its documentation is linked from that repository.

## Proof of concept

The source for a development-only plugin is in `research/poc/`. It was installed into the user plugin directory and recognized after restarting Control Deck. Its action appeared in the action list and could be assigned to the top-left key on page 2 of the existing scene.

The HTML runtime connected to the local WebSocket. A generated 126 × 126 PNG appeared in the app's key preview. The Property Inspector opened; changing the label to `HELLO` updated the preview. After restarting Control Deck, the label was restored from saved settings. This confirms `willAppear`, `setImage`, `sendToPlugin`, `setSettings`, and `didReceiveSettings` for this app version.

The physical LCD display and `keyUp` event still require a physical button press. Reliable animation rate, RGB control, and other native APIs remain unverified. The test plugin must not be presented as a finished user plugin.

## RGB Controller API boundary (2026-12-16)

The [StreamDock Device SDK command list](https://creator.key123.vip/websocket/events-sent.html) documents `setBrightness`, `setLEDBrightness`, `setLEDColor`, and `setKeyboardRGBBacklight`. That interface addresses a device path through a separate device-control WebSocket; it does not establish that FIFINE Control Deck 2.10.179.426 forwards these commands from an ordinary plugin or that D6 Pro supports each one. No RGB command has been sent to the connected D6 Pro. Inspect the installed application's supported plugin events and confirm a D6 Pro-specific capability before enabling a write action. In particular, LCD brightness and housing RGB are different targets.

The installed Control Deck bundle includes `com.hotspot.streamdock.device.brightness.sdPlugin` with `"PrivateAPI": true`; it offers screen brightness and sleep actions, but does not publish a normal plugin implementation to copy. The application binary contains `lampControl` and `N4ProLampControl` strings, yet no installed `RGB Control` plugin was found. Those strings alone do not prove a D6 Pro route. The attached USB device reports vendor HOTSPOTEKUSB and serial `C511D3780B11` in the read-only IORegistry, confirming the device is present without taking its HID interface from Control Deck.

The [FIFINE D6 manual](https://m.media-amazon.com/images/I/B10SRIOVtDL.pdf#page=10) describes a separate plugin-control mode entered by double-pressing the hardware RGB button, then installing an official RGB Control plugin from the Store. It lists Off, On, Brightness, Rainbow, Buffer, Meteor, Circle, and three Audio Following actions. This is stronger evidence that a supported route may exist for some D6 variants, but the current Mac installation has no such plugin. Independent D6 owner reports conflict: [one reports the ring remains hardware-only](https://githubhelp.com/megarohas/megarohas_deck), while the manual documents plugin control. Do not infer this exact attached unit's capability from either source without a device-specific test through the official plugin.

On 2026-12-17, a read-only IOKit probe of the attached D6 Pro successfully opened its vendor HID interface nonexclusively while Control Deck was running. The device reports VID `0x3142`, PID `0x0060`, usage page `0xFFA0`, and `MaxOutputReportSize = 1024`, matching the [published 23-LED protocol](https://github.com/Wilian-N-Silva/fifine-d6-signalrgb). No output report was sent; visual response and plugin-control mode remain unverified.

Later that day, after the user double-pressed the physical RGB button for PC control mode, `bash plugins/rgb/tests/run_visual_test.sh` sent one 1024-byte `CRT` HID report for 15%-brightness cyan. IOKit returned success, and the user visually confirmed that the attached D6 Pro ring became cyan. This verifies one physical color command on this Mac, not yet the Control Deck key actions, effect timing, or coexistence of two simultaneous RGB controllers.

After selecting the native app by its actual bundle identifier `com.fifine.fifinecontroldeck`, Computer Use could inspect its window. On page 2 of Scene 1, the user had assigned `RGB Color` to a D6 Pro key. Its preview showed a red ring on black, and the Property Inspector displayed `HID report sent · visual check needed`. This is direct app evidence that the action rendered and reached a successful IOKit write after a key event. Whether the physical ring became red still awaits the user's visual answer. The same app preview displayed the MacBook battery at 100%, live Moscow weather values, and a CPU percentage from System Monitor.

The separate Weather plugin then displayed a live Open-Meteo temperature for Moscow, visibly changed its accent arc in the app preview, and restored the saved city after restarting Control Deck. The physical display and key press remain unverified.

Its city picker was later checked with `Paris`: the inspector listed Paris in France and several US states. Choosing Paris, Texas changed the weather button, and choosing Moscow, Russia restored the original location. This checks disambiguation without silently taking the first result.

Weather v0.2 added five actions: Current Weather, Weather Metric, Forecast, Weather Overview, and Weather Carousel. Each was installed and assigned to a separate key on page 2 of Scene 1. The app preview showed live Moscow values for each action; changing the metric to wind speed showed 5 km/h, Forecast showed tomorrow's high/low and rain probability, Overview combined temperature, humidity, wind, and precipitation, and Carousel visibly changed to its forecast screen automatically. An explicit Search button and Enter handler avoid focus loss during slow input in the embedded Property Inspector. These are app-preview observations; the physical LCD and physical key events are still unverified.

## Architecture decision

Use the confirmed HTML/JavaScript WebSocket route for the common plugin runtime and Property Inspector. Add native macOS helpers only for functions that require system APIs. Each finished plugin will have an independent `.sdPlugin` directory and package. The test plugin remains isolated under `research/`.

## Native Battery Monitor research

`IOPSCopyPowerSourcesInfo` and `IOPSGetPowerSourceDescription` returned the local MacBook's internal battery at 100%, including a hardware serial number for stable key binding. `system_profiler SPBluetoothDataType` returned no connected Bluetooth device data in this session, so no external-device claim is verified. The Battery Monitor uses a Swift native `CodePathMac` process because an HTML plugin cannot read IOKit directly. The native process connected to FIFINE Control Deck according to its log; a local WebSocket protocol test confirmed `registerPlugin`, `setImage`, device listing, and `setSettings`. The app window later became available: Battery Device was assigned to a key on page 2 of Scene 1, and its black key image and Property Inspector appeared. The key showed `SELECT DEVICE` until a battery was selected. The UI automation could not click the embedded device selector, so a real battery value on the key and the physical LCD remain to be checked.

## Native System Monitor research

The local Swift probe in `research/system-metrics.swift` confirmed that unprivileged Mach host APIs return CPU ticks and VM page counts, Foundation reports root-volume capacity, `getloadavg` reports load, and `getifaddrs` exposes per-interface byte counters. A SystemConfiguration default-interface query yielded no `PrimaryInterface` in this test environment. The plugin therefore lets the user choose an `en*` interface and defaults to `en0` if present.

The System Monitor's four native actions passed a local StreamDock-compatible WebSocket protocol test, including registration, PNG images, and setting persistence. A rendered RAM image was visually inspected. The new plugin has been installed but needs a Control Deck restart and app/physical-key verification. This first version exposes basic public-API metrics only; CPU/GPU temperature and other unavailable hardware counters are not inferred or faked.

## Activity Tracker source probe

Apple's [Core Graphics documentation](https://developer.apple.com/documentation/coregraphics/cgeventsource/secondssincelasteventtype%28_%3Aeventtype%3A%29) specifies `kCGAnyInputEventType` to measure time since the last keyboard, mouse, or tablet input. A probe with `.null` returned an unrelated value over 331,000 seconds. Using the any-input token (`UInt32.max` in Swift) returned about 18 seconds in the user session. `NSWorkspace.shared.frontmostApplication` returned `com.apple.Safari` in that session. The restricted sandbox returned 0 seconds and no frontmost application, so the plugin will need to check for unavailable data and never count that as real activity. The reproducible probe is `research/activity-source.swift`.

`research/activity-recorder.swift` is an early SQLite accounting prototype. It rejects missing activity or app data, discards gaps over five seconds to avoid counting sleep/suspension, applies a five-minute AFK threshold, and writes per-day/per-bundle active seconds locally. It has passed Swift typechecking, but is not yet wired to a Control Deck action or validated over a real session.

The initial Activity Tracker build had three native actions using this collector. A local WebSocket host confirmed registration, generated PNGs for each action, and saved settings. The rendered Activity Time image was inspected. A separate 2.2-second real-session harness wrote 2.208 active seconds to a temporary SQLite database and attributed them to `com.apple.Safari`. The plugin was installed, but the Computer Use native pipe failed during the attempted app verification, so its key image and physical LCD remain unverified.

Activity Tracker 0.2.1 now builds five actions, including a daily/weekly goal and seven-day graph. The SQLite period test covers today, yesterday, lifetime, seven-day history, and splitting a sample across midnight; the local WebSocket test covers all five PNG outputs. The Control Deck process observed below still runs Activity Tracker 0.1.0, because it was restarted before the newer build was installed. Another application restart is required to verify 0.2.1 in the app.

Activity Tracker 0.2.2 additionally checks the current Core Graphics GUI session before counting a sample. On this Mac, the read-only `CGSessionCopyCurrentDictionary()` returned `kCGSessionOnConsoleKey=true`, `kCGSessionLoginDoneKey=true`, and undocumented `CGSSessionScreenIsLocked=true` while the screen was locked. A locked session is excluded, and the first interval after unlock is discarded. The lock key may be absent on another macOS version; the public console/login flags still gate tracking there. The actual lock/unlock transition has not yet been observed in a Control Deck session.

After another user restart, Control Deck launched the installed Activity Tracker 0.2.2 process. Once the Mac was unlocked, the same session query returned `kCGSessionOnConsoleKey=true` and no lock key. This confirms the new binary is loaded and the queried session state changes across lock/unlock; the actual recording counters inside Control Deck still need observation. Native Computer Use continued to report `Sky Computer Use native pipe startup failed` even after unlock.

With Activity Tracker 0.2.2 running in Control Deck and the Mac unlocked, read-only SQLite queries of `~/Library/Application Support/FIFINEPluginSuite/activity.sqlite3` showed the total rising from 607.286 to 617.285 seconds across two observations. This confirms that the installed plugin records real-session activity into its user database. The physical key image and whether lock/unlock suppresses accumulation in the live process still need direct checks.

On page 3 of Scene 1, `Activity Goal` was assigned to a D6 Pro key. The app preview showed a 3% daily ring and `15 / 480 MIN`; its Property Inspector displayed the daily/weekly selector and target setting. This connects the live SQLite totals to a rendered Control Deck key. The physical LCD remains unverified.

`Codex Dual Limits` was also assigned on page 3. Its preview and Property Inspector showed a connected Codex account with live 300-minute and 10080-minute limit windows; the displayed remaining percentages changed across observations (26%/49% to 21%/48%). This verifies the AI Usage Monitor's app-server data reaching a Control Deck key preview, not just a standalone protocol probe. The physical LCD remains unverified.

## Control Deck runtime after restart (2026-12-17)

FIFINE Control Deck restarted at 11:54:45 local time. Its process arguments show the connected `D6` and `D6-Pro`, application version 2.10, and nine running native plugin processes: Battery, System, Activity, Calendar, GitHub, Media, Audio, AI Usage, and RGB. Weather uses an embedded HTML runtime and therefore has no separate native process. The RGB process reports plugin version 0.2.0, confirming that Control Deck loaded the installed bundle. A `codex app-server --stdio` child process also runs under the loaded AI Usage Monitor. The running Activity process reports 0.1.0, predating the installed 0.2.1 update. Process evidence confirms loading, not rendering or physical button behavior. Native Computer Use still fails with `Sky Computer Use native pipe startup failed`, so the app interface cannot currently be inspected by that tool.

## Calendar EventKit permission probe

Apple's [EventKit access guidance](https://developer.apple.com/documentation/EventKit/accessing-the-event-store) requires purpose strings, separate calendar/reminder authorization, and a calendar entitlement for sandboxed macOS apps. The old `requestAccess` API is deprecated on modern macOS; Apple's [migration note](https://developer.apple.com/documentation/technotes/tn3152-migrating-to-the-latest-calendar-access-levels) calls for the full-access request methods when reading data.

`research/calendar-eventkit.swift` reported `notDetermined` for both events and reminders. The ad-hoc signed `research/calendar-helper/FIFINE Calendar Helper.app` builds with stable bundle ID and usage descriptions. A no-prompt launch reported both statuses as `0` (`notDetermined`) and a valid code signature. It did not query private event or reminder content. The helper has explicit `--request-events` and `--request-reminders` modes for an eventual authorized permission check; they have not been run.

The Calendar plugin now packages a dedicated signed helper and five native actions. Its no-permission snapshot returned `eventsAuthorized:false`, `remindersAuthorized:false`, and empty source/event arrays. A local WebSocket test verified action registration, all five images, and settings; the `ALLOW` image was visually inspected. No EventKit permission request has been run yet, so real data and the physical LCD are unverified.

## GitHub Contributions research

The existing `gh` CLI is configured for `TheAndreyZakharov`, but `gh auth status` reports its token as invalid. The plugin does not read or copy that credential. GitHub's [GraphQL authentication guidance](https://docs.github.com/en/graphql/guides/forming-calls-with-graphql) requires a token, and its [ContributionsCollection reference](https://docs.github.com/en/graphql/reference/users) provides per-day counts and total contributions. Private/internal contributions require the optional `read:user` scope. The plugin uses a local secure token field and Keychain service, not StreamDock settings.

A mock GraphQL session verified a two-year lifetime total of five contributions, two daily values, and reuse of cached year data on a second call. The four native actions passed a local WebSocket protocol test. The signed helper added, read, and removed a temporary Keychain test entry, while its no-token snapshot returned `needsAuth`. Neither test used a live token. Real account values, Keychain behavior after an app update, and the physical LCD remain unverified.

## Media Canvas research

The [StreamDock SDK event reference](https://deepwiki.com/MiraboxSpace/StreamDock-Plugin-SDK/2.1-websocket-communication-protocol) documents `willAppear.payload.coordinates` with `column` and `row`. ImageIO returned full 40 × 40 frames for a locally generated optimized GIF whose red square moved between frames; the old square was absent from the second decoded frame. This justified one shared ImageIO source for the first GIF implementation.

A 630 × 378 striped PNG was split into 15 126 × 126 tiles; the first-column tiles returned red, green, and blue in row order. A gap test generated a 670-pixel-wide full canvas when the horizontal gap was ten pixels. A two-frame GIF test verified frame selection and compositing. The native WebSocket test produced 15 distinct PNG tile images from the numbered black setup pattern. The physical D6 Pro layout, live file picker, and frame timing on the LCDs remain unverified.

## Property Inspector routing on FIFINE Control Deck 2.10.179.426

The bundled Streamlabs and Discord inspectors distinguish the registration
UUID from the selected action's context in the fifth callback argument.
A redacted diagnostic against the already-open RGB inspector in CEF 109
confirmed that a settings request and an LCD preview request sent with
the registration UUID both returned under the selected key's context.
One settings query using the reply's selected context did not receive a
matching reply. No settings values, images or key identifiers were recorded.
No setting or HID action was changed.

The previous mock equated the two identifiers and missed the stalled
Appearance filter. The shared inspector now routes with the registration UUID
and checks the selected key on replies. It accepts a valid per-key bootstrap
snapshot and retries missing settings reads a bounded number of times.
An unavailable preview does not prohibit editing known settings.

# Battery Monitor for FIFINE Control Deck

Battery Monitor is a native macOS plugin with three actions: **Battery Device**, **Battery Carousel**, and **Battery Overview**. Its key images use a black background, animated device silhouettes and a separate white charge readout. The plugin reads [IOKit power sources](https://developer.apple.com/documentation/iokit/1523839-iopscopypowersourcesinfo) and needs no Apple developer account or network service.

## Install

Run `./scripts/install.sh battery` from the repository root and restart FIFINE Control Deck. The script compiles the Swift source for the local Mac and backs up an existing installation. Run `./scripts/package.sh battery` to build an arm64 ZIP and SHA-256 file in `dist/`.

## Actions

**Battery Device** binds one key to a stable device identifier. **Battery Carousel** cycles through selected known devices on press; automatic rotation is optional. **Battery Overview** defaults to the animated icon and up to three devices. Choose **Dual rings**, **Horizontal bars**, **Concentric rings**, or **Nested semicircles** for up to four selected devices with color-coded charge meters and compact labels. In every Battery action, **Appearance → Show title** is enabled by default; turning it off hides the key heading and gives the remaining content more space. The inspector offers devices with a current or last recorded battery percentage, including 0%. A saved assignment is kept if its device temporarily has no reading. Known devices are stored in `~/Library/Application Support/FIFINEPluginSuite/battery-devices.json`; a disconnected device keeps its last known level and key binding.

An offline device can be removed with **Forget** in the inspector. The plugin reads Power Sources, published IORegistry HID battery properties and the **connected** section of macOS System Information’s Bluetooth JSON report. The plugin also reads the structured accessory power report from `pmset -g accps -xml` for Bluetooth LE mice and keyboards without published HID levels. Both subprocesses are read-only and run with timeouts while a Battery key is visible. There is no pairing, active connection, raw HID input, or network call. The source of each level is shown in the inspector. The local registry may contain serials, addresses, names and last levels, never the raw report.

A stable serial or address is required (except for the internal Mac battery). Same-name accessories stay separate. Known serial/address aliases preserve bindings on provider changes. Separate left, right and case levels appear when macOS reports them. An unknown level is not zero: a connected device can show **NO LEVEL**, while missing or disconnected readings with history are marked **LAST**. No charging status is inferred from an old report. Hardware, vendor software and macOS permissions determine which levels are visible. Tests exercise mocked Bluetooth reports, not a promise of support on any untested model.

Choose display order with the arrows, optionally skip offline devices, and set a low warning threshold (5–50%). An unchecked list means no devices; a new, unconfigured list starts with all known devices.

## Verification

`python3 plugins/battery/tests/native_protocol_test.py` checks the native WebSocket handshake, image output, device response, and saved key selection against a local test host. The local Mac's IOKit source returned 100% charge with a stable serial ID, and FIFINE Control Deck's log confirms that the native plugin connected. Visual assignment to a key, the physical LCD, and key presses still need direct verification.

Under **Appearance**, **Show decoration** controls the optional illustration and its animation for that key. Hide the equipment illustration and its animation independently of the title. Charge percentages, warning states, level colors and selected data charts are retained. **Show title** is a separate setting. Both are on by default.

# Battery Monitor for FIFINE Control Deck

Battery Monitor is a native macOS plugin with three actions: **Battery Device**, **Battery Carousel**, and **Battery Overview**. Its key images use a black background, battery color thresholds, and a moving accent arc. The plugin reads [IOKit power sources](https://developer.apple.com/documentation/iokit/1523839-iopscopypowersourcesinfo) and needs no Apple developer account or network service.

## Install

Run `./scripts/install.sh battery` from the repository root and restart FIFINE Control Deck. The script compiles the Swift source for the local Mac and backs up an existing installation. Run `./scripts/package.sh battery` to build an arm64 ZIP and SHA-256 file in `dist/`.

## Actions

**Battery Device** binds one key to a device's stable hardware serial number. **Battery Carousel** cycles through selected known devices on press; automatic rotation is optional. **Battery Overview** shows up to three known devices. The inspector lists connected and previously known devices. Known devices are stored in `~/Library/Application Support/FIFINEPluginSuite/battery-devices.json`; a disconnected device keeps its last known level and key binding.

An offline device can be removed with **Forget** in the inspector. Power Sources devices require a stable serial. A second, read-only IORegistry provider checks HID services for BatteryPercent and a serial or address; it never opens a device to monitor its inputs. No percentage is inferred from connection state. Per-component AirPods levels and reconnection on external hardware still require verification. Choose display order with the arrows, optionally skip offline devices, and set a low warning threshold (5–50%). An unchecked list means no devices; a new, unconfigured list starts with all known devices.

## Verification

`python3 plugins/battery/tests/native_protocol_test.py` checks the native WebSocket handshake, image output, device response, and saved key selection against a local test host. The local Mac's IOKit source returned 100% charge with a stable serial ID, and FIFINE Control Deck's log confirms that the native plugin connected. Visual assignment to a key, the physical LCD, and key presses still need direct verification.

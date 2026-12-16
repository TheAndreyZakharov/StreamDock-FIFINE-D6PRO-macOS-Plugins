# Audio Switcher research and CoreAudio foundation

`native/AudioDevices.swift` reads the current CoreAudio device list, stable device UIDs, input/output capabilities, transport type, and the three system defaults. `select(uid:kind:)` resolves a current AudioObjectID from the stored UID before writing a system default. It rejects offline devices and a direction that the device does not support. CoreAudio may apply a default change asynchronously, so the plugin checks the new default before reporting success.

## Install and actions

Run `./scripts/install.sh audio` and restart FIFINE Control Deck. **Select Microphone** restores a selected system input. **Select Output** chooses a specific output. **Cycle Outputs** rotates through checked, available outputs. **Audio Profile** applies a saved output, microphone, optional system sounds device, and optional output volume together. **Audio Status** shows the current system input and output. Choose devices by name in each action's Property Inspector; the saved binding uses the permanent CoreAudio UID. Offline saved bindings remain available and display an offline state. Changes made in macOS System Settings update the key through CoreAudio listeners.

The plugin changes system defaults only when a selection or profile key is pressed. It does not capture or record audio. An app that uses its own device selection may keep that device. Unsupported output volume controls report a partial application. Device switching has not yet been confirmed on a physical key. Automatic audio lock remains planned.

## Verification

Run `bash plugins/audio/tests/run_probe.sh` to print the live, read-only JSON inventory. The probe does not alter system settings. A macOS execution sandbox may hide audio devices; the normal user session returned 14 devices on the development Mac. `bash plugins/audio/tests/run_self_select_test.sh` re-selects only the existing default input and output, confirms they remain selected, and rejects an offline UID. `python3 plugins/audio/tests/native_protocol_test.py` checks registration, PNG images for all five actions, settings persistence, and applies a profile made from the currently active devices through a local WebSocket host.

Apple's [CoreAudio documentation](https://developer.apple.com/documentation/CoreAudio) describes the hardware system and device properties. [`AudioObjectSetPropertyData`](https://developer.apple.com/documentation/coreaudio/audioobjectsetpropertydata%28_%3A_%3A_%3A_%3A_%3A_%3A%29) may apply changes asynchronously, which is why the plugin must verify the resulting default.

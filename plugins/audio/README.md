# Audio Switcher research and CoreAudio foundation

`native/AudioDevices.swift` reads the current CoreAudio device list, stable device UIDs, input/output capabilities, transport type, and the three system defaults. `select(uid:kind:)` resolves a current AudioObjectID from the stored UID before writing a system default. It rejects offline devices and a direction that the device does not support. CoreAudio may apply a default change asynchronously, so a caller must observe and confirm the new default before reporting success.

Run `bash plugins/audio/tests/run_probe.sh` to print the live, read-only JSON inventory. This is a foundation for the Audio Switcher plugin, not an installable plugin yet. The probe does not record audio or alter system settings. A macOS execution sandbox may hide audio devices; the normal user session returned the expected device list on the development Mac.

Apple's [CoreAudio documentation](https://developer.apple.com/documentation/CoreAudio) describes the hardware system and device properties. [`AudioObjectSetPropertyData`](https://developer.apple.com/documentation/coreaudio/audioobjectsetpropertydata%28_%3A_%3A_%3A_%3A_%3A_%3A%29) may apply changes asynchronously, which is why the plugin must verify the resulting default.

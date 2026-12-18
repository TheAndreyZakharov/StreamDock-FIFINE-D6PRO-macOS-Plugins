# RGB Controller

In **Appearance**, turn off **Show title** for a larger LCD ring and label. Turn off **Show decoration** for a static preview that still shows the color and effect. Neither per-key setting changes the physical ring.

Four Control Deck actions are available: RGB Power, RGB Color, RGB Effect, and RGB Brightness. Each has a black key icon; active effects animate on the key and the 23-LED ring. Effects are solid, rainbow, breathe, meteor, circle, wave, pulse, and off. RGB Power shows **TURN** above **ON** or **OFF**, describing the next command, not verified hardware state. RGB Power can toggle or force on/off and restore the last effect. RGB Color and RGB Effect have per-key color, effect, brightness, and speed. RGB Brightness can increase, decrease, set, or cycle a level; adjust the step for a relative change. The plugin never starts lighting on launch.

### Brightness and speed

- Start **RGB Color** or **RGB Effect** by pressing the configured key. In that key's inspector, changing its brightness or speed applies on slider release if it still owns the running effect. Editing another key, changing the color/effect selection, or editing with RGB off only saves settings. Press the configured key to apply them.
- Speed applies to animated effects only. **Solid** and **Off** disable it. **RGB Brightness → Set value** adjusts an already-on ring immediately; with the ring off it saves the value without waking the LEDs. Pressing a dedicated Brightness key while the ring is off updates the level for the next explicit ON command.
- For a quick visual check after installation, enter PC control mode, choose **Circle**, then press the key. Compare brightness around 20% and 80%, and speed at 1% and 100%, changing one slider at a time. No other RGB controller should drive the ring during this check.

Before using a key, double press the D6 Pro's physical RGB button to enter PC control mode, as described in the FIFINE manual. Do not use another RGB action or controller simultaneously. The property inspector reports whether IOKit accepted a HID output report; it cannot read back actual LED color. A single low-brightness cyan report sent by the visual test turned the attached D6 Pro ring cyan on 2026-12-17. Control Deck key actions and animations still require physical checks.

Build and install with `./scripts/install.sh rgb`, then restart FIFINE Control Deck. `bash plugins/rgb/tests/run_packet_test.sh` validates the packet and effects without writing to the device. `bash plugins/rgb/tests/run_probe.sh` opens the device for a read-only identity check.

For a supervised hardware check, first double press the physical RGB button for PC mode, then run `bash plugins/rgb/tests/run_visual_test.sh`. It sends one low-brightness cyan HID report. The command only confirms whether macOS accepted the report; a person must inspect the ring to confirm the color. The physical RGB button can return the device to its built-in mode.

## Hardware research

The connected D6 Pro reports USB VID `0x3142`, PID `0x0060`, vendor usage page `0xFFA0`, and a 1024-byte output report. `bash plugins/rgb/tests/run_probe.sh` uses IOKit to confirm that the vendor HID interface can be opened with nonexclusive access while FIFINE Control Deck remains running. The probe reads identity and capabilities only; it sends no report. The normal macOS user session opened the attached device successfully on 2026-12-17.

The [FIFINE manual](https://m.media-amazon.com/images/I/B10SRIOVtDL.pdf#page=10) describes double-pressing the physical RGB button to enter plugin-control mode. The [published vendor-derived encoder](https://github.com/Wilian-N-Silva/fifine-d6-signalrgb/blob/main/Fifine_D6_Pro.js#L21-L28) sends a fixed header followed by the 23 LED colors, not speed or brightness fields. The plugin scales the RGB bytes for brightness and advances the pattern at the selected speed before filling that same report. On macOS IOKit takes report ID 0 separately from the 1024-byte payload. `bash plugins/rgb/tests/run_slider_test.sh` checks the bundled inspector and real SDK path through the packet encoder with fake output, without opening a device. Only the earlier static cyan test was visually confirmed on physical LEDs.

# RGB Controller

In **Appearance**, turn off **Show title** for a larger LCD ring and label. Turn off **Show decoration** for a static preview that still shows the color and effect. Neither per-key setting changes the physical ring.

Four Control Deck actions are available: RGB Power, RGB Color, RGB Effect, and RGB Brightness. Each has a black key icon; active effects animate on the key and the 23-LED ring. Effects are solid, rainbow, breathe, meteor, circle, wave, pulse, and off. The inspector and each preset key show the saved color/effect instead of mirroring an unrelated active preset. RGB Power shows **TURN** above **ON** or **OFF**, describing the next command, not verified hardware state. RGB Power can toggle or force on/off and can restore the last effect. Each RGB Color key stores its own name, color, effect, brightness, and speed in Control Deck settings. RGB Brightness can increase, decrease, set, or cycle a level with a configurable step. The plugin sends output only after a key press, and stops on exit; it does not resume an effect on launch.

Before using a key, double press the D6 Pro's physical RGB button to enter PC control mode, as described in the FIFINE manual. Do not use another RGB action or controller simultaneously. The property inspector reports whether IOKit accepted a HID output report; it cannot read back actual LED color. A single low-brightness cyan report sent by the visual test turned the attached D6 Pro ring cyan on 2026-12-17. Control Deck key actions and animations still require physical checks.

Build and install with `./scripts/install.sh rgb`, then restart FIFINE Control Deck. `bash plugins/rgb/tests/run_packet_test.sh` validates the packet and effects without writing to the device. `bash plugins/rgb/tests/run_probe.sh` opens the device for a read-only identity check.

For a supervised hardware check, first double press the physical RGB button for PC mode, then run `bash plugins/rgb/tests/run_visual_test.sh`. It sends one low-brightness cyan HID report. The command only confirms whether macOS accepted the report; a person must inspect the ring to confirm the color. The physical RGB button can return the device to its built-in mode.

## Hardware research

The connected D6 Pro reports USB VID `0x3142`, PID `0x0060`, vendor usage page `0xFFA0`, and a 1024-byte output report. `bash plugins/rgb/tests/run_probe.sh` uses IOKit to confirm that the vendor HID interface can be opened with nonexclusive access while FIFINE Control Deck remains running. The probe reads identity and capabilities only; it sends no report. The normal macOS user session opened the attached device successfully on 2026-12-17.

The [FIFINE manual](https://m.media-amazon.com/images/I/B10SRIOVtDL.pdf#page=10) describes double-pressing the physical RGB button to enter plugin-control mode. An [independent D6 Pro implementation](https://github.com/Wilian-N-Silva/fifine-d6-signalrgb) documents the 23-LED, 1024-byte `CRT` output report. The packet format is covered by a local unit test, and one static cyan report received visual confirmation on this exact D6 Pro from macOS.

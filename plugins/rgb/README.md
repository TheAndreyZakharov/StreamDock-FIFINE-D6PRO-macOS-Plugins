# RGB Controller research

The connected D6 Pro reports USB VID `0x3142`, PID `0x0060`, vendor usage page `0xFFA0`, and a 1024-byte output report. `bash plugins/rgb/tests/run_probe.sh` uses IOKit to confirm that the vendor HID interface can be opened with nonexclusive access while FIFINE Control Deck remains running. The probe reads identity and capabilities only; it sends no report. The normal macOS user session opened the attached device successfully on 2026-12-17.

The [FIFINE manual](https://m.media-amazon.com/images/I/B10SRIOVtDL.pdf#page=10) describes double-pressing the physical RGB button to enter plugin-control mode. An [independent D6 Pro implementation](https://github.com/Wilian-N-Silva/fifine-d6-signalrgb) documents the 23-LED, 1024-byte `CRT` output report. The packet format and physical response still need confirmation on this exact D6 Pro from macOS. Until then, this folder is research and a read-only probe, not an installable RGB plugin.

# Media Canvas for FIFINE Control Deck

Media Canvas joins up to 15 D6 Pro keys into one 5 × 3 image. Each key runs the same **Canvas Tile** action, automatically using the SDK's row and column from `willAppear`. A numbered black test pattern makes setup and orientation visible before media is selected. The Property Inspector shows a whole-canvas preview and a grid of connected tile positions.

## Install and setup

Run `./scripts/install.sh media` and restart FIFINE Control Deck. On a separate page, place Canvas Tile on the 15 keys. All tiles on one device with the same **Canvas ID** share one source and one frame scheduler. Set a different ID for another canvas or page. If the SDK does not provide a key's coordinates, select its row and column manually. Duplicate positions are reported.

Click **Choose Image, GIF, or Video** in any tile's inspector. A local macOS file picker copies one file into `~/Library/Application Support/FIFINEPluginSuite/media-canvas/` so the original can later be moved or removed. The plugin accepts PNG, JPEG, GIF, TIFF, WebP, HEIC, and HEIF up to 50 MB when ImageIO can decode them, plus MP4, MOV, and M4V up to 500 MB when AVFoundation can decode them. One copy per selected file is stored per canvas, not per tile. Use **Add to playlist** for up to 32 items. Previous/Next and a 1–3600 second slideshow are available; zero disables automatic advance. **Remove current** deletes only the current stored copy after an inspector confirmation. Replacing the current item preserves other playlist entries.

The inspector controls Fit, Fill, Stretch, Zoom, horizontal and vertical position, optional physical-gap compensation (0–24 pixels), playback speed, and Play/Pause/Restart. Choose play/pause, restart, next or previous for tile presses. These canvas settings are separate from each tile's Canvas ID and manual position. Media and canvas settings are restored after a plugin restart. One ImageIO source selects a GIF frame; AVFoundation extracts video frames without an external runtime dependency. The shared renderer then sends 15 cropped pieces from the same frame. The frame cap is 1, 2 or 5 FPS. Short animations are stretched to avoid sampling a single frame forever; unchanged tiles are skipped and a slow send retains just the newest pending image. The host still sends sequentially; perfectly atomic physical updates are not promised.

This version supports still images, GIFs, and videos without sound. The physical gap size still requires calibration. Canvas IDs distinguish pages because the available action event does not expose a reliable page identifier. The plugin does not take over page navigation; use Control Deck's normal page controls to leave the canvas.

## Verification

`bash plugins/media/tests/run_render_test.sh` checks row orientation, cropping, gap size, persisted media, a two-frame optimized GIF, and MP4 extraction and restart when FFmpeg is installed for the test fixture. `python3 plugins/media/tests/native_protocol_test.py` checks the WebSocket registration and 15 distinct PNG key images. A test tile was visually inspected. A full page in FIFINE Control Deck, the physical LCDs, and maximum practical animation frame rate still need direct verification.

## Check a complete wall

The inspector counts **unique positions**, not just callbacks. It lists missing key numbers and highlights duplicate assignments with a red multiplicity badge. **Ready** requires all 15 positions exactly once. Use the manual column/row selectors to resolve a collision without changing the media.

After building, run **python3 -B tests/media_wall.py**. It opens the actual local plugin against a loopback host, joins all 15 positions out of order and verifies every decoded LCD pixel against an asymmetric source. It checks the complete preview, zero spacing and a 13-pixel gap, then deliberately duplicates a position. This verifies host rendering, not USB transfer timing or physical bezels.

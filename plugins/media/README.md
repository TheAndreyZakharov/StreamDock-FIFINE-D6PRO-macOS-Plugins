# Media Canvas for FIFINE Control Deck

Media Canvas joins up to 15 D6 Pro keys into one 5 × 3 image. Each key runs the same **Canvas Tile** action, automatically using the SDK's row and column from `willAppear`. A numbered black test pattern makes setup and orientation visible before media is selected. The Property Inspector shows a whole-canvas preview and a grid of connected tile positions.

## Install and setup

Run `./scripts/install.sh media` and restart FIFINE Control Deck. On a separate page, place Canvas Tile on the 15 keys. All tiles on one device with the same **Canvas ID** share one source and one frame scheduler. Set a different ID for another canvas or page. If the SDK does not provide a key's coordinates, select its row and column manually. Duplicate positions are reported.

Click **Choose Image or GIF** in any tile's inspector. A local macOS file picker copies one file into `~/Library/Application Support/FIFINEPluginSuite/media-canvas/` so the original can later be moved or removed. The plugin accepts PNG, JPEG, GIF, TIFF, HEIC, and HEIF up to 50 MB when ImageIO can decode them. One copy is stored per canvas, not per tile. **Remove** deletes that stored copy after an inspector confirmation.

The inspector controls Fit, Fill, Stretch, Zoom, horizontal and vertical position, optional physical-gap compensation (0–24 pixels), GIF speed, and Play/Pause/Restart. Pressing any tile toggles playback. These canvas settings are separate from each tile's Canvas ID and manual position. Media and canvas settings are restored after a plugin restart. A single ImageIO source selects a GIF frame, renders the whole canvas, then sends the 15 cropped pieces from that frame. The animation is capped at five updates per second; the SDK sends key images sequentially, so perfectly atomic physical updates are not promised.

This version supports still images and GIFs. Video, WebP, playlists, and calibrated physical gap size remain in the development plan. Canvas IDs distinguish pages because the available action event does not expose a reliable page identifier. The plugin does not take over page navigation; use Control Deck's normal page controls to leave the canvas.

## Verification

`bash plugins/media/tests/run_render_test.sh` checks row orientation, cropping, gap size, persisted media, and a two-frame optimized GIF. `python3 plugins/media/tests/native_protocol_test.py` checks the WebSocket registration and 15 distinct PNG key images. A test tile was visually inspected. A full page in FIFINE Control Deck, the physical LCDs, and maximum practical GIF frame rate still need direct verification.

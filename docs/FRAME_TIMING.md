# LCD motion and 15-key playback: what was measured

The D6 Pro has 5 columns × 3 rows. For a wall, add **Media Canvas → Canvas Tile** to the 15 positions on the same device and page, assign one Canvas ID, and select one local GIF or video from any tile. Leave **Wait for all 15 positions** on; resolve missing or duplicate coordinates in the inspector. Start at 5 FPS. Try 30 or experimental 60 only for media with enough distinct source frames. Slow/Off for ordinary icons and the Media frame cap are separate controls.

## Offline measurements on the development Mac

These are examples, not throughput guarantees. The actual native plugin sent PNGs over the documented local WebSocket protocol; no physical deck, private media or user accounts were used.

| Workload | Target | Observed by the loopback host |
| --- | --- | --- |
| One native Audio key, 1.25 s | 30 / 60 decorative updates/s | 29.6 / 59.2 images/s |
| Fifteen native Audio keys, 2.1 s | 30/60 selected per key | 126 messages total in either fast mode; all 15 served. Default: 63 total. |
| 5 × 3 GIF, authored 20/30/50/40 ms holds | 30 / 60 walls/s | About 25 / 29 complete walls/s; the source averages 28.6 frames/s |
| 5 × 3 H.264, 60 distinct source frames/s | 30 walls/s | 29.9 complete walls/s; 6.35 ms 95th-percentile first/last receipt span |
| Same H.264 | Experimental 60 walls/s | 57.4 complete walls/s; 5.81 ms 95th-percentile span. After a tile rejoined: 55.7 walls/s in that run. |

Run `./scripts/test.sh` (or `./scripts/verify-clean.sh` for an exact commit). Local tests exercise 1/2/5/10/15/24/30/60 caps. The receiver timestamps every image **before PNG decoding** and reassembles 238,140 visible pixels from each complete batch. GIFs are compared to the authored pixels. For MP4, the oracle independently decodes uncropped frames with AVFoundation. The suite also checks source phase at normal and half speed, static zero/13-pixel spacing, missing and duplicate positions, late joins, pause/restart, repeated appearance, device/host loss and a deliberately stalled transport. One delayed-send fixture replaces 59 stale complete batches. File type, image complexity, foreground load, host pressure, policy, and source frame timing can all lower the observed rate.

## What the SDK cannot promise

The [StreamDock SDK protocol reference](https://github.com/MiraboxSpace/StreamDock-Plugin-Builder/blob/main/skills/streamdock-plugin-builder/references/events.md) specifies individual `setImage` messages addressing action contexts; it does not document a wall swap, physical refresh timestamp, or synchronized display acknowledgement. All tiles in a stable host batch come from the same captured source sample. They are still delivered sequentially. During membership changes, an already issued message cannot be withdrawn. [AVFoundation distinguishes requested and actual sample time](https://developer.apple.com/documentation/avfoundation/creating-images-from-a-video-asset); a target does not manufacture frames in the source.

## Physical acceptance still required

With the owner's agreement, set up a separate D6 Pro page. Use a nonprivate asymmetric clip with a frame number/pattern spanning all 15 cells. Film the entire panel at a known higher camera rate, note panel/bezel gaps, and compare the first and last visible transitions over repeated trials at 5, 15, 30 and 60. Record source FPS, selected cap, OS/Control Deck versions, power policy, median/95th/worst skew and dropped visible transitions. Repeat after page hide/show, a tile move, USB reconnect and sleep/wake. Test live-resource use and a 24-hour soak separately. **No physical result, atomic refresh or stable release is asserted here.**

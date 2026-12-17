# Release gates

[The development plan](docs/DEVELOPMENT_PLAN.md) remains authoritative. This is a development collection, not a stable release. Existing evidence from earlier versions is recorded separately in [research](docs/RESEARCH.md).

## Reproducible checks

- `./scripts/test.sh`: real native entrypoints against a local WebSocket host, all 42 inspectors in a non-persistent WebKit view, all five Weather plugin entrypoints, PNG dimensions, key settings and previews, local provider and media tests. The fake transport is confined to tests.
- `python3 -B tests/motion.py`: real PNG stream, default black pixels, changing frames, slow/disabled modes, a 15-key shared animation budget, and no hidden-key frames. The main runner selects the current accessibility and thermal policy automatically. Use `./tests/preview.sh` after a build for an isolated six-key animation preview.
- `python3 -B tests/animated_wall.py`: unequal-delay GIF and 60-fps H.264, phase/order, full-pixel reconstruction, host skew, readiness, pause/restart, late join, and device reconnect. FFmpeg is required for the video fixture.
- `./tests/install.sh`: all eleven bundles in an isolated temporary HOME, replacement without stale files, restorable backup and single uninstall.
- `./scripts/package.sh all`: local independent archives plus development collection; extracted contents revalidated before publication to dist.
- `python3 scripts/generate-icons.py --check`: verify all icons match their vector definitions without overwriting them.

## Required before Stable

1. Restart Control Deck only with the owner's agreement. Verify drag-and-drop, live inspector, settings persistence, page changes and LCD legibility for every action. Check all 15 coordinates, synchronization and gap size on the physical D6 Pro.
2. Test disconnect/reconnect, sleep/wake, offline, and 24-hour load. Compare each available system metric against a known reference. Unsupported IORegistry keys stay unavailable; do not label thermal state as temperature.
3. Verify live Calendar and Reminders separately with user authorization. The helper now supports a configurable 1–30 day Next search and reports an explicit timeout rather than zero. Test grant, denial, revocation, application-closed behavior and installed updates on the physical macOS/Control Deck setup.
4. Use a user-selected GitHub token in Keychain to verify real private-count policy, revocation, reconnect and lifetime completeness. Test the installed Codex CLI signed in, signed out, after a reset and overnight. Add providers only for supported APIs.
5. Supervise real audio changes and lock conflict handling. Verify external HID batteries, including unavailable fields and similarly named devices. Test PC-mode RGB in person. LCD brightness remains unsupported without a confirmed command.
6. Supervise opt-in Spotify Automation/privacy and real CDN artwork. Document real-device images and panel skew; do not equate host timing with visible LCD refresh.

## Remaining software vs. host evidence

- **Implemented and host-tested:** 37 native actions plus five Weather actions; RU coverage of 315 authored static inspector strings; allowlisted same-action profiles; local Activity CSV/JSON, idempotent restore, retention and selective erasure; [single-key and wall timing](docs/FRAME_TIMING.md). These profiles do not recreate a Control Deck page.
- **Software still open:** Calendar's optional live EventKit change notifications and optional calendar/reminder write actions; optional background/login Activity with shared state and duplicate-accounting protection; activity categorization and interval-level history; wider dynamic/native localization; optional integrations only where documented sources exist. No agent is installed or activated. Per-item media in/out points and advanced editing are not implemented.
- **Hardware/account gates:** the numbered items above. A loopback reconnect or a deliberately delayed socket is not a test of USB wake, sustained load or real account permissions.

Do not publish the development collection as stable. RGB remains experimental. GitHub release tags, shared downloads, and any Control Deck marketplace submission are separate decisions.

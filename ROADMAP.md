# Release gates

[The development plan](docs/DEVELOPMENT_PLAN.md) remains authoritative. This is a development collection, not a stable release. Existing evidence from earlier versions is recorded separately in [research](docs/RESEARCH.md).

## Reproducible checks

- `./scripts/test.sh`: real native entrypoints against a local WebSocket host, all 41 inspectors in a non-persistent WebKit view, all five Weather plugin entrypoints, PNG dimensions, key settings and previews, local provider and media tests. The fake transport is confined to tests.
- `python3 -B tests/motion.py`: real PNG stream, default black pixels, changing frames, slow/disabled modes, a 15-key shared animation budget, and no hidden-key frames. The main runner selects the current accessibility and thermal policy automatically. Use `./tests/preview.sh` after a build for an isolated six-key animation preview.
- `./tests/install.sh`: all ten bundles in an isolated temporary HOME, replacement without stale files, restorable backup and single uninstall.
- `./scripts/package.sh all`: local independent archives plus development collection; extracted contents revalidated before publication to dist.
- `python3 scripts/generate-icons.py --check`: verify all icons match their vector definitions without overwriting them.

## Required before Stable

1. Restart Control Deck only with the owner's agreement. Verify drag-and-drop, live inspector, settings persistence, page changes and LCD legibility for every action. Check all 15 coordinates, synchronization and gap size on the physical D6 Pro.
2. Test disconnect/reconnect, sleep/wake, offline, and 24-hour load. Compare each available system metric against a known reference. Unsupported IORegistry keys stay unavailable; do not label thermal state as temperature.
3. Verify live Calendar and Reminders separately with user authorization. The helper currently searches only today and tomorrow, and a timed-out reminder fetch can look empty. Extend the horizon and distinguish timeout from empty before certifying it. Test newly authorized and revoked states.
4. Use a user-selected GitHub token in Keychain to verify real private-count policy, revocation, reconnect and lifetime completeness. Test the installed Codex CLI signed in, signed out, after a reset and overnight. Add providers only for supported APIs.
5. Supervise real audio changes and lock conflict handling. Verify external HID batteries, including unavailable fields and similarly named devices. Test PC-mode RGB in person. LCD brightness remains unsupported without a confirmed command.
6. Finish full localization, reusable profile exchange, detailed data-history controls, optional background tracking with duplicate-accounting protection, additional supported sensors, and documentation based on actual device capture. No agent or login item is installed by default.

Do not publish the development collection as stable. RGB remains experimental. GitHub release tags, shared downloads, and any Control Deck marketplace submission are separate decisions.

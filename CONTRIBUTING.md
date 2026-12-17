# Contributing and reproducing a development build

Read the [development plan](docs/DEVELOPMENT_PLAN.md), [release gates](ROADMAP.md) and [security notes](SECURITY.md) before changing a plugin. Do not start a live device, account or permission test as part of offline work.

## Rebuild a committed revision

On an Apple Silicon Mac with the listed [development dependencies](README.md), run:

```sh
./scripts/verify-clean.sh
```

The command prints the exact commit and an ignored evidence directory under `dist/`. It exports with `git archive`, builds all eleven bundles in Release, tests the native host protocol and real WebKit rendering, installs only to a temporary HOME, packages eleven standalone ZIPs plus the development collection, and checks every hash. Reports stay beside `COMMIT`; archives are in that export's `source/dist/`. FFmpeg enables the independent video oracle; a skipped video fixture is not a passed video test. An existing uncommitted worktree edit, even to a helper, is not included.

For a focused change, run `./scripts/build.sh <plugin>`, its offline tests and `git diff --check`. Never test RGB HID writes, account access, Calendar permissions, real audio switching or login items without the owner's separate approval. Do not commit compiled binaries, exports, SQLite history, recordings, tokens, serials or personal media.

## Reporting and ownership

Report OS, Control Deck and plugin versions, action, expected and observed behavior. Distinguish simulator output from camera-observed LCD results and indicate whether reduced-motion/power settings are active. Redact personal records and account or device identifiers. See the [hardware acceptance procedure](docs/FRAME_TIMING.md).

Follow the plan's owner-only author, committer and signature requirements, and any explicit instruction to keep work local. Verify signatures before sharing. Never request the owner's private key or add another identity/trailer. No automatic publication or stable release tag is part of these tests.

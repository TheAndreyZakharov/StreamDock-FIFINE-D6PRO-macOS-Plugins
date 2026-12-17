# AI Usage Monitor for Codex

The plugin starts one local `codex app-server --stdio` process, performs `initialize`, `account/read`, and `account/rateLimits/read`, and listens for sparse rate-limit update notifications. It requests a fresh snapshot every two minutes. It uses the Codex CLI's supported login and does not read tokens or make a model request.

## Install and actions

Run `./scripts/install.sh ai_usage`, then restart FIFINE Control Deck. Add **Codex Dual Limits** to see the short and long windows on one key. The default remains side-by-side rings. In **General → Layout**, choose **Nested semicircles** for two Apple Watch–style gauges, or use the existing concentric rings or horizontal bars. **Codex Single Limit** shows one window, **Codex Reset Countdown** focuses on time, and **Codex Usage Overview** shows both as text. Tap a key to toggle countdown versus exact reset time; hold for at least 0.7 seconds to refresh. In the Property Inspector, choose the short or long window for single and countdown actions, refresh manually, or select a Codex executable.

In Nested semicircles, the outer meter is the short window and the inner meter is the long window. Both show the remaining share of their own limits. Green means 75–100% remaining, yellow 40–74%, orange 15–39%, and red 0–14%. These colors describe quota, not the chosen icon accent. The rows label each window and show its percentage and reset time; a missing window stays neutral with a dash, distinct from a red 0%.

The client detects Codex in common Homebrew and user paths, then the newest VS Code Codex extension. A 25-second reply timeout and reconnect backoff recover stalled App Server connections. A secondary-only response stays in the long slot and unknown or equal durations preserve distinct primary/secondary positions. Missing windows stay unavailable; the model does not invent a quota or assume a reset occurred solely because the clock reached `resetsAt`. The key marks data older than five minutes as stale. It clears the old snapshot on sign-out or account change, and shows a sign-in message if the CLI has no ChatGPT account.

`bash plugins/ai_usage/tests/run_model_test.sh` checks parsing and countdown edge cases. `bash plugins/ai_usage/tests/run_layout_test.sh` builds an isolated fixture variant of the native plugin and checks the 126 × 126 key images, settings and previews through an actual loopback WebSocket. This test never starts Codex or uses an account. `bash plugins/ai_usage/tests/run_client_probe.sh` checks the live local App Server without printing account identity or percentages. `python3 plugins/ai_usage/tests/native_protocol_test.py` checks all four action images and live limit values through a local WebSocket host. On the development Mac with Codex CLI 0.178.0-alpha.5, the live probe found a `codex` limit group with 300-minute and 10080-minute windows.

The plugin is installable. The physical D6 Pro keys and long-press behavior still need direct verification in FIFINE Control Deck.

Protocol source: [Codex App Server](https://github.com/openai/codex/blob/main/codex-rs/app-server/README.md). The runtime schema is generated from the installed CLI with `codex app-server generate-json-schema`.

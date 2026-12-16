# AI Usage Monitor for Codex

The source in `native/` contains a working Codex App Server client and usage model. It starts one local `codex app-server --stdio` process, performs `initialize`, `account/read`, and `account/rateLimits/read`, and listens for sparse rate-limit update notifications. It requests a fresh snapshot every two minutes. It uses the Codex CLI's supported login and does not read tokens or make a model request.

The client detects Codex in common Homebrew and user paths, then the newest VS Code Codex extension. The planned Property Inspector will allow an explicit path if automatic detection fails. Missing windows stay unavailable; the model does not invent a quota or assume a reset occurred solely because the clock reached `resetsAt`.

`bash plugins/ai_usage/tests/run_model_test.sh` checks parsing and countdown edge cases. `bash plugins/ai_usage/tests/run_client_probe.sh` checks the live local App Server without printing account identity or percentages. On the development Mac with Codex CLI 0.178.0-alpha.5, the live probe found a `codex` limit group with 300-minute and 10080-minute windows.

The installable D6 Pro plugin and physical key rendering are still in progress.

Protocol source: [Codex App Server](https://github.com/openai/codex/blob/main/codex-rs/app-server/README.md). The runtime schema is generated from the installed CLI with `codex app-server generate-json-schema`.

# GitHub Contributions for FIFINE Control Deck

GitHub Contributions uses the official GraphQL API to display a contribution count, a selectable 4/8/12-week graph, current or longest streak, and a three-period overview. Its live key images use a black background and green accents. A single helper fetches and caches the data for all active keys.

## Install and connect

Run `./scripts/install.sh github` from the repository root, then restart FIFINE Control Deck. `./scripts/package.sh github` creates an arm64 ZIP and SHA-256 checksum in `dist/`.

In a GitHub action's Property Inspector, click **Connect GitHub**. A local macOS secure text field asks for a personal access token and saves it in macOS Keychain. The token is never returned to the inspector, saved in button settings, logged, or included in a package. The helper sends it only to `https://api.github.com/graphql` over HTTPS. The tested machine's existing `gh` CLI token is invalid, so the plugin does not reuse it. A token with only public repository access can show public contributions; GitHub's optional `read:user` scope is needed to include private/internal contributions the account is allowed to see. No token has been entered or used by this plugin yet.

## Actions

- **Contribution Count:** today, yesterday, current week, month, year, last 7/30/365 days, or lifetime. Press to cycle periods.
- **Contribution Graph:** 4, 8 or 12 weeks of daily counts.
- **Contribution Streak:** current or longest consecutive contribution days. Press to toggle.
- **GitHub Overview:** today's, this week's, and this year's counts.

The helper reads the authenticated account's creation year and fetches one GraphQL calendar per calendar year. It caches historical years and refreshes the current year every ten minutes. A lifetime number appears only when every year has loaded; partial history is labelled `PARTIAL` and lifetime shows a dash. Cached days are only available offline when a random ID saved with this token in Keychain matches the cache. Reconnect older credentials once to enable this protection. HTTP 401/403 does not show prior data; rate limits and incomplete years cannot produce a complete lifetime total. The cache contains contribution counts, not the token. Contributions include more than commits, so the count is never labelled “commits.”

Use **Disconnect** and confirm in the native prompt to delete the plugin’s Keychain item and cache. This does not revoke the token on GitHub. Only one authenticated account is active at a time. A changed ad-hoc helper signature may trigger a macOS Keychain prompt after an update; this still needs verification on the user's machine.

## Verification

`bash plugins/github/tests/run_graphql_client_test.sh` uses an in-process mock URL protocol to check token header use, two-year lifetime aggregation, and cache reuse without contacting GitHub. `python3 plugins/github/tests/native_protocol_test.py` checks plugin registration, all four action images, and settings against a local WebSocket host. The signed helper's `--keychain-test` mode successfully added, read, and removed a separate temporary test entry. A real GraphQL response and physical LCD still require a valid token and direct verification.

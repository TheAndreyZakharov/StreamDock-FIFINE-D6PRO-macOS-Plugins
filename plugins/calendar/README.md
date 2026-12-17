# Calendar for FIFINE Control Deck

Calendar reads events and reminders through macOS EventKit. It has five black-background actions: **Calendar Today**, **Calendar Tomorrow**, **Next Event**, **Reminders Due**, and **Calendar Overview**. The static icons and live key images use readable type and a moving accent arc.

## Install

Run `./scripts/install.sh calendar` from the repository root, then restart FIFINE Control Deck. The build creates an ad-hoc signed local `FIFINE Calendar Helper.app` with a stable bundle ID and macOS permission descriptions. `./scripts/package.sh calendar` creates an arm64 ZIP and SHA-256 checksum in `dist/`.

Calendar and Reminders permission requests are **separate** and begin only when their respective Allow button is clicked in the Property Inspector. The plugin shows `ALLOW` until access is granted, and `EVENTS ONLY`, `TASKS ONLY`, or `PARTIAL DATA` when only one source is available. Permission can later be changed in macOS Privacy & Security. No Calendar or Reminders app window is needed to read data. The plugin uses only the system's connected accounts; it does not log in to Google or iCloud separately.

## Actions

- **Calendar Today:** future or ongoing timed events overlapping today, plus incomplete reminders due today or earlier.
- **Calendar Tomorrow:** events beginning tomorrow and incomplete reminders due tomorrow. Its footer shows the first timed event's start when available; all-day events are excluded from that time.
- **Next Event:** next future event in the helper's today/tomorrow range, with start time, optional title, and countdown. Hide event titles to protect privacy.
- **Reminders Due:** incomplete reminders due today or earlier.
- **Calendar Overview:** total counts for today and tomorrow.

Today and Overview can include finished events and exclude events in progress. Due-today totals can omit previous days’ overdue tasks. Next Event respects the all-day filter. Permission clicks are queued during refresh. A failed helper is reported separately. The inspector selects calendar sources and reminder lists per key, includes all-day events by option, and offers a manual refresh. A shared EventKit snapshot refreshes every two minutes and on key press. Event titles stay in process memory for the Next Event key and are not sent to external services. The first version does not mark tasks complete or modify events. Some detailed counting rules, progress views, and custom date actions from the development plan remain pending.

## Verification

`python3 plugins/calendar/tests/native_protocol_test.py` checks native registration, PNG output for all five actions, and settings against a local WebSocket host. The helper's no-permission snapshot returned explicit false authorization flags and no data. The helper's ad-hoc signature and package checksum passed. Live calendar/reminder values and the physical LCD still need a permission grant and direct verification.

# Calendar for FIFINE Control Deck

Calendar reads events and reminders through macOS EventKit. It has five black-background actions: **Calendar Today**, **Calendar Tomorrow**, **Next Event**, **Reminders Due**, and **Calendar Overview**. The static icons and live key images use readable type and a moving accent arc.

## Install

Run `./scripts/install.sh calendar` from the repository root, then restart FIFINE Control Deck. The build creates an ad-hoc signed local `FIFINE Calendar Helper.app` with a stable bundle ID and macOS permission descriptions. `./scripts/package.sh calendar` creates an arm64 ZIP and SHA-256 checksum in `dist/`.

Calendar and Reminders permission requests are **separate** and begin only when their respective Allow button is clicked in the Property Inspector. The plugin shows `ALLOW` until access is granted, and `EVENTS ONLY`, `TASKS ONLY`, or `PARTIAL DATA` when only one source is available. Permission can later be changed in macOS Privacy & Security. No Calendar or Reminders app window is needed to read data. The plugin uses only the system's connected accounts; it does not log in to Google or iCloud separately.

## Actions

When a key’s **Appearance → Show title** is off, counts, times and labels use the reclaimed space. It is on by default and saved per key. This is separate from the meeting-title privacy controls and does not change source colors or permissions.

- **Today:** remaining, total, current or elapsed events; events, reminders, or separate counts. Task progress uses completed reminders, not elapsed meetings. Incomplete reminders due today may optionally include older overdue tasks.
- **Tomorrow:** overlapping events and due reminders. The first/last timed meeting starts tomorrow (not an all-day event at midnight or a carry-over meeting). Schedule view shows their times and total non-overlapping busy time. Titles are off until opted in. A missing provider never appears as a free day.
- **Next Event:** looks 1–30 calendar days ahead from today. Optionally prefer a meeting now and show its end/countdown. The clock can show time or countdown, with a calendar-colored border and a privacy switch for titles.
- **Reminders:** incomplete due today or tomorrow, all incomplete (including undated), completed today, overdue, or the next future deadline. A date-only reminder is overdue only after its due day ends.
- **Overview:** today/tomorrow, this week, remaining week, next week, next deadline or a selected date between seven days ago and 30 days ahead. Optionally switch view on key press; otherwise press to refresh.

Source filters are saved per key and can reset to all sources. By default each event uses its Apple Calendar calendar color; reminders use their list color when EventKit provides one. One color gives a solid outline. Mixed sources give a segmented outline weighted by the events and tasks shown; the settings panel shows the same source swatches. The digits remain white by default. Disable **Use source colors on the key border** to hide it. This reads the source calendar color exposed by macOS; it does not infer colors from titles, import per-event web-provider labels, or change colors in the calendar. Filtering does not rewrite Calendar or Reminders. The helper reads the current macOS accounts using public EventKit, includes recurring occurrences individually, always excludes canceled events and excludes invitations you declined unless enabled. Permissions are separate. An unavailable or timed-out category shows a status instead of zero; the other category remains usable. Titles and calendar records stay on the Mac, in memory, and are not included in settings or exported data.

The shared in-memory snapshot refreshes periodically (two minutes), on wake, at day/time-zone changes, when settings are opened and on key press. Permission requests and background reads have separate time limits. An ignored permission request cannot indefinitely block later refreshes. Initial permission granting, Apple/iCloud/Google/Exchange sync, revocation, closed-app behavior and physical LCD legibility still require a live user-authorized test. A permanently running EventKit change listener and reminder write actions are not installed.

## Verification

From the repo root, run `bash plugins/calendar/tests/run_stats.sh` for calendar math; after `./scripts/build.sh calendar`, run `python3 -B plugins/calendar/tests/snapshot_protocol.py` for native fixture rendering without accessing real calendar records. Both run in the full offline suite.

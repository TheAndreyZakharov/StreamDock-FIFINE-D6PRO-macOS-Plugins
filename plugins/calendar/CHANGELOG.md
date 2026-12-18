# Calendar changes

## 0.8.1 · Development

Load Appearance settings and previews for the selected key when Control Deck uses a different inspector registration ID. Preserve saved settings when switching keys or reconnecting.

## 0.8.0 · Development

Use a single local snapshot check about every ten minutes and when the key or inspector’s Refresh button is pressed. Replace overlapping helper observation with authenticated one-shot messages, bounded retry, and independent in-memory Calendar and Reminders snapshots. Mark last-known values stale; discard them when macOS confirms access or sources are gone.

## 0.7.0 · Development

Expand Calendar Overview’s Micro Calendar to today, tomorrow, both days, or the current local calendar week. Use a full-width time grid with solid source-colored blocks, separate all-day events and no event titles. React to EventKit change signals through the authenticated helper, with a bounded polling fallback. Make decoration independent of titles on every Calendar action.

## 0.6.0 · Development

Launch the signed Calendar app through macOS Launch Services with a mutually authenticated local-only reply socket. Distinguish denied, write-only, missing, partial and empty sources. Default unspecific Today keys to the full day. Add an opt-in, source-colored two-day calendar timeline.

## 0.5.0 · Development

Reflow counts, schedules, reminder views and status when the per-key title is hidden. Keep title privacy and source-colored borders independent.

## 0.4.0 · Development

Add selectable bounded 30/60 Hz icon motion, private same-action presentation profiles, and expanded English/Russian inspector controls.

## 0.3.0 · Development

Add seven LCD palettes and Smooth motion without changing EventKit access.

## 0.2.0 · Development

Queue permission requests and add count, all-day and title privacy options.

Shared inspector, independent runtime packaging and visual system: see the [suite change log](../../CHANGELOG.md).

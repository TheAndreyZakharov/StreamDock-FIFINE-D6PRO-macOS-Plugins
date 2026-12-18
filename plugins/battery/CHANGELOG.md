# Battery Monitor changes

## 0.5.4 · Development

Load Appearance settings and previews for the selected key when Control Deck uses a different inspector registration ID. Preserve saved settings when switching keys or reconnecting.

## 0.5.3 · Development

Show the per-key title and decoration switches above the preview in compact Appearance panes. Keep preferences independent and hide the preview until a frame is available.

## 0.5.2 · Development

Hide the equipment illustration and its animation independently of the title. Charge percentages, warning states, level colors and selected data charts are retained.

## 0.5.1 · Development

Right-align charge values and give device names more space in the semicircle legend.

## 0.5.0 · Development

Match the four Codex Dual Limits layouts, extend the meter layouts to four devices, and reflow all Battery actions when the title is hidden. The classic overview remains selectable.

## 0.4.5 · Development

Only offer devices with a battery percentage in the inspector. Keep existing assignments during gaps or disconnects.

## 0.4.4 · Development

Keep the semicircle overview free of the classic battery glyph at startup and during display changes.

## 0.4.3 · Development

Merge HID and power-source records by the physical Bluetooth identifier while preserving existing key assignments. Add an optional nested-semicircle overview.

## 0.4.2 · Development

Read Bluetooth accessory percentages from the same macOS power-source report as `pmset -g accps`, including BLE mice and keyboards absent from HID battery reports.

## 0.4.1 · Development

Recognize more Bluetooth report layouts and discover batteries whose device identity is published by a parent HID service.

## 0.4.0 · Development

Add selectable bounded 30/60 Hz icon motion, private same-action presentation profiles, and expanded English/Russian inspector controls.

## 0.3.0 · Development

Merge connected Bluetooth, HID and Power Sources reports, show accessories and their separate components, preserve old bindings and mark stale data.

## 0.2.0 · Development

Read published HID battery levels and expose offline filtering, ordering and low-battery thresholds.

Shared inspector, independent runtime packaging and visual system: see the [suite change log](../../CHANGELOG.md).

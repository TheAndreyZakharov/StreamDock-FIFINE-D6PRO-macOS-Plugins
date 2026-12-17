# Change log

## Synchronized playback and portable controls · Development

All 11 independently versioned bundles now expose bounded adaptive 30 Hz / experimental 60 Hz decorative motion and local same-action profiles. Media 0.5.0 adds the 15-position barrier, monotonic source timing and bounded whole-batch transport. Activity 0.5.0 adds local backup/merge and confirmed history controls. [Host timing and hardware gates](docs/FRAME_TIMING.md) stay separate. The bilingual catalog covers 315 authored static inspector strings. No account, physical refresh, login item or stable release is implied.

## LCD palettes and connected devices · Development

- [Activity Tracker 0.4.0](plugins/activity/CHANGELOG.md): Keep white readouts on black with seven selectable palettes and optional Smooth motion.
- [AI Usage Monitor 0.3.0](plugins/ai_usage/CHANGELOG.md): Apply the selected icon accent to ordinary limit rings; retain warning cues.
- [Audio Switcher 0.5.0](plugins/audio/CHANGELOG.md): Match animated headphones, speakers, displays and microphones to configured or current routes; add per-key overrides.
- [Battery Monitor 0.3.0](plugins/battery/CHANGELOG.md): Merge connected Bluetooth, HID and Power Sources reports, show accessories and their separate components, preserve old bindings and mark stale data.
- [Calendar 0.3.0](plugins/calendar/CHANGELOG.md): Add seven LCD palettes and Smooth motion without changing EventKit access.
- [GitHub Contributions 0.3.0](plugins/github/CHANGELOG.md): Add a default 7×7 graph, grid/overlay/logo views and opt-in daily commit-only GraphQL totals.
- [Media Canvas 0.4.0](plugins/media/CHANGELOG.md): Identify missing and duplicate tile positions, choose setup colors and test two full-wall pixel reconstructions.
- [RGB Controller 0.4.0](plugins/rgb/CHANGELOG.md): Match animated LCD glows to the actual preview colors without introducing HID writes.
- [Spotify Now Playing 0.1.0](plugins/spotify/CHANGELOG.md): Add an opt-in macOS player helper, cover, text and combined modes, pause privacy and memory-only artwork.
- [System Monitor 0.3.0](plugins/system/CHANGELOG.md): Add active, inactive, purgeable and estimated available memory, swap capacity, disk GiB, charging and optional named CPU/GPU temperatures.
- [Weather 0.4.0](plugins/weather/CHANGELOG.md): Apply palettes, white readouts and Smooth motion to current conditions, metrics and forecasts.

## Earlier development series

Black LCD update: live motion for 36 native actions and five Weather actions, energy-aware native scheduling, reduced-motion support, bounded frame queues and an isolated preview capture. All 52 static fallbacks use pure black negative space. Media never draws the motion layer over the owner's content.

Original two-tone icons replace the letter, sample-value and missing-glyph artwork across the 41 actions. Ten separate plugin emblems no longer reuse the first action. Native deployments now match macOS 14.0 arm64. All bundles share a local settings shell and render previews; native transport closes with the host. Runtime-only packages are rechecked after extraction. No stable tag or public release is implied.

- [Activity Tracker 0.3.0](plugins/activity/CHANGELOG.md): Track uninterrupted sessions and rolling periods; correct seven-day graph totals and AFK state.
- [AI Usage Monitor 0.2.0](plugins/ai_usage/CHANGELOG.md): Keep sparse windows distinct, bound RPC waits and add concentric and horizontal layouts.
- [Audio Switcher 0.4.0](plugins/audio/CHANGELOG.md): Remember offline names, reorder cycles by role, and clear temporary status after switching.
- [Battery Monitor 0.2.0](plugins/battery/CHANGELOG.md): Read published HID battery levels and expose offline filtering, ordering and low-battery thresholds.
- [Calendar 0.2.0](plugins/calendar/CHANGELOG.md): Queue permission requests and add count, all-day and title privacy options.
- [GitHub Contributions 0.2.0](plugins/github/CHANGELOG.md): Scope caches to a Keychain generation, add disconnect, period choices and variable graph spans.
- [Media Canvas 0.3.0](plugins/media/CHANGELOG.md): Add bounded playlists, slideshow, WebP where supported, frame limits and safe file replacement.
- [RGB Controller 0.3.0](plugins/rgb/CHANGELOG.md): Preview the actual preset, add wave/pulse effects and stop on transport failure.
- [System Monitor 0.2.0](plugins/system/CHANGELOG.md): Expose GPU, thermal state, wired and compressed RAM, swap and battery telemetry where available.
- [Weather 0.3.0](plugins/weather/CHANGELOG.md): Add 35 metrics in total, saved places, optional air quality, city-wide updates and persistent fallback.

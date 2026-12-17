# Change log

## Development series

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

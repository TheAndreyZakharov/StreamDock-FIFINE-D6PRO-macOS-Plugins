<div align="center">

<img src="forreadme/fifine-logo.png" alt="FIFINE logo" width="300"/>

# StreamDock-FIFINE-D6PRO-macOS-Plugins

**Plugins for FIFINE Control Deck on macOS**

**Twelve plugins and seven palettes for the FIFINE AmpliGame D6 Pro**

[![Русский](https://img.shields.io/badge/README_Language-Русский-blue)](README_RU.md)
[![English](https://img.shields.io/badge/README_Language-English-brightgreen)](README.md)

</div>

This repository contains twelve independent plugins for FIFINE Control Deck on macOS. They display live information on the LCD keys, switch audio devices, play local media and control the RGB ring on the AmpliGame D6 Pro. Each plugin is installed as a separate `.sdPlugin` bundle.

The project includes animated and static covers for native folders, pages and application shortcuts. The galleries below show the original files and the examples show how individual keys and the full deck look in use.

[Plugins](#plugins) · [Icon gallery](#icon-gallery) · [Demos](#demos) · [Installation](#installation) · [Setup](#setup)

## Plugins

| # | Plugin | Description | Folder |
| ---: | --- | --- | --- |
| 1 | **Weather** | Current conditions, forecasts, selectable metrics and a carousel. | [`weather`](plugins/weather/) |
| 2 | **Battery Monitor** | Charge levels for the Mac and supported devices, with overview and carousel modes. | [`battery`](plugins/battery/) |
| 3 | **System Monitor** | CPU, GPU, memory, storage, temperature, power and network readings. | [`system`](plugins/system/) |
| 4 | **Activity Tracker** | Active time, time by application, goals, a weekly graph and tracking controls. | [`activity`](plugins/activity/) |
| 5 | **Calendar** | Today and tomorrow, the next event, reminders and an overview from macOS. | [`calendar`](plugins/calendar/) |
| 6 | **GitHub Contributions** | Contribution counts, daily heatmaps and streaks. | [`github`](plugins/github/) |
| 7 | **Media Canvas** | One image, GIF or video across up to 15 keys, with a shared playlist and playback controls. | [`media`](plugins/media/) |
| 8 | **Image Key** | An image or animation on one LCD key, with Fit and Fill modes. | [`image_key`](plugins/image_key/) |
| 9 | **Audio Switcher** | Input and output selection, output cycling, audio profiles and microphone lock. | [`audio`](plugins/audio/) |
| 10 | **AI Usage Monitor** | Codex usage across the short and weekly windows, with reset countdowns. | [`ai_usage`](plugins/ai_usage/) |
| 11 | **Spotify Now Playing** | Desktop Spotify track information, album artwork and three display layouts. | [`spotify`](plugins/spotify/) |
| 12 | **RGB Controller** | D6 Pro ring power, colors, brightness and effects. | [`rgb`](plugins/rgb/) |

## Icon gallery

Each palette contains 56 plugin PNGs and 91 standalone designs. Each standalone design has a PNG and a GIF. Every original is shown in its own clickable cell on the palette page.

| Palette | Example PNG | Example GIF | All images |
| --- | --- | --- | --- |
| Multicolor | <a href="icons/multicolor/calendar/plugin.png"><img src="icons/multicolor/calendar/plugin.png" width="70" alt="Calendar"/></a> | <a href="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/power-on.gif"><img src="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/power-on.gif" width="70" alt="Power ON"/></a> | [Open gallery](icons/gallery/multicolor.md) |
| Lilac | <a href="icons/lilac/calendar/plugin.png"><img src="icons/lilac/calendar/plugin.png" width="70" alt="Calendar"/></a> | <a href="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/power-on.gif"><img src="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/power-on.gif" width="70" alt="Power ON"/></a> | [Open gallery](icons/gallery/lilac.md) |
| Blue | <a href="icons/blue/calendar/plugin.png"><img src="icons/blue/calendar/plugin.png" width="70" alt="Calendar"/></a> | <a href="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/power-on.gif"><img src="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/power-on.gif" width="70" alt="Power ON"/></a> | [Open gallery](icons/gallery/blue.md) |
| Pink | <a href="icons/pink/calendar/plugin.png"><img src="icons/pink/calendar/plugin.png" width="70" alt="Calendar"/></a> | <a href="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/power-on.gif"><img src="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/power-on.gif" width="70" alt="Power ON"/></a> | [Open gallery](icons/gallery/pink.md) |
| Red | <a href="icons/red/calendar/plugin.png"><img src="icons/red/calendar/plugin.png" width="70" alt="Calendar"/></a> | <a href="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/power-on.gif"><img src="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/power-on.gif" width="70" alt="Power ON"/></a> | [Open gallery](icons/gallery/red.md) |
| Green | <a href="icons/green/calendar/plugin.png"><img src="icons/green/calendar/plugin.png" width="70" alt="Calendar"/></a> | <a href="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/power-on.gif"><img src="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/power-on.gif" width="70" alt="Power ON"/></a> | [Open gallery](icons/gallery/green.md) |
| White | <a href="icons/white/calendar/plugin.png"><img src="icons/white/calendar/plugin.png" width="70" alt="Calendar"/></a> | <a href="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/power-on.gif"><img src="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/power-on.gif" width="70" alt="Power ON"/></a> | [Open gallery](icons/gallery/white.md) |

[Bundled plugin images and pack previews](icons/gallery/bundled.md) · [Key art setup](icons/key-art/)

<details>
<summary>All 56 multicolor plugin icons</summary>

#### Weather

<table>
  <tr>
    <td align="center"><a href="icons/multicolor/weather/plugin.png"><img src="icons/multicolor/weather/plugin.png" width="76" alt="Weather"/></a><br/><sub>Weather</sub></td>
    <td align="center"><a href="icons/multicolor/weather/carousel.png"><img src="icons/multicolor/weather/carousel.png" width="76" alt="Weather Carousel"/></a><br/><sub>Weather Carousel</sub></td>
    <td align="center"><a href="icons/multicolor/weather/current.png"><img src="icons/multicolor/weather/current.png" width="76" alt="Current Weather"/></a><br/><sub>Current Weather</sub></td>
    <td align="center"><a href="icons/multicolor/weather/forecast.png"><img src="icons/multicolor/weather/forecast.png" width="76" alt="Forecast"/></a><br/><sub>Forecast</sub></td>
    <td align="center"><a href="icons/multicolor/weather/metric.png"><img src="icons/multicolor/weather/metric.png" width="76" alt="Weather Metric"/></a><br/><sub>Weather Metric</sub></td>
    <td align="center"><a href="icons/multicolor/weather/overview.png"><img src="icons/multicolor/weather/overview.png" width="76" alt="Weather Overview"/></a><br/><sub>Weather Overview</sub></td>
  </tr>
</table>

#### Battery Monitor

<table>
  <tr>
    <td align="center"><a href="icons/multicolor/battery/plugin.png"><img src="icons/multicolor/battery/plugin.png" width="76" alt="Battery Monitor"/></a><br/><sub>Battery Monitor</sub></td>
    <td align="center"><a href="icons/multicolor/battery/carousel.png"><img src="icons/multicolor/battery/carousel.png" width="76" alt="Battery Carousel"/></a><br/><sub>Battery Carousel</sub></td>
    <td align="center"><a href="icons/multicolor/battery/device.png"><img src="icons/multicolor/battery/device.png" width="76" alt="Battery Device"/></a><br/><sub>Battery Device</sub></td>
    <td align="center"><a href="icons/multicolor/battery/overview.png"><img src="icons/multicolor/battery/overview.png" width="76" alt="Battery Overview"/></a><br/><sub>Battery Overview</sub></td>
  </tr>
</table>

#### System Monitor

<table>
  <tr>
    <td align="center"><a href="icons/multicolor/system/plugin.png"><img src="icons/multicolor/system/plugin.png" width="76" alt="System Monitor"/></a><br/><sub>System Monitor</sub></td>
    <td align="center"><a href="icons/multicolor/system/carousel.png"><img src="icons/multicolor/system/carousel.png" width="76" alt="Metric Carousel"/></a><br/><sub>Metric Carousel</sub></td>
    <td align="center"><a href="icons/multicolor/system/graph.png"><img src="icons/multicolor/system/graph.png" width="76" alt="Metric Graph"/></a><br/><sub>Metric Graph</sub></td>
    <td align="center"><a href="icons/multicolor/system/metric.png"><img src="icons/multicolor/system/metric.png" width="76" alt="System Metric"/></a><br/><sub>System Metric</sub></td>
    <td align="center"><a href="icons/multicolor/system/overview.png"><img src="icons/multicolor/system/overview.png" width="76" alt="System Overview"/></a><br/><sub>System Overview</sub></td>
  </tr>
</table>

#### Activity Tracker

<table>
  <tr>
    <td align="center"><a href="icons/multicolor/activity/plugin.png"><img src="icons/multicolor/activity/plugin.png" width="76" alt="Activity Tracker"/></a><br/><sub>Activity Tracker</sub></td>
    <td align="center"><a href="icons/multicolor/activity/application.png"><img src="icons/multicolor/activity/application.png" width="76" alt="Application Time"/></a><br/><sub>Application Time</sub></td>
    <td align="center"><a href="icons/multicolor/activity/control.png"><img src="icons/multicolor/activity/control.png" width="76" alt="Activity Control"/></a><br/><sub>Activity Control</sub></td>
    <td align="center"><a href="icons/multicolor/activity/goal.png"><img src="icons/multicolor/activity/goal.png" width="76" alt="Activity Goal"/></a><br/><sub>Activity Goal</sub></td>
    <td align="center"><a href="icons/multicolor/activity/graph.png"><img src="icons/multicolor/activity/graph.png" width="76" alt="Activity Graph"/></a><br/><sub>Activity Graph</sub></td>
    <td align="center"><a href="icons/multicolor/activity/time.png"><img src="icons/multicolor/activity/time.png" width="76" alt="Activity Time"/></a><br/><sub>Activity Time</sub></td>
  </tr>
</table>

#### Calendar

<table>
  <tr>
    <td align="center"><a href="icons/multicolor/calendar/plugin.png"><img src="icons/multicolor/calendar/plugin.png" width="76" alt="Calendar"/></a><br/><sub>Calendar</sub></td>
    <td align="center"><a href="icons/multicolor/calendar/next.png"><img src="icons/multicolor/calendar/next.png" width="76" alt="Next Event"/></a><br/><sub>Next Event</sub></td>
    <td align="center"><a href="icons/multicolor/calendar/overview.png"><img src="icons/multicolor/calendar/overview.png" width="76" alt="Calendar Overview"/></a><br/><sub>Calendar Overview</sub></td>
    <td align="center"><a href="icons/multicolor/calendar/reminders.png"><img src="icons/multicolor/calendar/reminders.png" width="76" alt="Reminders Due"/></a><br/><sub>Reminders Due</sub></td>
    <td align="center"><a href="icons/multicolor/calendar/today.png"><img src="icons/multicolor/calendar/today.png" width="76" alt="Calendar Today"/></a><br/><sub>Calendar Today</sub></td>
    <td align="center"><a href="icons/multicolor/calendar/tomorrow.png"><img src="icons/multicolor/calendar/tomorrow.png" width="76" alt="Calendar Tomorrow"/></a><br/><sub>Calendar Tomorrow</sub></td>
  </tr>
</table>

#### GitHub Contributions

<table>
  <tr>
    <td align="center"><a href="icons/multicolor/github/plugin.png"><img src="icons/multicolor/github/plugin.png" width="76" alt="GitHub Contributions"/></a><br/><sub>GitHub Contributions</sub></td>
    <td align="center"><a href="icons/multicolor/github/count.png"><img src="icons/multicolor/github/count.png" width="76" alt="Contribution Count"/></a><br/><sub>Contribution Count</sub></td>
    <td align="center"><a href="icons/multicolor/github/graph.png"><img src="icons/multicolor/github/graph.png" width="76" alt="Contribution Graph"/></a><br/><sub>Contribution Graph</sub></td>
    <td align="center"><a href="icons/multicolor/github/overview.png"><img src="icons/multicolor/github/overview.png" width="76" alt="GitHub Overview"/></a><br/><sub>GitHub Overview</sub></td>
    <td align="center"><a href="icons/multicolor/github/streak.png"><img src="icons/multicolor/github/streak.png" width="76" alt="Contribution Streak"/></a><br/><sub>Contribution Streak</sub></td>
  </tr>
</table>

#### Media Canvas

<table>
  <tr>
    <td align="center"><a href="icons/multicolor/media/plugin.png"><img src="icons/multicolor/media/plugin.png" width="76" alt="Media Canvas"/></a><br/><sub>Media Canvas</sub></td>
    <td align="center"><a href="icons/multicolor/media/tile.png"><img src="icons/multicolor/media/tile.png" width="76" alt="Canvas Tile"/></a><br/><sub>Canvas Tile</sub></td>
  </tr>
</table>

#### Image Key

<table>
  <tr>
    <td align="center"><a href="icons/multicolor/image_key/plugin.png"><img src="icons/multicolor/image_key/plugin.png" width="76" alt="Image Key"/></a><br/><sub>Image Key</sub></td>
    <td align="center"><a href="icons/multicolor/image_key/image.png"><img src="icons/multicolor/image_key/image.png" width="76" alt="Image Key"/></a><br/><sub>Image Key</sub></td>
  </tr>
</table>

#### Audio Switcher

<table>
  <tr>
    <td align="center"><a href="icons/multicolor/audio/plugin.png"><img src="icons/multicolor/audio/plugin.png" width="76" alt="Audio Switcher"/></a><br/><sub>Audio Switcher</sub></td>
    <td align="center"><a href="icons/multicolor/audio/cycle.png"><img src="icons/multicolor/audio/cycle.png" width="76" alt="Cycle Outputs"/></a><br/><sub>Cycle Outputs</sub></td>
    <td align="center"><a href="icons/multicolor/audio/input.png"><img src="icons/multicolor/audio/input.png" width="76" alt="Select Microphone"/></a><br/><sub>Select Microphone</sub></td>
    <td align="center"><a href="icons/multicolor/audio/lock.png"><img src="icons/multicolor/audio/lock.png" width="76" alt="Microphone Lock"/></a><br/><sub>Microphone Lock</sub></td>
    <td align="center"><a href="icons/multicolor/audio/output.png"><img src="icons/multicolor/audio/output.png" width="76" alt="Select Output"/></a><br/><sub>Select Output</sub></td>
    <td align="center"><a href="icons/multicolor/audio/profile.png"><img src="icons/multicolor/audio/profile.png" width="76" alt="Audio Profile"/></a><br/><sub>Audio Profile</sub></td>
    <td align="center"><a href="icons/multicolor/audio/status.png"><img src="icons/multicolor/audio/status.png" width="76" alt="Audio Status"/></a><br/><sub>Audio Status</sub></td>
  </tr>
  <tr>
    <td align="center"><a href="icons/multicolor/audio/toggle.png"><img src="icons/multicolor/audio/toggle.png" width="76" alt="Headphones ↔ Speakers"/></a><br/><sub>Headphones ↔ Speakers</sub></td>
  </tr>
</table>

#### AI Usage Monitor

<table>
  <tr>
    <td align="center"><a href="icons/multicolor/ai_usage/plugin.png"><img src="icons/multicolor/ai_usage/plugin.png" width="76" alt="AI Usage Monitor"/></a><br/><sub>AI Usage Monitor</sub></td>
    <td align="center"><a href="icons/multicolor/ai_usage/countdown.png"><img src="icons/multicolor/ai_usage/countdown.png" width="76" alt="Codex Reset Countdown"/></a><br/><sub>Codex Reset Countdown</sub></td>
    <td align="center"><a href="icons/multicolor/ai_usage/dual.png"><img src="icons/multicolor/ai_usage/dual.png" width="76" alt="Codex Dual Limits"/></a><br/><sub>Codex Dual Limits</sub></td>
    <td align="center"><a href="icons/multicolor/ai_usage/overview.png"><img src="icons/multicolor/ai_usage/overview.png" width="76" alt="Codex Usage Overview"/></a><br/><sub>Codex Usage Overview</sub></td>
    <td align="center"><a href="icons/multicolor/ai_usage/single.png"><img src="icons/multicolor/ai_usage/single.png" width="76" alt="Codex Single Limit"/></a><br/><sub>Codex Single Limit</sub></td>
  </tr>
</table>

#### Spotify Now Playing

<table>
  <tr>
    <td align="center"><a href="icons/multicolor/spotify/plugin.png"><img src="icons/multicolor/spotify/plugin.png" width="76" alt="Spotify Now Playing"/></a><br/><sub>Spotify Now Playing</sub></td>
    <td align="center"><a href="icons/multicolor/spotify/track.png"><img src="icons/multicolor/spotify/track.png" width="76" alt="Now Playing"/></a><br/><sub>Now Playing</sub></td>
  </tr>
</table>

#### RGB Controller

<table>
  <tr>
    <td align="center"><a href="icons/multicolor/rgb/plugin.png"><img src="icons/multicolor/rgb/plugin.png" width="76" alt="RGB Controller"/></a><br/><sub>RGB Controller</sub></td>
    <td align="center"><a href="icons/multicolor/rgb/brightness.png"><img src="icons/multicolor/rgb/brightness.png" width="76" alt="RGB Brightness"/></a><br/><sub>RGB Brightness</sub></td>
    <td align="center"><a href="icons/multicolor/rgb/effect.png"><img src="icons/multicolor/rgb/effect.png" width="76" alt="RGB Effect"/></a><br/><sub>RGB Effect</sub></td>
    <td align="center"><a href="icons/multicolor/rgb/preset.png"><img src="icons/multicolor/rgb/preset.png" width="76" alt="RGB Color"/></a><br/><sub>RGB Color</sub></td>
    <td align="center"><a href="icons/multicolor/rgb/toggle.png"><img src="icons/multicolor/rgb/toggle.png" width="76" alt="RGB Power"/></a><br/><sub>RGB Power</sub></td>
  </tr>
</table>

</details>

## Demos

These examples use frames rendered by the plugins in isolation. The values shown for services are sample data. The previews show the LCD layout and motion for comparison.

<div align="center">

<table>
  <tr>
    <td align="center"><a href="forreadme/demos/weather/current-motion.gif"><img src="forreadme/demos/weather/current-motion.gif" width="105" alt="Weather"/></a><br/><sub>Weather</sub></td>
    <td align="center"><a href="forreadme/demos/battery/device-motion.gif"><img src="forreadme/demos/battery/device-motion.gif" width="105" alt="Battery Monitor"/></a><br/><sub>Battery Monitor</sub></td>
    <td align="center"><a href="forreadme/demos/system/metric-motion.gif"><img src="forreadme/demos/system/metric-motion.gif" width="105" alt="System Monitor"/></a><br/><sub>System Monitor</sub></td>
    <td align="center"><a href="forreadme/demos/activity/control-motion.gif"><img src="forreadme/demos/activity/control-motion.gif" width="105" alt="Activity Tracker"/></a><br/><sub>Activity Tracker</sub></td>
    <td align="center"><a href="forreadme/demos/calendar/today-motion.gif"><img src="forreadme/demos/calendar/today-motion.gif" width="105" alt="Calendar"/></a><br/><sub>Calendar</sub></td>
    <td align="center"><a href="forreadme/demos/github/graph-motion.gif"><img src="forreadme/demos/github/graph-motion.gif" width="105" alt="GitHub Contributions"/></a><br/><sub>GitHub Contributions</sub></td>
  </tr>
  <tr>
    <td align="center"><a href="forreadme/demos/media/tile-motion.gif"><img src="forreadme/demos/media/tile-motion.gif" width="105" alt="Media Canvas"/></a><br/><sub>Media Canvas</sub></td>
    <td align="center"><a href="forreadme/demos/image_key/image-motion.gif"><img src="forreadme/demos/image_key/image-motion.gif" width="105" alt="Image Key"/></a><br/><sub>Image Key</sub></td>
    <td align="center"><a href="forreadme/demos/audio/selectInput-motion.gif"><img src="forreadme/demos/audio/selectInput-motion.gif" width="105" alt="Audio Switcher"/></a><br/><sub>Audio Switcher</sub></td>
    <td align="center"><a href="forreadme/demos/ai_usage/dual-full.png"><img src="forreadme/demos/ai_usage/dual-full.png" width="105" alt="AI Usage Monitor"/></a><br/><sub>AI Usage Monitor</sub></td>
    <td align="center"><a href="forreadme/demos/spotify/track-motion.gif"><img src="forreadme/demos/spotify/track-motion.gif" width="105" alt="Spotify Now Playing"/></a><br/><sub>Spotify Now Playing</sub></td>
    <td align="center"><a href="forreadme/demos/rgb/preset-motion.gif"><img src="forreadme/demos/rgb/preset-motion.gif" width="105" alt="RGB Controller"/></a><br/><sub>RGB Controller</sub></td>
  </tr>
</table>

</div>

[See every action and appearance combination](forreadme/demos/README.md)

### Calendar and key appearance

Calendar Today displays the event and reminder counts. **Show title** changes the heading, **Show decoration** changes the icon, and **Icon motion** sets the animation. The example keeps the same calendar data in every cell.

<table>
  <tr>
    <td align="center"><a href="forreadme/demos/calendar/today-motion.gif"><img src="forreadme/demos/calendar/today-motion.gif" width="102" alt="Title and decor"/></a><br/><sub>Title and decor</sub></td>
    <td align="center"><a href="forreadme/demos/calendar/today-no-title.png"><img src="forreadme/demos/calendar/today-no-title.png" width="102" alt="No title"/></a><br/><sub>No title</sub></td>
    <td align="center"><a href="forreadme/demos/calendar/today-no-decoration.png"><img src="forreadme/demos/calendar/today-no-decoration.png" width="102" alt="No decor"/></a><br/><sub>No decor</sub></td>
    <td align="center"><a href="forreadme/demos/calendar/today-plain.png"><img src="forreadme/demos/calendar/today-plain.png" width="102" alt="Title and decor off"/></a><br/><sub>Title and decor off</sub></td>
    <td align="center"><a href="forreadme/demos/calendar/today-motion-off.png"><img src="forreadme/demos/calendar/today-motion-off.png" width="102" alt="Motion off"/></a><br/><sub>Motion off</sub></td>
  </tr>
</table>

### One GIF across fifteen keys

Media Canvas uses five columns and three rows. Before media is selected, the numbered guide shows the position of each tile. The inspector requires all fifteen positions when **Wait for all 15 positions** is enabled.

<div align="center">

<a href="forreadme/demos/15-key-setup.png"><img src="forreadme/demos/15-key-setup.png" width="686" alt="Numbered canvas layout with fifteen positions"/></a>

</div>

The table contains all fifteen cropped animations in LCD order. Each cell opens its own GIF. The files play independently in the browser.

<table>
  <tr>
    <td align="center"><a href="forreadme/demos/pig-tiles/01.gif"><img src="forreadme/demos/pig-tiles/01.gif" width="108" alt="Tile 01"/></a><br/><sub>01</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/02.gif"><img src="forreadme/demos/pig-tiles/02.gif" width="108" alt="Tile 02"/></a><br/><sub>02</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/03.gif"><img src="forreadme/demos/pig-tiles/03.gif" width="108" alt="Tile 03"/></a><br/><sub>03</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/04.gif"><img src="forreadme/demos/pig-tiles/04.gif" width="108" alt="Tile 04"/></a><br/><sub>04</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/05.gif"><img src="forreadme/demos/pig-tiles/05.gif" width="108" alt="Tile 05"/></a><br/><sub>05</sub></td>
  </tr>
  <tr>
    <td align="center"><a href="forreadme/demos/pig-tiles/06.gif"><img src="forreadme/demos/pig-tiles/06.gif" width="108" alt="Tile 06"/></a><br/><sub>06</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/07.gif"><img src="forreadme/demos/pig-tiles/07.gif" width="108" alt="Tile 07"/></a><br/><sub>07</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/08.gif"><img src="forreadme/demos/pig-tiles/08.gif" width="108" alt="Tile 08"/></a><br/><sub>08</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/09.gif"><img src="forreadme/demos/pig-tiles/09.gif" width="108" alt="Tile 09"/></a><br/><sub>09</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/10.gif"><img src="forreadme/demos/pig-tiles/10.gif" width="108" alt="Tile 10"/></a><br/><sub>10</sub></td>
  </tr>
  <tr>
    <td align="center"><a href="forreadme/demos/pig-tiles/11.gif"><img src="forreadme/demos/pig-tiles/11.gif" width="108" alt="Tile 11"/></a><br/><sub>11</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/12.gif"><img src="forreadme/demos/pig-tiles/12.gif" width="108" alt="Tile 12"/></a><br/><sub>12</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/13.gif"><img src="forreadme/demos/pig-tiles/13.gif" width="108" alt="Tile 13"/></a><br/><sub>13</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/14.gif"><img src="forreadme/demos/pig-tiles/14.gif" width="108" alt="Tile 14"/></a><br/><sub>14</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/15.gif"><img src="forreadme/demos/pig-tiles/15.gif" width="108" alt="Tile 15"/></a><br/><sub>15</sub></td>
  </tr>
</table>

The result below combines one received frame from every tile into a single animation. The gaps represent the spacing between LCD keys.

<div align="center">

<a href="forreadme/demos/15-key-pig.gif"><img src="forreadme/demos/15-key-pig.gif" width="686" alt="Running pig animation across fifteen spaced LCD keys"/></a>

</div>

### One GIF on one key

Image Key fits the same GIF into the centre key, with fourteen black neighbours. Fit keeps the full picture and Fill crops the edges as needed.

<div align="center">

<a href="forreadme/demos/single-key-pig.gif"><img src="forreadme/demos/single-key-pig.gif" width="686" alt="Running pig on the middle key with fourteen blank keys"/></a>

</div>

[Original GIF used in both demos](forreadme/pig-running-pig.gif)

## Installation

### System requirements

- A Mac with **Apple Silicon**, **macOS 14 or later** and **FIFINE Control Deck 2.10 or later** is required for the complete suite.
- The project targets **FIFINE AmpliGame D6 Pro**. Media Canvas uses its 5 × 3 key layout and RGB Controller uses its RGB hardware.
- Building from source requires Xcode Command Line Tools with Swift 5.9 or later and Python 3.9 or later. The ZIP packages contain the built plugins.

### Installation from GitHub Releases

1. Download the required ZIP and its `.zip.sha256` file from [GitHub Releases](https://github.com/TheAndreyZakharov/StreamDock-FIFINE-D6PRO-macOS-Plugins/releases), under **Assets**.
   - Complete suite — `AllPlugins-Development-macOS-arm64.zip`.
   - Individual plugin — `<folder>-macOS-arm64.zip`, for example `calendar-macOS-arm64.zip`. The folder names are listed in the plugin table.
2. Place both downloads in the same directory. Run `shasum -a 256 -c calendar-macOS-arm64.zip.sha256` in that directory, substituting the selected checksum filename. A matching checksum prints `OK`.
3. Quit FIFINE Control Deck. Extract the ZIP and open the plugin directory in Finder with **Go → Go to Folder** (⇧⌘G).

```text
~/Library/Application Support/HotSpot/StreamDock/plugins/
```

4. Copy the desired `.sdPlugin` directories into that folder. For an update, keep a backup of the previous bundle outside the plugin directory and retain the original name of the new bundle.
5. Start FIFINE Control Deck. The installed actions appear in the action list and can be assigned to keys.

The development packages use local ad hoc signatures and are distributed without Apple notarization. If macOS requires approval, the normal **Privacy & Security** flow applies to a trusted, verified package.

### Installation from source

The following commands clone the repository and build and install the full suite.

```bash
git clone https://github.com/TheAndreyZakharov/StreamDock-FIFINE-D6PRO-macOS-Plugins.git
cd StreamDock-FIFINE-D6PRO-macOS-Plugins
bash scripts/install.sh all
```

For a single plugin, the folder name from the table is passed in place of `all`. For example, the command below installs Calendar.

```bash
bash scripts/install.sh calendar
```

The installer validates each bundle and keeps a dated backup when replacing an existing installation. FIFINE Control Deck requires a restart after installation or an update.

## Setup

### Connection and data sources

| Plugin | Setup or permission |
| --- | --- |
| **Weather** | A city or coordinates are selected per key. Weather data comes from Open-Meteo. |
| **Calendar** | Calendar and Reminders access are granted separately in macOS. Source calendars and reminder lists can be selected per key. |
| **GitHub Contributions** | Connect opens the secure token dialog. The token is stored in macOS Keychain. |
| **AI Usage Monitor** | Codex limits are read through a local Codex App Server session. |
| **Spotify Now Playing** | Spotify for macOS and the corresponding Automation permission are required for live track details. |
| **RGB Controller** | The deck must be in PC control mode. The RGB plugin is experimental. |

### Appearance and motion

**General** contains the controls specific to an action. **Appearance** contains the palette, colors, scale, title, decoration and motion, where supported. **Advanced** switches the language of the inspector controls between English and Russian.

The standard key artwork measures 126 × 126 px. Motion can be disabled, set to Slow or Adaptive, or increased through the faster modes in Appearance. Motion rates are render targets. Reduce Motion, Low Power Mode and thermal conditions can limit decorative updates.

#### LCD updates while Control Deck is hidden

If animations stutter or key images refresh less often while FIFINE Control Deck is hidden, App Nap can be disabled for that app. App Nap is a macOS power saving feature that can slow down timers in apps without visible windows. [Apple’s App Nap documentation](https://developer.apple.com/library/archive/documentation/Performance/Conceptual/power_efficiency_guidelines_osx/AppNap.html)

To apply the setting, run the command in Terminal, then quit and reopen FIFINE Control Deck.

```bash
defaults write -app "fifine Control Deck" NSAppSleepDisabled -bool YES
```

To restore the default behaviour, run `defaults delete -app "fifine Control Deck" NSAppSleepDisabled` and restart Control Deck again.

### Setting up the media examples

1. For a wall, assign **Canvas Tile** to all fifteen keys on one page. Use one **Canvas ID** and keep the rows and columns set to **Auto**. The numbered setup guide shows the orientation.
2. In **General**, select an image, GIF or video on one of the tiles. All tiles use a shared playback position. Fit, Fill, Stretch, zoom and compensation for physical gaps are available in the canvas controls.
3. For one key, assign **Image Key** to the desired position and select the file under **General**. Fit and Fill are configured separately for each key.

[Detailed Media Canvas setup](plugins/media/) · [Image Key setup](plugins/image_key/) · [Key art instructions](icons/key-art/)

## Build, package and remove

The commands below build and validate the full suite, create release archives and checksums, and remove one installed plugin.

```bash
bash scripts/build.sh all
python3 scripts/validate.py all
bash scripts/package.sh all
(cd dist && shasum -a 256 -c SHA256SUMS.txt)
bash scripts/uninstall.sh calendar
```

Archives are written to `dist/`. The uninstall command moves the selected bundle to the Trash and preserves saved data and credentials.

## License

The source is distributed under the [Apache License 2.0](LICENSE).

## Commit rules

Every commit must use `TheAndreyZakharov <andrey.connections@gmail.com>` as the sole author and committer. Co-authors, `Co-authored-by` trailers and AI attribution are excluded. The owner’s signing key is used for each commit and its signature is verified before pushing.

Every completed fix, feature, documentation change, configuration change and refactor requires a commit with a clear English subject. Each completed commit is pushed to the tracked remote branch and the push is verified.

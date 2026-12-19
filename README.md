<div align="center">

<img src="forreadme/fifine-logo.png" alt="FIFINE logo" width="300"/>

# StreamDock FIFINE D6PRO macOS Plugins

**Plugins for FIFINE Control Deck on macOS**

**Twelve plugins and seven palettes for the FIFINE AmpliGame D6 Pro**

[![Русский](https://img.shields.io/badge/README_Language-Русский-blue)](README_RU.md)
[![English](https://img.shields.io/badge/README_Language-English-brightgreen)](README.md)

<img src="forreadme/FIFINE-ampligame-D6-stream-controller-black-right-side-view-2.png" alt="FIFINE AmpliGame D6 Pro" width="350"/>

</div>

This repository contains twelve independent plugins for FIFINE Control Deck on macOS. They display live information on the LCD keys, switch audio devices, play local media and control the RGB ring on the AmpliGame D6 Pro. Each plugin is installed as a separate `.sdPlugin` bundle.

The project includes animated and static covers for native folders, pages and application shortcuts. The galleries below show the original files and the examples show how individual keys and the full deck look in use.

FIFINE Control Deck is a separate app required to use the D6. Download the macOS version from the [FIFINE Software Ecosystem](https://fifinemicrophone.com/pages/fifine-software-ecosystem-own-your-sound) or the [D6 software download and troubleshooting page](https://help.fifinedesign.com/en/articles/13242882-fifine-d6-software-download-trouble-shooting).

## Plugins

| # | Plugin | Description | Folder |
| ---: | --- | --- | --- |
| 1 | **Weather** | Current conditions, forecasts, selectable metrics and a carousel. | `weather` |
| 2 | **Battery Monitor** | Charge levels for the Mac and supported devices, with overview and carousel modes. | `battery` |
| 3 | **System Monitor** | CPU, GPU, memory, storage, temperature, power and network readings. | `system` |
| 4 | **Activity Tracker** | Active time, time by application, goals, a weekly graph and tracking controls. | `activity` |
| 5 | **Calendar** | Today and tomorrow, the next event, reminders and an overview from macOS. | `calendar` |
| 6 | **GitHub Contributions** | Contribution counts, daily heatmaps and streaks. | `github` |
| 7 | **Media Canvas** | One image, GIF or video across up to 15 keys, with a shared playlist and playback controls. | `media` |
| 8 | **Image Key** | An image or animation on one LCD key, with Fit and Fill modes. | `image_key` |
| 9 | **Audio Switcher** | Input and output selection, output cycling, audio profiles and microphone lock. | `audio` |
| 10 | **AI Usage Monitor** | Codex usage across the short and weekly windows, with reset countdowns. | `ai_usage` |
| 11 | **Spotify Now Playing** | Desktop Spotify track information, album artwork and three display layouts. | `spotify` |
| 12 | **RGB Controller** | D6 Pro ring power, colors, brightness and effects. | `rgb` |

## Installation

### System requirements

- A Mac with **Apple Silicon**, **macOS 14 or later** and **FIFINE Control Deck 2.10 or later** is required for the complete suite.
- The project targets **FIFINE AmpliGame D6 Pro**. Media Canvas uses its 5 × 3 key layout and RGB Controller uses its RGB hardware.
- Building from source requires Xcode Command Line Tools with Swift 5.9 or later and Python 3.9 or later. The ZIP packages contain the built plugins.
- If connection is unstable, first connect directly to the Mac. FIFINE recommends a direct USB 3.0 port and avoiding extensions, hubs and docks during troubleshooting. If a hub is needed, UGREEN CM615 has been confirmed working in this setup. See the [FIFINE troubleshooting guide](https://help.fifinedesign.com/en/articles/13242882-fifine-d6-software-download-trouble-shooting).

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
| **GitHub Contributions** | Connect opens a secure field for a personal access token. A token without scopes is enough for public contributions; `read:user` is optional for private contribution counts. The token is stored in macOS Keychain. |
| **AI Usage Monitor** | Codex limits are read through a local Codex App Server session. |
| **Spotify Now Playing** | Spotify for macOS and the corresponding Automation permission are required for live track details. |
| **RGB Controller** | With RGB lighting on, double-press the physical RGB button to switch to plugin control. The RGB plugin is experimental. |

### FIFINE Control Deck in the macOS Dock

While Control Deck is running, its icon remains in the Dock. This setup uses `fifine_mask.png` in place of the default app icon. Changing the icon is a local macOS customization; the plugin installers do not modify the FIFINE app.

### Appearance and motion

**General** contains the controls specific to an action. **Appearance** contains the palette, colors, scale, title, decoration and motion, where supported. **Advanced** switches the language of the inspector controls between English and Russian.

The standard key artwork measures 126 × 126 px. Motion can be disabled, set to Slow or Adaptive, or increased through the faster modes in Appearance. Motion rates are render targets. Reduce Motion, Low Power Mode and thermal conditions can limit decorative updates.

#### LCD updates while Control Deck is hidden

If animations stutter or key images refresh less often while FIFINE Control Deck is hidden, App Nap can be disabled for that app. App Nap is a macOS power saving feature that can slow down timers in apps without visible windows.

To apply the setting, run the command in Terminal, then quit and reopen FIFINE Control Deck.

```bash
defaults write -app "fifine Control Deck" NSAppSleepDisabled -bool YES
```

To restore the default behaviour, run `defaults delete -app "fifine Control Deck" NSAppSleepDisabled` and restart Control Deck again.

### Setting up the media examples

1. For a wall, assign **Canvas Tile** to all fifteen keys on one page. Use one **Canvas ID** and keep the rows and columns set to **Auto**. The numbered setup guide shows the orientation.
2. In **General**, select an image, GIF or video on one of the tiles. All tiles use a shared playback position. Fit, Fill, Stretch, zoom and compensation for physical gaps are available in the canvas controls.
3. For one key, assign **Image Key** to the desired position and select the file under **General**. Fit and Fill are configured separately for each key.

## Build, package and remove

The first command builds and validates all plugins, creates the complete release bundle and verifies its checksums. The last command removes one installed plugin.

```bash
bash scripts/prepare-release.sh
(cd dist/release-ready && shasum -a 256 -c SHA256SUMS.txt)
bash scripts/uninstall.sh calendar
```

The release-ready folder contains the full development suite, twelve individual plugin ZIPs, per-archive `.sha256` files and a `SHA256SUMS.txt` index. The folder is generated under `dist/`, which is excluded from Git. The uninstall command moves the selected bundle to the Trash and preserves saved data and credentials.


### Applying covers to built-in keys

After assigning a built-in action in FIFINE Control Deck, right-click its key icon, choose **Upload Local File** and select its local PNG or GIF.

## Plugin demonstrations

The examples show the LCD renderer output with demonstration data. Each key has its own image. The animated examples show movement in the renderer. Device refresh rates depend on Control Deck and the hardware.

The appearance tables compare title, decoration and motion. With decoration off, its motion settings give the same image. The display tables show the modes that change the face of a key.

### Weather

<p><strong>Weather Metric: All weather readings</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/metric-metric-humidity-multicolor.png)<br>Humidity | ![](forreadme/modes/weather/metric-metric-feels-multicolor.png)<br>Feels like | ![](forreadme/modes/weather/metric-metric-wind-multicolor.png)<br>Wind speed | ![](forreadme/modes/weather/metric-metric-gust-multicolor.png)<br>Wind gusts | ![](forreadme/modes/weather/metric-metric-pressure-multicolor.png)<br>Sea-level pressure |
| ![](forreadme/modes/weather/metric-metric-rain-multicolor.png)<br>Precipitation | ![](forreadme/modes/weather/metric-metric-rainChance-multicolor.png)<br>Daily rain chance | ![](forreadme/modes/weather/metric-metric-cloud-multicolor.png)<br>Cloud cover | ![](forreadme/modes/weather/metric-metric-visibility-multicolor.png)<br>Visibility | ![](forreadme/modes/weather/metric-metric-dew-multicolor.png)<br>Dew point |
| ![](forreadme/modes/weather/metric-metric-uv-multicolor.png)<br>UV index | ![](forreadme/modes/weather/metric-metric-temperature-multicolor.png)<br>Temperature | ![](forreadme/modes/weather/metric-metric-direction-multicolor.png)<br>Wind direction | ![](forreadme/modes/weather/metric-metric-daylight-multicolor.png)<br>Day / night | ![](forreadme/modes/weather/metric-metric-condition-multicolor.png)<br>Condition |
| ![](forreadme/modes/weather/metric-metric-high-multicolor.png)<br>High | ![](forreadme/modes/weather/metric-metric-low-multicolor.png)<br>Low | ![](forreadme/modes/weather/metric-metric-sunrise-multicolor.png)<br>Sunrise | ![](forreadme/modes/weather/metric-metric-sunset-multicolor.png)<br>Sunset | ![](forreadme/modes/weather/metric-metric-sun-multicolor.png)<br>Daylight |
| ![](forreadme/modes/weather/metric-metric-precip-multicolor.png)<br>Precipitation | ![](forreadme/modes/weather/metric-metric-snow-multicolor.png)<br>Snowfall | ![](forreadme/modes/weather/metric-metric-windMax-multicolor.png)<br>Peak wind | ![](forreadme/modes/weather/metric-metric-hourlyTemp-multicolor.png)<br>Hourly temp | ![](forreadme/modes/weather/metric-metric-hourlyChance-multicolor.png)<br>Hourly chance |
| ![](forreadme/modes/weather/metric-metric-nextRain-multicolor.png)<br>Next rain | ![](forreadme/modes/weather/metric-metric-euAQI-multicolor.png)<br>European AQI | ![](forreadme/modes/weather/metric-metric-usAQI-multicolor.png)<br>US AQI | ![](forreadme/modes/weather/metric-metric-pm2-multicolor.png)<br>PM2.5 | ![](forreadme/modes/weather/metric-metric-pm10-multicolor.png)<br>PM10 |
| ![](forreadme/modes/weather/metric-metric-co-multicolor.png)<br>Carbon monoxide | ![](forreadme/modes/weather/metric-metric-no2-multicolor.png)<br>Nitrogen dioxide | ![](forreadme/modes/weather/metric-metric-so2-multicolor.png)<br>Sulphur dioxide | ![](forreadme/modes/weather/metric-metric-ozone-multicolor.png)<br>Ozone | ![](forreadme/modes/weather/metric-metric-grass-multicolor.png)<br>Grass pollen |

<p><strong>Forecast: Seven forecast days</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/forecast-day-0-multicolor.png)<br>Today | ![](forreadme/modes/weather/forecast-day-1-multicolor.png)<br>Tomorrow | ![](forreadme/modes/weather/forecast-day-2-multicolor.png)<br>Day 3 | ![](forreadme/modes/weather/forecast-day-3-multicolor.png)<br>Day 4 | ![](forreadme/modes/weather/forecast-day-4-multicolor.png)<br>Day 5 |
| ![](forreadme/modes/weather/forecast-day-5-multicolor.png)<br>Day 6 | ![](forreadme/modes/weather/forecast-day-6-multicolor.png)<br>Day 7 |  |  |  |

<p><strong>Current Weather: Temperature units</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/current-unit-celsius-multicolor.png)<br>Celsius | ![](forreadme/modes/weather/current-unit-celsius-multicolor.gif)<br>Celsius · GIF | ![](forreadme/modes/weather/current-unit-fahrenheit-multicolor.png)<br>Fahrenheit | ![](forreadme/modes/weather/current-unit-fahrenheit-multicolor.gif)<br>Fahrenheit · GIF |

<p><strong>Weather Carousel: Carousel views</strong></p>

|  |  |  |  |  |
| :---: | :---: | :---: | :---: | :---: |
| ![](forreadme/modes/weather/carousel-face-0-multicolor.png)<br>Current weather | ![](forreadme/modes/weather/carousel-face-0-multicolor.gif)<br>Current weather · GIF | ![](forreadme/modes/weather/carousel-face-1-multicolor.png)<br>Weather metric | ![](forreadme/modes/weather/carousel-face-1-multicolor.gif)<br>Weather metric · GIF |  |
| ![](forreadme/modes/weather/carousel-face-2-multicolor.png)<br>Forecast | ![](forreadme/modes/weather/carousel-face-2-multicolor.gif)<br>Forecast · GIF | ![](forreadme/modes/weather/carousel-face-3-multicolor.png)<br>Weather overview | ![](forreadme/modes/weather/carousel-face-3-multicolor.gif)<br>Weather overview · GIF |  |

<p><strong>Current Weather: Animated weather conditions</strong></p>

|  |  |  |  |  |
| :---: | :---: | :---: | :---: | :---: |
| ![](forreadme/modes/weather/condition-0-1-multicolor.png)<br>Clear | ![](forreadme/modes/weather/condition-0-1-multicolor.gif)<br>Clear · GIF | ![](forreadme/modes/weather/condition-0-0-multicolor.png)<br>Clear night | ![](forreadme/modes/weather/condition-0-0-multicolor.gif)<br>Clear night · GIF |  |
| ![](forreadme/modes/weather/condition-2-1-multicolor.png)<br>Partly cloudy | ![](forreadme/modes/weather/condition-2-1-multicolor.gif)<br>Partly cloudy · GIF | ![](forreadme/modes/weather/condition-3-1-multicolor.png)<br>Overcast | ![](forreadme/modes/weather/condition-3-1-multicolor.gif)<br>Overcast · GIF |  |
| ![](forreadme/modes/weather/condition-45-1-multicolor.png)<br>Fog | ![](forreadme/modes/weather/condition-45-1-multicolor.gif)<br>Fog · GIF | ![](forreadme/modes/weather/condition-51-1-multicolor.png)<br>Drizzle | ![](forreadme/modes/weather/condition-51-1-multicolor.gif)<br>Drizzle · GIF |  |
| ![](forreadme/modes/weather/condition-61-1-multicolor.png)<br>Rain | ![](forreadme/modes/weather/condition-61-1-multicolor.gif)<br>Rain · GIF | ![](forreadme/modes/weather/condition-65-1-multicolor.png)<br>Heavy rain | ![](forreadme/modes/weather/condition-65-1-multicolor.gif)<br>Heavy rain · GIF |  |
| ![](forreadme/modes/weather/condition-71-1-multicolor.png)<br>Snow | ![](forreadme/modes/weather/condition-71-1-multicolor.gif)<br>Snow · GIF | ![](forreadme/modes/weather/condition-95-1-multicolor.png)<br>Thunderstorm | ![](forreadme/modes/weather/condition-95-1-multicolor.gif)<br>Thunderstorm · GIF |  |
| ![](forreadme/modes/weather/condition-2-0-multicolor.png)<br>Partly cloudy at night | ![](forreadme/modes/weather/condition-2-0-multicolor.gif)<br>Partly cloudy at night · GIF | ![](forreadme/modes/weather/condition-66-1-multicolor.png)<br>Freezing rain | ![](forreadme/modes/weather/condition-66-1-multicolor.gif)<br>Freezing rain · GIF |  |
| ![](forreadme/modes/weather/condition-75-1-multicolor.png)<br>Heavy snow | ![](forreadme/modes/weather/condition-75-1-multicolor.gif)<br>Heavy snow · GIF | ![](forreadme/modes/weather/condition-96-1-multicolor.png)<br>Hail | ![](forreadme/modes/weather/condition-96-1-multicolor.gif)<br>Hail · GIF |  |
| ![](forreadme/modes/weather/condition-80-1-multicolor.png)<br>Showers | ![](forreadme/modes/weather/condition-80-1-multicolor.gif)<br>Showers · GIF | ![](forreadme/modes/weather/condition--1-1-multicolor.png)<br>Unknown conditions | ![](forreadme/modes/weather/condition--1-1-multicolor.gif)<br>Unknown conditions · GIF |  |

<p><strong>Current Weather: Built-in themes</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/weather/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/weather/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/weather/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/weather/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/weather/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/weather/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/weather/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/weather/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/weather/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>All seven key palettes</strong></p>

<p><strong>Current Weather</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/palette-current-multicolor.png)<br>Multicolor | ![](forreadme/modes/weather/palette-current-lilac.png)<br>Lilac | ![](forreadme/modes/weather/palette-current-blue.png)<br>Blue | ![](forreadme/modes/weather/palette-current-pink.png)<br>Pink |
| ![](forreadme/modes/weather/palette-current-red.png)<br>Red | ![](forreadme/modes/weather/palette-current-green.png)<br>Green | ![](forreadme/modes/weather/palette-current-white.png)<br>White |  |

<p><strong>Weather Metric</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/palette-metric-multicolor.png)<br>Multicolor | ![](forreadme/modes/weather/palette-metric-lilac.png)<br>Lilac | ![](forreadme/modes/weather/palette-metric-blue.png)<br>Blue | ![](forreadme/modes/weather/palette-metric-pink.png)<br>Pink |
| ![](forreadme/modes/weather/palette-metric-red.png)<br>Red | ![](forreadme/modes/weather/palette-metric-green.png)<br>Green | ![](forreadme/modes/weather/palette-metric-white.png)<br>White |  |

<p><strong>Forecast</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/palette-forecast-multicolor.png)<br>Multicolor | ![](forreadme/modes/weather/palette-forecast-lilac.png)<br>Lilac | ![](forreadme/modes/weather/palette-forecast-blue.png)<br>Blue | ![](forreadme/modes/weather/palette-forecast-pink.png)<br>Pink |
| ![](forreadme/modes/weather/palette-forecast-red.png)<br>Red | ![](forreadme/modes/weather/palette-forecast-green.png)<br>Green | ![](forreadme/modes/weather/palette-forecast-white.png)<br>White |  |

<p><strong>Weather Overview</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/palette-overview-multicolor.png)<br>Multicolor | ![](forreadme/modes/weather/palette-overview-lilac.png)<br>Lilac | ![](forreadme/modes/weather/palette-overview-blue.png)<br>Blue | ![](forreadme/modes/weather/palette-overview-pink.png)<br>Pink |
| ![](forreadme/modes/weather/palette-overview-red.png)<br>Red | ![](forreadme/modes/weather/palette-overview-green.png)<br>Green | ![](forreadme/modes/weather/palette-overview-white.png)<br>White |  |

<p><strong>Weather Carousel</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/palette-carousel-multicolor.png)<br>Multicolor | ![](forreadme/modes/weather/palette-carousel-lilac.png)<br>Lilac | ![](forreadme/modes/weather/palette-carousel-blue.png)<br>Blue | ![](forreadme/modes/weather/palette-carousel-pink.png)<br>Pink |
| ![](forreadme/modes/weather/palette-carousel-red.png)<br>Red | ![](forreadme/modes/weather/palette-carousel-green.png)<br>Green | ![](forreadme/modes/weather/palette-carousel-white.png)<br>White |  |

<p><strong>Title, decoration and motion</strong></p>

<p><strong>Current Weather</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/weather/current-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/weather/current-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/weather/current-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/weather/current-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/weather/current-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/weather/current-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/weather/current-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Weather Metric</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/weather/metric-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/weather/metric-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/weather/metric-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/weather/metric-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/weather/metric-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/weather/metric-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/weather/metric-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Forecast</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/weather/forecast-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/weather/forecast-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/weather/forecast-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/weather/forecast-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/weather/forecast-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/weather/forecast-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/weather/forecast-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Weather Overview</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/weather/overview-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/weather/overview-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/weather/overview-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/weather/overview-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/weather/overview-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/weather/overview-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/weather/overview-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Weather Carousel</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/weather/carousel-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/weather/carousel-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/weather/carousel-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/weather/carousel-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/weather/carousel-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/weather/carousel-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/weather/carousel-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

### Battery Monitor

<p><strong>Battery Overview: Overview layouts</strong></p>

<p><strong>Animation and percentages</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-animated-multicolor.png)<br>Multicolor | ![](forreadme/modes/battery/overview-overviewLayout-animated-multicolor.gif)<br>GIF | ![](forreadme/modes/battery/overview-overviewLayout-animated-lilac.png)<br>Lilac | ![](forreadme/modes/battery/overview-overviewLayout-animated-blue.png)<br>Blue |
| ![](forreadme/modes/battery/overview-overviewLayout-animated-pink.png)<br>Pink | ![](forreadme/modes/battery/overview-overviewLayout-animated-red.png)<br>Red | ![](forreadme/modes/battery/overview-overviewLayout-animated-green.png)<br>Green | ![](forreadme/modes/battery/overview-overviewLayout-animated-white.png)<br>White |

<p><strong>Dual rings</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-rings-multicolor.png)<br>Multicolor | ![](forreadme/modes/battery/overview-overviewLayout-rings-lilac.png)<br>Lilac | ![](forreadme/modes/battery/overview-overviewLayout-rings-blue.png)<br>Blue | ![](forreadme/modes/battery/overview-overviewLayout-rings-pink.png)<br>Pink |
| ![](forreadme/modes/battery/overview-overviewLayout-rings-red.png)<br>Red | ![](forreadme/modes/battery/overview-overviewLayout-rings-green.png)<br>Green | ![](forreadme/modes/battery/overview-overviewLayout-rings-white.png)<br>White |  |

<p><strong>Horizontal bars</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-bars-multicolor.png)<br>Multicolor | ![](forreadme/modes/battery/overview-overviewLayout-bars-lilac.png)<br>Lilac | ![](forreadme/modes/battery/overview-overviewLayout-bars-blue.png)<br>Blue | ![](forreadme/modes/battery/overview-overviewLayout-bars-pink.png)<br>Pink |
| ![](forreadme/modes/battery/overview-overviewLayout-bars-red.png)<br>Red | ![](forreadme/modes/battery/overview-overviewLayout-bars-green.png)<br>Green | ![](forreadme/modes/battery/overview-overviewLayout-bars-white.png)<br>White |  |

<p><strong>Concentric rings</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-concentric-multicolor.png)<br>Multicolor | ![](forreadme/modes/battery/overview-overviewLayout-concentric-lilac.png)<br>Lilac | ![](forreadme/modes/battery/overview-overviewLayout-concentric-blue.png)<br>Blue | ![](forreadme/modes/battery/overview-overviewLayout-concentric-pink.png)<br>Pink |
| ![](forreadme/modes/battery/overview-overviewLayout-concentric-red.png)<br>Red | ![](forreadme/modes/battery/overview-overviewLayout-concentric-green.png)<br>Green | ![](forreadme/modes/battery/overview-overviewLayout-concentric-white.png)<br>White |  |

<p><strong>Nested semicircles</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-semicircles-multicolor.png)<br>Multicolor | ![](forreadme/modes/battery/overview-overviewLayout-semicircles-lilac.png)<br>Lilac | ![](forreadme/modes/battery/overview-overviewLayout-semicircles-blue.png)<br>Blue | ![](forreadme/modes/battery/overview-overviewLayout-semicircles-pink.png)<br>Pink |
| ![](forreadme/modes/battery/overview-overviewLayout-semicircles-red.png)<br>Red | ![](forreadme/modes/battery/overview-overviewLayout-semicircles-green.png)<br>Green | ![](forreadme/modes/battery/overview-overviewLayout-semicircles-white.png)<br>White |  |

<p><strong>Battery Overview: Animation and percentages by device count</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-animated-1-multicolor.png)<br>1 device | ![](forreadme/modes/battery/overview-animated-2-multicolor.png)<br>2 devices | ![](forreadme/modes/battery/overview-animated-3-multicolor.png)<br>3 devices | ![](forreadme/modes/battery/overview-animated-4-multicolor.png)<br>4 devices |

<p><strong>Battery Overview: Dual rings by device count</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-rings-1-multicolor.png)<br>1 device | ![](forreadme/modes/battery/overview-rings-2-multicolor.png)<br>2 devices | ![](forreadme/modes/battery/overview-rings-3-multicolor.png)<br>3 devices | ![](forreadme/modes/battery/overview-rings-4-multicolor.png)<br>4 devices |

<p><strong>Battery Overview: Horizontal bars by device count</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-bars-1-multicolor.png)<br>1 device | ![](forreadme/modes/battery/overview-bars-2-multicolor.png)<br>2 devices | ![](forreadme/modes/battery/overview-bars-3-multicolor.png)<br>3 devices | ![](forreadme/modes/battery/overview-bars-4-multicolor.png)<br>4 devices |

<p><strong>Battery Overview: Concentric rings by device count</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-concentric-1-multicolor.png)<br>1 device | ![](forreadme/modes/battery/overview-concentric-2-multicolor.png)<br>2 devices | ![](forreadme/modes/battery/overview-concentric-3-multicolor.png)<br>3 devices | ![](forreadme/modes/battery/overview-concentric-4-multicolor.png)<br>4 devices |

<p><strong>Battery Overview: Nested semicircles by device count</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-semicircles-1-multicolor.png)<br>1 device | ![](forreadme/modes/battery/overview-semicircles-2-multicolor.png)<br>2 devices | ![](forreadme/modes/battery/overview-semicircles-3-multicolor.png)<br>3 devices | ![](forreadme/modes/battery/overview-semicircles-4-multicolor.png)<br>4 devices |

<p><strong>Battery Device: Device types</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/device-laptop-multicolor.png)<br>Laptop | ![](forreadme/modes/battery/device-buds-multicolor.png)<br>Headphones | ![](forreadme/modes/battery/device-mouse-multicolor.png)<br>Mouse | ![](forreadme/modes/battery/device-keys-multicolor.png)<br>Keyboard |

<p><strong>Battery Device: Device states</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/device-state-online-multicolor.png)<br>Online | ![](forreadme/modes/battery/device-state-charging-multicolor.png)<br>Charging | ![](forreadme/modes/battery/device-state-empty-multicolor.png)<br>Empty | ![](forreadme/modes/battery/device-state-offline-multicolor.png)<br>Offline |

<p><strong>Battery Overview: Animation and percentages · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-animated-no-title-multicolor.png)<br>No title | ![](forreadme/modes/battery/overview-overviewLayout-animated-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/battery/overview-overviewLayout-animated-neither-multicolor.png)<br>Neither |

<p><strong>Battery Overview: Dual rings · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-rings-no-title-multicolor.png)<br>No title | ![](forreadme/modes/battery/overview-overviewLayout-rings-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/battery/overview-overviewLayout-rings-neither-multicolor.png)<br>Neither |

<p><strong>Battery Overview: Horizontal bars · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-bars-no-title-multicolor.png)<br>No title | ![](forreadme/modes/battery/overview-overviewLayout-bars-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/battery/overview-overviewLayout-bars-neither-multicolor.png)<br>Neither |

<p><strong>Battery Overview: Concentric rings · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-concentric-no-title-multicolor.png)<br>No title | ![](forreadme/modes/battery/overview-overviewLayout-concentric-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/battery/overview-overviewLayout-concentric-neither-multicolor.png)<br>Neither |

<p><strong>Battery Overview: Nested semicircles · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-semicircles-no-title-multicolor.png)<br>No title | ![](forreadme/modes/battery/overview-overviewLayout-semicircles-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/battery/overview-overviewLayout-semicircles-neither-multicolor.png)<br>Neither |

<p><strong>Battery Overview: Built-in themes</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/battery/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/battery/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/battery/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/battery/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/battery/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/battery/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/battery/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/battery/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/battery/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>All seven key palettes</strong></p>

<p><strong>Battery Device</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/palette-device-multicolor.png)<br>Multicolor | ![](forreadme/modes/battery/palette-device-lilac.png)<br>Lilac | ![](forreadme/modes/battery/palette-device-blue.png)<br>Blue | ![](forreadme/modes/battery/palette-device-pink.png)<br>Pink |
| ![](forreadme/modes/battery/palette-device-red.png)<br>Red | ![](forreadme/modes/battery/palette-device-green.png)<br>Green | ![](forreadme/modes/battery/palette-device-white.png)<br>White |  |

<p><strong>Battery Carousel</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/palette-carousel-multicolor.png)<br>Multicolor | ![](forreadme/modes/battery/palette-carousel-lilac.png)<br>Lilac | ![](forreadme/modes/battery/palette-carousel-blue.png)<br>Blue | ![](forreadme/modes/battery/palette-carousel-pink.png)<br>Pink |
| ![](forreadme/modes/battery/palette-carousel-red.png)<br>Red | ![](forreadme/modes/battery/palette-carousel-green.png)<br>Green | ![](forreadme/modes/battery/palette-carousel-white.png)<br>White |  |

<p><strong>Battery Overview</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/palette-overview-multicolor.png)<br>Multicolor | ![](forreadme/modes/battery/palette-overview-lilac.png)<br>Lilac | ![](forreadme/modes/battery/palette-overview-blue.png)<br>Blue | ![](forreadme/modes/battery/palette-overview-pink.png)<br>Pink |
| ![](forreadme/modes/battery/palette-overview-red.png)<br>Red | ![](forreadme/modes/battery/palette-overview-green.png)<br>Green | ![](forreadme/modes/battery/palette-overview-white.png)<br>White |  |

<p><strong>Title, decoration and motion</strong></p>

<p><strong>Battery Device</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/battery/device-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/battery/device-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/battery/device-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/battery/device-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/battery/device-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/battery/device-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/battery/device-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Battery Carousel</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/battery/carousel-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/battery/carousel-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/battery/carousel-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/battery/carousel-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/battery/carousel-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/battery/carousel-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/battery/carousel-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Battery Overview</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/battery/overview-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/battery/overview-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/battery/overview-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/battery/overview-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/battery/overview-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/battery/overview-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/battery/overview-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

### System Monitor

<p><strong>System Metric: All system readings</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/system/metric-metric-cpu-multicolor.png)<br>CPU usage | ![](forreadme/modes/system/metric-metric-ram-multicolor.png)<br>RAM usage | ![](forreadme/modes/system/metric-metric-ramUsed-multicolor.png)<br>RAM used (GiB) | ![](forreadme/modes/system/metric-metric-diskFree-multicolor.png)<br>Disk free (GiB) | ![](forreadme/modes/system/metric-metric-diskUsed-multicolor.png)<br>Disk used |
| ![](forreadme/modes/system/metric-metric-download-multicolor.png)<br>Download speed | ![](forreadme/modes/system/metric-metric-upload-multicolor.png)<br>Upload speed | ![](forreadme/modes/system/metric-metric-load-multicolor.png)<br>Load average | ![](forreadme/modes/system/metric-metric-uptime-multicolor.png)<br>Uptime (hours) | ![](forreadme/modes/system/metric-metric-userCPU-multicolor.png)<br>User CPU |
| ![](forreadme/modes/system/metric-metric-kernelCPU-multicolor.png)<br>Kernel CPU | ![](forreadme/modes/system/metric-metric-idleCPU-multicolor.png)<br>Idle CPU | ![](forreadme/modes/system/metric-metric-cores-multicolor.png)<br>Active cores | ![](forreadme/modes/system/metric-metric-gpu-multicolor.png)<br>GPU utilization (where available) | ![](forreadme/modes/system/metric-metric-cpuTemp-multicolor.png)<br>CPU temperature · average (°C, optional HID) |
| ![](forreadme/modes/system/metric-metric-cpuPeak-multicolor.png)<br>CPU temperature · hottest (°C, optional HID) | ![](forreadme/modes/system/metric-metric-gpuTemp-multicolor.png)<br>GPU temperature · average (°C, optional HID) | ![](forreadme/modes/system/metric-metric-gpuPeak-multicolor.png)<br>GPU temperature · hottest (°C, optional HID) | ![](forreadme/modes/system/metric-metric-ramActive-multicolor.png)<br>Active RAM (GiB) | ![](forreadme/modes/system/metric-metric-ramInactive-multicolor.png)<br>Inactive RAM (GiB) |
| ![](forreadme/modes/system/metric-metric-ramPurgeable-multicolor.png)<br>Purgeable RAM (GiB) | ![](forreadme/modes/system/metric-metric-ramAvailable-multicolor.png)<br>Estimated available RAM (GiB) | ![](forreadme/modes/system/metric-metric-ramFree-multicolor.png)<br>Free RAM (GiB) | ![](forreadme/modes/system/metric-metric-ramTotal-multicolor.png)<br>Total RAM (GiB) | ![](forreadme/modes/system/metric-metric-ramWired-multicolor.png)<br>Wired memory (GiB) |
| ![](forreadme/modes/system/metric-metric-compressed-multicolor.png)<br>Compressed memory (GiB) | ![](forreadme/modes/system/metric-metric-swap-multicolor.png)<br>Swap used (GiB) | ![](forreadme/modes/system/metric-metric-swapFree-multicolor.png)<br>Free swap (GiB) | ![](forreadme/modes/system/metric-metric-swapTotal-multicolor.png)<br>Total swap (GiB) | ![](forreadme/modes/system/metric-metric-diskOccupied-multicolor.png)<br>Disk used (GiB) |
| ![](forreadme/modes/system/metric-metric-charging-multicolor.png)<br>Battery charging | ![](forreadme/modes/system/metric-metric-diskTotal-multicolor.png)<br>Disk size (GiB) | ![](forreadme/modes/system/metric-metric-load5-multicolor.png)<br>Load average · 5 min | ![](forreadme/modes/system/metric-metric-load15-multicolor.png)<br>Load average · 15 min | ![](forreadme/modes/system/metric-metric-thermal-multicolor.png)<br>System thermal state |
| ![](forreadme/modes/system/metric-metric-lowPower-multicolor.png)<br>Low Power Mode | ![](forreadme/modes/system/metric-metric-charge-multicolor.png)<br>Battery level | ![](forreadme/modes/system/metric-metric-temperature-multicolor.png)<br>Battery temperature (°C) | ![](forreadme/modes/system/metric-metric-cycles-multicolor.png)<br>Battery cycles | ![](forreadme/modes/system/metric-metric-voltage-multicolor.png)<br>Battery voltage (V) |
| ![](forreadme/modes/system/metric-metric-current-multicolor.png)<br>Battery current (A) | ![](forreadme/modes/system/metric-metric-power-multicolor.png)<br>Battery power (±W) | ![](forreadme/modes/system/metric-metric-health-multicolor.png)<br>Estimated battery health |  |  |

<p><strong>Metric Graph: History graphs</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/system/graph-metric-cpu-multicolor.png)<br>CPU usage | ![](forreadme/modes/system/graph-metric-ram-multicolor.png)<br>RAM usage | ![](forreadme/modes/system/graph-metric-ramUsed-multicolor.png)<br>RAM used (GiB) | ![](forreadme/modes/system/graph-metric-diskFree-multicolor.png)<br>Disk free (GiB) | ![](forreadme/modes/system/graph-metric-diskUsed-multicolor.png)<br>Disk used |
| ![](forreadme/modes/system/graph-metric-download-multicolor.png)<br>Download speed | ![](forreadme/modes/system/graph-metric-upload-multicolor.png)<br>Upload speed | ![](forreadme/modes/system/graph-metric-load-multicolor.png)<br>Load average | ![](forreadme/modes/system/graph-metric-uptime-multicolor.png)<br>Uptime (hours) | ![](forreadme/modes/system/graph-metric-userCPU-multicolor.png)<br>User CPU |
| ![](forreadme/modes/system/graph-metric-kernelCPU-multicolor.png)<br>Kernel CPU | ![](forreadme/modes/system/graph-metric-idleCPU-multicolor.png)<br>Idle CPU | ![](forreadme/modes/system/graph-metric-cores-multicolor.png)<br>Active cores | ![](forreadme/modes/system/graph-metric-gpu-multicolor.png)<br>GPU utilization (where available) | ![](forreadme/modes/system/graph-metric-cpuTemp-multicolor.png)<br>CPU temperature · average (°C, optional HID) |
| ![](forreadme/modes/system/graph-metric-cpuPeak-multicolor.png)<br>CPU temperature · hottest (°C, optional HID) | ![](forreadme/modes/system/graph-metric-gpuTemp-multicolor.png)<br>GPU temperature · average (°C, optional HID) | ![](forreadme/modes/system/graph-metric-gpuPeak-multicolor.png)<br>GPU temperature · hottest (°C, optional HID) | ![](forreadme/modes/system/graph-metric-ramActive-multicolor.png)<br>Active RAM (GiB) | ![](forreadme/modes/system/graph-metric-ramInactive-multicolor.png)<br>Inactive RAM (GiB) |
| ![](forreadme/modes/system/graph-metric-ramPurgeable-multicolor.png)<br>Purgeable RAM (GiB) | ![](forreadme/modes/system/graph-metric-ramAvailable-multicolor.png)<br>Estimated available RAM (GiB) | ![](forreadme/modes/system/graph-metric-ramFree-multicolor.png)<br>Free RAM (GiB) | ![](forreadme/modes/system/graph-metric-ramTotal-multicolor.png)<br>Total RAM (GiB) | ![](forreadme/modes/system/graph-metric-ramWired-multicolor.png)<br>Wired memory (GiB) |
| ![](forreadme/modes/system/graph-metric-compressed-multicolor.png)<br>Compressed memory (GiB) | ![](forreadme/modes/system/graph-metric-swap-multicolor.png)<br>Swap used (GiB) | ![](forreadme/modes/system/graph-metric-swapFree-multicolor.png)<br>Free swap (GiB) | ![](forreadme/modes/system/graph-metric-swapTotal-multicolor.png)<br>Total swap (GiB) | ![](forreadme/modes/system/graph-metric-diskOccupied-multicolor.png)<br>Disk used (GiB) |
| ![](forreadme/modes/system/graph-metric-charging-multicolor.png)<br>Battery charging | ![](forreadme/modes/system/graph-metric-diskTotal-multicolor.png)<br>Disk size (GiB) | ![](forreadme/modes/system/graph-metric-load5-multicolor.png)<br>Load average · 5 min | ![](forreadme/modes/system/graph-metric-load15-multicolor.png)<br>Load average · 15 min | ![](forreadme/modes/system/graph-metric-thermal-multicolor.png)<br>System thermal state |
| ![](forreadme/modes/system/graph-metric-lowPower-multicolor.png)<br>Low Power Mode | ![](forreadme/modes/system/graph-metric-charge-multicolor.png)<br>Battery level | ![](forreadme/modes/system/graph-metric-temperature-multicolor.png)<br>Battery temperature (°C) | ![](forreadme/modes/system/graph-metric-cycles-multicolor.png)<br>Battery cycles | ![](forreadme/modes/system/graph-metric-voltage-multicolor.png)<br>Battery voltage (V) |
| ![](forreadme/modes/system/graph-metric-current-multicolor.png)<br>Battery current (A) | ![](forreadme/modes/system/graph-metric-power-multicolor.png)<br>Battery power (±W) | ![](forreadme/modes/system/graph-metric-health-multicolor.png)<br>Estimated battery health |  |  |

<p><strong>System Metric: Built-in themes</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/system/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/system/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/system/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/system/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/system/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/system/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/system/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/system/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/system/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/system/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>All seven key palettes</strong></p>

<p><strong>System Metric</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/system/palette-metric-multicolor.png)<br>Multicolor | ![](forreadme/modes/system/palette-metric-lilac.png)<br>Lilac | ![](forreadme/modes/system/palette-metric-blue.png)<br>Blue | ![](forreadme/modes/system/palette-metric-pink.png)<br>Pink |
| ![](forreadme/modes/system/palette-metric-red.png)<br>Red | ![](forreadme/modes/system/palette-metric-green.png)<br>Green | ![](forreadme/modes/system/palette-metric-white.png)<br>White |  |

<p><strong>System Overview</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/system/palette-overview-multicolor.png)<br>Multicolor | ![](forreadme/modes/system/palette-overview-lilac.png)<br>Lilac | ![](forreadme/modes/system/palette-overview-blue.png)<br>Blue | ![](forreadme/modes/system/palette-overview-pink.png)<br>Pink |
| ![](forreadme/modes/system/palette-overview-red.png)<br>Red | ![](forreadme/modes/system/palette-overview-green.png)<br>Green | ![](forreadme/modes/system/palette-overview-white.png)<br>White |  |

<p><strong>Metric Graph</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/system/palette-graph-multicolor.png)<br>Multicolor | ![](forreadme/modes/system/palette-graph-lilac.png)<br>Lilac | ![](forreadme/modes/system/palette-graph-blue.png)<br>Blue | ![](forreadme/modes/system/palette-graph-pink.png)<br>Pink |
| ![](forreadme/modes/system/palette-graph-red.png)<br>Red | ![](forreadme/modes/system/palette-graph-green.png)<br>Green | ![](forreadme/modes/system/palette-graph-white.png)<br>White |  |

<p><strong>Metric Carousel</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/system/palette-carousel-multicolor.png)<br>Multicolor | ![](forreadme/modes/system/palette-carousel-lilac.png)<br>Lilac | ![](forreadme/modes/system/palette-carousel-blue.png)<br>Blue | ![](forreadme/modes/system/palette-carousel-pink.png)<br>Pink |
| ![](forreadme/modes/system/palette-carousel-red.png)<br>Red | ![](forreadme/modes/system/palette-carousel-green.png)<br>Green | ![](forreadme/modes/system/palette-carousel-white.png)<br>White |  |

<p><strong>Title, decoration and motion</strong></p>

<p><strong>System Metric</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/system/metric-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/system/metric-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/system/metric-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/system/metric-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/system/metric-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/system/metric-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/system/metric-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>System Overview</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/system/overview-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/system/overview-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/system/overview-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/system/overview-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/system/overview-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/system/overview-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/system/overview-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Metric Graph</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/system/graph-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/system/graph-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/system/graph-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/system/graph-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/system/graph-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/system/graph-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/system/graph-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Metric Carousel</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/system/carousel-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/system/carousel-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/system/carousel-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/system/carousel-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/system/carousel-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/system/carousel-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/system/carousel-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

### Activity Tracker

<p><strong>Activity Time: Activity periods</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/time-period-today-multicolor.png)<br>Today | ![](forreadme/modes/activity/time-period-session-multicolor.png)<br>Current session | ![](forreadme/modes/activity/time-period-last7-multicolor.png)<br>Last 7 days | ![](forreadme/modes/activity/time-period-last30-multicolor.png)<br>Last 30 days | ![](forreadme/modes/activity/time-period-yesterday-multicolor.png)<br>Yesterday |
| ![](forreadme/modes/activity/time-period-week-multicolor.png)<br>This week | ![](forreadme/modes/activity/time-period-lastWeek-multicolor.png)<br>Last week | ![](forreadme/modes/activity/time-period-month-multicolor.png)<br>This month | ![](forreadme/modes/activity/time-period-lastMonth-multicolor.png)<br>Last month | ![](forreadme/modes/activity/time-period-year-multicolor.png)<br>This year |
| ![](forreadme/modes/activity/time-period-lifetime-multicolor.png)<br>Lifetime |  |  |  |  |

<p><strong>Application Time: Activity periods</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/application-period-today-multicolor.png)<br>Today | ![](forreadme/modes/activity/application-period-session-multicolor.png)<br>Current session | ![](forreadme/modes/activity/application-period-last7-multicolor.png)<br>Last 7 days | ![](forreadme/modes/activity/application-period-last30-multicolor.png)<br>Last 30 days | ![](forreadme/modes/activity/application-period-yesterday-multicolor.png)<br>Yesterday |
| ![](forreadme/modes/activity/application-period-week-multicolor.png)<br>This week | ![](forreadme/modes/activity/application-period-lastWeek-multicolor.png)<br>Last week | ![](forreadme/modes/activity/application-period-month-multicolor.png)<br>This month | ![](forreadme/modes/activity/application-period-lastMonth-multicolor.png)<br>Last month | ![](forreadme/modes/activity/application-period-year-multicolor.png)<br>This year |
| ![](forreadme/modes/activity/application-period-lifetime-multicolor.png)<br>Lifetime |  |  |  |  |

<p><strong>Activity Goal: Goal periods</strong></p>

<p><strong>Daily</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/goal-goalPeriod-today-multicolor.png)<br>Multicolor | ![](forreadme/modes/activity/goal-goalPeriod-today-lilac.png)<br>Lilac | ![](forreadme/modes/activity/goal-goalPeriod-today-blue.png)<br>Blue | ![](forreadme/modes/activity/goal-goalPeriod-today-pink.png)<br>Pink |
| ![](forreadme/modes/activity/goal-goalPeriod-today-red.png)<br>Red | ![](forreadme/modes/activity/goal-goalPeriod-today-green.png)<br>Green | ![](forreadme/modes/activity/goal-goalPeriod-today-white.png)<br>White |  |

<p><strong>Weekly</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/goal-goalPeriod-week-multicolor.png)<br>Multicolor | ![](forreadme/modes/activity/goal-goalPeriod-week-lilac.png)<br>Lilac | ![](forreadme/modes/activity/goal-goalPeriod-week-blue.png)<br>Blue | ![](forreadme/modes/activity/goal-goalPeriod-week-pink.png)<br>Pink |
| ![](forreadme/modes/activity/goal-goalPeriod-week-red.png)<br>Red | ![](forreadme/modes/activity/goal-goalPeriod-week-green.png)<br>Green | ![](forreadme/modes/activity/goal-goalPeriod-week-white.png)<br>White |  |

<p><strong>Activity Goal: Built-in themes</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/activity/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/activity/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/activity/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/activity/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/activity/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/activity/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/activity/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/activity/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/activity/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>All seven key palettes</strong></p>

<p><strong>Activity Time</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/palette-time-multicolor.png)<br>Multicolor | ![](forreadme/modes/activity/palette-time-lilac.png)<br>Lilac | ![](forreadme/modes/activity/palette-time-blue.png)<br>Blue | ![](forreadme/modes/activity/palette-time-pink.png)<br>Pink |
| ![](forreadme/modes/activity/palette-time-red.png)<br>Red | ![](forreadme/modes/activity/palette-time-green.png)<br>Green | ![](forreadme/modes/activity/palette-time-white.png)<br>White |  |

<p><strong>Application Time</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/palette-application-multicolor.png)<br>Multicolor | ![](forreadme/modes/activity/palette-application-lilac.png)<br>Lilac | ![](forreadme/modes/activity/palette-application-blue.png)<br>Blue | ![](forreadme/modes/activity/palette-application-pink.png)<br>Pink |
| ![](forreadme/modes/activity/palette-application-red.png)<br>Red | ![](forreadme/modes/activity/palette-application-green.png)<br>Green | ![](forreadme/modes/activity/palette-application-white.png)<br>White |  |

<p><strong>Activity Goal</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/palette-goal-multicolor.png)<br>Multicolor | ![](forreadme/modes/activity/palette-goal-lilac.png)<br>Lilac | ![](forreadme/modes/activity/palette-goal-blue.png)<br>Blue | ![](forreadme/modes/activity/palette-goal-pink.png)<br>Pink |
| ![](forreadme/modes/activity/palette-goal-red.png)<br>Red | ![](forreadme/modes/activity/palette-goal-green.png)<br>Green | ![](forreadme/modes/activity/palette-goal-white.png)<br>White |  |

<p><strong>Activity Graph</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/palette-graph-multicolor.png)<br>Multicolor | ![](forreadme/modes/activity/palette-graph-lilac.png)<br>Lilac | ![](forreadme/modes/activity/palette-graph-blue.png)<br>Blue | ![](forreadme/modes/activity/palette-graph-pink.png)<br>Pink |
| ![](forreadme/modes/activity/palette-graph-red.png)<br>Red | ![](forreadme/modes/activity/palette-graph-green.png)<br>Green | ![](forreadme/modes/activity/palette-graph-white.png)<br>White |  |

<p><strong>Activity Control</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/palette-control-multicolor.png)<br>Multicolor | ![](forreadme/modes/activity/palette-control-lilac.png)<br>Lilac | ![](forreadme/modes/activity/palette-control-blue.png)<br>Blue | ![](forreadme/modes/activity/palette-control-pink.png)<br>Pink |
| ![](forreadme/modes/activity/palette-control-red.png)<br>Red | ![](forreadme/modes/activity/palette-control-green.png)<br>Green | ![](forreadme/modes/activity/palette-control-white.png)<br>White |  |

<p><strong>Title, decoration and motion</strong></p>

<p><strong>Activity Time</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/activity/time-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/activity/time-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/activity/time-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/activity/time-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/activity/time-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/activity/time-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/activity/time-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Application Time</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/activity/application-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/activity/application-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/activity/application-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/activity/application-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/activity/application-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/activity/application-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/activity/application-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Activity Goal</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/activity/goal-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/activity/goal-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/activity/goal-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/activity/goal-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/activity/goal-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/activity/goal-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/activity/goal-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Activity Graph</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/activity/graph-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/activity/graph-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/activity/graph-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/activity/graph-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/activity/graph-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/activity/graph-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/activity/graph-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Activity Control</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/activity/control-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/activity/control-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/activity/control-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/activity/control-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/activity/control-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/activity/control-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/activity/control-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

### Calendar

<p><strong>Calendar Today: Today layouts</strong></p>

<p><strong>Large count</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-todayDisplay-count-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/today-todayDisplay-count-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/today-todayDisplay-count-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/today-todayDisplay-count-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/today-todayDisplay-count-pink.png)<br>Pink | ![](forreadme/modes/calendar/today-todayDisplay-count-red.png)<br>Red | ![](forreadme/modes/calendar/today-todayDisplay-count-green.png)<br>Green | ![](forreadme/modes/calendar/today-todayDisplay-count-white.png)<br>White |

<p><strong>Separate counts</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-todayDisplay-split-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/today-todayDisplay-split-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/today-todayDisplay-split-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/today-todayDisplay-split-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/today-todayDisplay-split-pink.png)<br>Pink | ![](forreadme/modes/calendar/today-todayDisplay-split-red.png)<br>Red | ![](forreadme/modes/calendar/today-todayDisplay-split-green.png)<br>Green | ![](forreadme/modes/calendar/today-todayDisplay-split-white.png)<br>White |

<p><strong>Completed task progress</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-todayDisplay-progress-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/today-todayDisplay-progress-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/today-todayDisplay-progress-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/today-todayDisplay-progress-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/today-todayDisplay-progress-pink.png)<br>Pink | ![](forreadme/modes/calendar/today-todayDisplay-progress-red.png)<br>Red | ![](forreadme/modes/calendar/today-todayDisplay-progress-green.png)<br>Green | ![](forreadme/modes/calendar/today-todayDisplay-progress-white.png)<br>White |

<p><strong>Calendar Today: Event counts</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-todayMode-remaining-multicolor.png)<br>Remaining | ![](forreadme/modes/calendar/today-todayMode-total-multicolor.png)<br>Total events | ![](forreadme/modes/calendar/today-todayMode-current-multicolor.png)<br>Current events | ![](forreadme/modes/calendar/today-todayMode-elapsed-multicolor.png)<br>Elapsed events |

<p><strong>Calendar Today: Event and reminder filters</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-content-both-multicolor.png)<br>Events and reminders | ![](forreadme/modes/calendar/today-content-events-multicolor.png)<br>Events only | ![](forreadme/modes/calendar/today-content-tasks-multicolor.png)<br>Reminders only |

<p><strong>Calendar Tomorrow: Event and reminder filters</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/tomorrow-content-both-multicolor.png)<br>Events and reminders | ![](forreadme/modes/calendar/tomorrow-content-events-multicolor.png)<br>Events only | ![](forreadme/modes/calendar/tomorrow-content-tasks-multicolor.png)<br>Reminders only |

<p><strong>Calendar Overview: Event and reminder filters</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-content-both-multicolor.png)<br>Events and reminders | ![](forreadme/modes/calendar/overview-content-events-multicolor.png)<br>Events only | ![](forreadme/modes/calendar/overview-content-tasks-multicolor.png)<br>Reminders only |

<p><strong>Calendar Tomorrow: Tomorrow layouts</strong></p>

<p><strong>Large count</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-pink.png)<br>Pink | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-red.png)<br>Red | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-green.png)<br>Green | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-white.png)<br>White |

<p><strong>Separate counts</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-pink.png)<br>Pink | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-red.png)<br>Red | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-green.png)<br>Green | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-white.png)<br>White |

<p><strong>First and last meeting times</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-pink.png)<br>Pink | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-red.png)<br>Red | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-green.png)<br>Green | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-white.png)<br>White |

<p><strong>Next Event: Next event layouts</strong></p>

<p><strong>Time and countdown</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/next-nextDisplay-both-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/next-nextDisplay-both-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/next-nextDisplay-both-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/next-nextDisplay-both-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/next-nextDisplay-both-pink.png)<br>Pink | ![](forreadme/modes/calendar/next-nextDisplay-both-red.png)<br>Red | ![](forreadme/modes/calendar/next-nextDisplay-both-green.png)<br>Green | ![](forreadme/modes/calendar/next-nextDisplay-both-white.png)<br>White |

<p><strong>Time only</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/next-nextDisplay-time-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/next-nextDisplay-time-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/next-nextDisplay-time-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/next-nextDisplay-time-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/next-nextDisplay-time-pink.png)<br>Pink | ![](forreadme/modes/calendar/next-nextDisplay-time-red.png)<br>Red | ![](forreadme/modes/calendar/next-nextDisplay-time-green.png)<br>Green | ![](forreadme/modes/calendar/next-nextDisplay-time-white.png)<br>White |

<p><strong>Countdown only</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/next-nextDisplay-countdown-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/next-nextDisplay-countdown-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/next-nextDisplay-countdown-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/next-nextDisplay-countdown-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/next-nextDisplay-countdown-pink.png)<br>Pink | ![](forreadme/modes/calendar/next-nextDisplay-countdown-red.png)<br>Red | ![](forreadme/modes/calendar/next-nextDisplay-countdown-green.png)<br>Green | ![](forreadme/modes/calendar/next-nextDisplay-countdown-white.png)<br>White |

<p><strong>Reminders Due: Reminder views</strong></p>

<p><strong>Due today</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-today-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/reminders-reminderMode-today-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/reminders-reminderMode-today-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/reminders-reminderMode-today-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/reminders-reminderMode-today-pink.png)<br>Pink | ![](forreadme/modes/calendar/reminders-reminderMode-today-red.png)<br>Red | ![](forreadme/modes/calendar/reminders-reminderMode-today-green.png)<br>Green | ![](forreadme/modes/calendar/reminders-reminderMode-today-white.png)<br>White |

<p><strong>Due tomorrow</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-pink.png)<br>Pink | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-red.png)<br>Red | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-green.png)<br>Green | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-white.png)<br>White |

<p><strong>All incomplete</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-all-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/reminders-reminderMode-all-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/reminders-reminderMode-all-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/reminders-reminderMode-all-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/reminders-reminderMode-all-pink.png)<br>Pink | ![](forreadme/modes/calendar/reminders-reminderMode-all-red.png)<br>Red | ![](forreadme/modes/calendar/reminders-reminderMode-all-green.png)<br>Green | ![](forreadme/modes/calendar/reminders-reminderMode-all-white.png)<br>White |

<p><strong>Completed today</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-completed-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/reminders-reminderMode-completed-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/reminders-reminderMode-completed-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/reminders-reminderMode-completed-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/reminders-reminderMode-completed-pink.png)<br>Pink | ![](forreadme/modes/calendar/reminders-reminderMode-completed-red.png)<br>Red | ![](forreadme/modes/calendar/reminders-reminderMode-completed-green.png)<br>Green | ![](forreadme/modes/calendar/reminders-reminderMode-completed-white.png)<br>White |

<p><strong>Overdue</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-overdue-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/reminders-reminderMode-overdue-pink.png)<br>Pink | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-red.png)<br>Red | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-green.png)<br>Green | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-white.png)<br>White |

<p><strong>Next deadline</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-next-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/reminders-reminderMode-next-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/reminders-reminderMode-next-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/reminders-reminderMode-next-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/reminders-reminderMode-next-pink.png)<br>Pink | ![](forreadme/modes/calendar/reminders-reminderMode-next-red.png)<br>Red | ![](forreadme/modes/calendar/reminders-reminderMode-next-green.png)<br>Green | ![](forreadme/modes/calendar/reminders-reminderMode-next-white.png)<br>White |

<p><strong>Calendar Overview: Overview layouts</strong></p>

<p><strong>Today and tomorrow</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-days-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/overview-overviewMode-days-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/overview-overviewMode-days-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/overview-overviewMode-days-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/overview-overviewMode-days-pink.png)<br>Pink | ![](forreadme/modes/calendar/overview-overviewMode-days-red.png)<br>Red | ![](forreadme/modes/calendar/overview-overviewMode-days-green.png)<br>Green | ![](forreadme/modes/calendar/overview-overviewMode-days-white.png)<br>White |

<p><strong>Micro Calendar</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-timeline-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/overview-overviewMode-timeline-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/overview-overviewMode-timeline-blue.png)<br>Blue | ![](forreadme/modes/calendar/overview-overviewMode-timeline-pink.png)<br>Pink |
| ![](forreadme/modes/calendar/overview-overviewMode-timeline-red.png)<br>Red | ![](forreadme/modes/calendar/overview-overviewMode-timeline-green.png)<br>Green | ![](forreadme/modes/calendar/overview-overviewMode-timeline-white.png)<br>White |  |

<p><strong>This week</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-week-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/overview-overviewMode-week-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/overview-overviewMode-week-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/overview-overviewMode-week-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/overview-overviewMode-week-pink.png)<br>Pink | ![](forreadme/modes/calendar/overview-overviewMode-week-red.png)<br>Red | ![](forreadme/modes/calendar/overview-overviewMode-week-green.png)<br>Green | ![](forreadme/modes/calendar/overview-overviewMode-week-white.png)<br>White |

<p><strong>Remaining this week</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-pink.png)<br>Pink | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-red.png)<br>Red | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-green.png)<br>Green | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-white.png)<br>White |

<p><strong>Next week</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-pink.png)<br>Pink | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-red.png)<br>Red | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-green.png)<br>Green | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-white.png)<br>White |

<p><strong>Next deadline</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-deadline-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/overview-overviewMode-deadline-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/overview-overviewMode-deadline-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/overview-overviewMode-deadline-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/overview-overviewMode-deadline-pink.png)<br>Pink | ![](forreadme/modes/calendar/overview-overviewMode-deadline-red.png)<br>Red | ![](forreadme/modes/calendar/overview-overviewMode-deadline-green.png)<br>Green | ![](forreadme/modes/calendar/overview-overviewMode-deadline-white.png)<br>White |

<p><strong>Selected date</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-custom-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/overview-overviewMode-custom-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/overview-overviewMode-custom-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/overview-overviewMode-custom-blue.png)<br>Blue |
| ![](forreadme/modes/calendar/overview-overviewMode-custom-pink.png)<br>Pink | ![](forreadme/modes/calendar/overview-overviewMode-custom-red.png)<br>Red | ![](forreadme/modes/calendar/overview-overviewMode-custom-green.png)<br>Green | ![](forreadme/modes/calendar/overview-overviewMode-custom-white.png)<br>White |

<p><strong>Calendar Overview: Micro Calendar ranges</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-timelineRange-today-multicolor.png)<br>Today | ![](forreadme/modes/calendar/overview-timelineRange-tomorrow-multicolor.png)<br>Tomorrow | ![](forreadme/modes/calendar/overview-timelineRange-twoDays-multicolor.png)<br>Today and tomorrow | ![](forreadme/modes/calendar/overview-timelineRange-week-multicolor.png)<br>Current calendar week |

<p><strong>Next Event: Additional display settings</strong></p>

|   |
|:-:|
| ![](forreadme/modes/calendar/private-title-multicolor.png)<br>Event title hidden |

<p><strong>Calendar Tomorrow: Additional display settings</strong></p>

|   |   |
|:-:|:-:|
| ![](forreadme/modes/calendar/first-time-multicolor.png)<br>First meeting time | ![](forreadme/modes/calendar/first-title-multicolor.png)<br>First meeting title |

<p><strong>Calendar Today: Additional display settings</strong></p>

|   |
|:-:|
| ![](forreadme/modes/calendar/completed-multicolor.png)<br>Completed tasks shown |

<p><strong>Calendar Overview: Additional display settings</strong></p>

|   |
|:-:|
| ![](forreadme/modes/calendar/source-colors-multicolor.png)<br>Calendar colors on the border |

<p><strong>Calendar Today: Large count · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-todayDisplay-count-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/today-todayDisplay-count-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/today-todayDisplay-count-neither-multicolor.png)<br>Neither |

<p><strong>Calendar Today: Separate counts · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-todayDisplay-split-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/today-todayDisplay-split-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/today-todayDisplay-split-neither-multicolor.png)<br>Neither |

<p><strong>Calendar Today: Completed task progress · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-todayDisplay-progress-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/today-todayDisplay-progress-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/today-todayDisplay-progress-neither-multicolor.png)<br>Neither |

<p><strong>Calendar Tomorrow: Large count · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-neither-multicolor.png)<br>Neither |

<p><strong>Calendar Tomorrow: Separate counts · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-neither-multicolor.png)<br>Neither |

<p><strong>Calendar Tomorrow: First and last meeting times · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-neither-multicolor.png)<br>Neither |

<p><strong>Next Event: Time and countdown · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/next-nextDisplay-both-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/next-nextDisplay-both-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/next-nextDisplay-both-neither-multicolor.png)<br>Neither |

<p><strong>Next Event: Time only · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/next-nextDisplay-time-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/next-nextDisplay-time-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/next-nextDisplay-time-neither-multicolor.png)<br>Neither |

<p><strong>Next Event: Countdown only · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/next-nextDisplay-countdown-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/next-nextDisplay-countdown-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/next-nextDisplay-countdown-neither-multicolor.png)<br>Neither |

<p><strong>Reminders Due: Due today · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-today-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/reminders-reminderMode-today-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/reminders-reminderMode-today-neither-multicolor.png)<br>Neither |

<p><strong>Reminders Due: Due tomorrow · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-neither-multicolor.png)<br>Neither |

<p><strong>Reminders Due: All incomplete · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-all-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/reminders-reminderMode-all-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/reminders-reminderMode-all-neither-multicolor.png)<br>Neither |

<p><strong>Reminders Due: Completed today · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-completed-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/reminders-reminderMode-completed-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/reminders-reminderMode-completed-neither-multicolor.png)<br>Neither |

<p><strong>Reminders Due: Overdue · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-overdue-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-neither-multicolor.png)<br>Neither |

<p><strong>Reminders Due: Next deadline · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-next-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/reminders-reminderMode-next-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/reminders-reminderMode-next-neither-multicolor.png)<br>Neither |

<p><strong>Calendar Overview: Today and tomorrow · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-days-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/overview-overviewMode-days-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/overview-overviewMode-days-neither-multicolor.png)<br>Neither |

<p><strong>Calendar Overview: Micro Calendar · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-timeline-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/overview-overviewMode-timeline-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/overview-overviewMode-timeline-neither-multicolor.png)<br>Neither |

<p><strong>Calendar Overview: This week · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-week-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/overview-overviewMode-week-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/overview-overviewMode-week-neither-multicolor.png)<br>Neither |

<p><strong>Calendar Overview: Remaining this week · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-neither-multicolor.png)<br>Neither |

<p><strong>Calendar Overview: Next week · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-neither-multicolor.png)<br>Neither |

<p><strong>Calendar Overview: Next deadline · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-deadline-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/overview-overviewMode-deadline-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/overview-overviewMode-deadline-neither-multicolor.png)<br>Neither |

<p><strong>Calendar Overview: Selected date · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-custom-no-title-multicolor.png)<br>No title | ![](forreadme/modes/calendar/overview-overviewMode-custom-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/calendar/overview-overviewMode-custom-neither-multicolor.png)<br>Neither |

<p><strong>Calendar Today: Built-in themes</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/calendar/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/calendar/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/calendar/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/calendar/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/calendar/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/calendar/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/calendar/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/calendar/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/calendar/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>All seven key palettes</strong></p>

<p><strong>Calendar Today</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/palette-today-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/palette-today-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/palette-today-blue.png)<br>Blue | ![](forreadme/modes/calendar/palette-today-pink.png)<br>Pink |
| ![](forreadme/modes/calendar/palette-today-red.png)<br>Red | ![](forreadme/modes/calendar/palette-today-green.png)<br>Green | ![](forreadme/modes/calendar/palette-today-white.png)<br>White |  |

<p><strong>Calendar Tomorrow</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/palette-tomorrow-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/palette-tomorrow-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/palette-tomorrow-blue.png)<br>Blue | ![](forreadme/modes/calendar/palette-tomorrow-pink.png)<br>Pink |
| ![](forreadme/modes/calendar/palette-tomorrow-red.png)<br>Red | ![](forreadme/modes/calendar/palette-tomorrow-green.png)<br>Green | ![](forreadme/modes/calendar/palette-tomorrow-white.png)<br>White |  |

<p><strong>Next Event</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/palette-next-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/palette-next-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/palette-next-blue.png)<br>Blue | ![](forreadme/modes/calendar/palette-next-pink.png)<br>Pink |
| ![](forreadme/modes/calendar/palette-next-red.png)<br>Red | ![](forreadme/modes/calendar/palette-next-green.png)<br>Green | ![](forreadme/modes/calendar/palette-next-white.png)<br>White |  |

<p><strong>Reminders Due</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/palette-reminders-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/palette-reminders-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/palette-reminders-blue.png)<br>Blue | ![](forreadme/modes/calendar/palette-reminders-pink.png)<br>Pink |
| ![](forreadme/modes/calendar/palette-reminders-red.png)<br>Red | ![](forreadme/modes/calendar/palette-reminders-green.png)<br>Green | ![](forreadme/modes/calendar/palette-reminders-white.png)<br>White |  |

<p><strong>Calendar Overview</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/palette-overview-multicolor.png)<br>Multicolor | ![](forreadme/modes/calendar/palette-overview-lilac.png)<br>Lilac | ![](forreadme/modes/calendar/palette-overview-blue.png)<br>Blue | ![](forreadme/modes/calendar/palette-overview-pink.png)<br>Pink |
| ![](forreadme/modes/calendar/palette-overview-red.png)<br>Red | ![](forreadme/modes/calendar/palette-overview-green.png)<br>Green | ![](forreadme/modes/calendar/palette-overview-white.png)<br>White |  |

<p><strong>Title, decoration and motion</strong></p>

<p><strong>Calendar Today</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/calendar/today-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/calendar/today-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/calendar/today-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/calendar/today-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/calendar/today-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/calendar/today-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/calendar/today-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Calendar Tomorrow</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/calendar/tomorrow-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/calendar/tomorrow-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/calendar/tomorrow-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/calendar/tomorrow-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/calendar/tomorrow-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/calendar/tomorrow-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/calendar/tomorrow-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Next Event</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/calendar/next-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/calendar/next-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/calendar/next-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/calendar/next-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/calendar/next-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/calendar/next-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/calendar/next-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Reminders Due</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/calendar/reminders-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/calendar/reminders-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/calendar/reminders-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/calendar/reminders-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/calendar/reminders-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/calendar/reminders-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/calendar/reminders-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Calendar Overview</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/calendar/overview-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/calendar/overview-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/calendar/overview-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/calendar/overview-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/calendar/overview-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/calendar/overview-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/calendar/overview-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

### GitHub Contributions

<p><strong>Contribution Graph: Graph layouts</strong></p>

<p><strong>Grid only</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/graph-layout-grid-multicolor.png)<br>Multicolor | ![](forreadme/modes/github/graph-layout-grid-multicolor.gif)<br>GIF | ![](forreadme/modes/github/graph-layout-grid-lilac.png)<br>Lilac | ![](forreadme/modes/github/graph-layout-grid-blue.png)<br>Blue |
| ![](forreadme/modes/github/graph-layout-grid-pink.png)<br>Pink | ![](forreadme/modes/github/graph-layout-grid-red.png)<br>Red | ![](forreadme/modes/github/graph-layout-grid-green.png)<br>Green | ![](forreadme/modes/github/graph-layout-grid-white.png)<br>White |

<p><strong>Grid + total</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/graph-layout-overlay-multicolor.png)<br>Multicolor | ![](forreadme/modes/github/graph-layout-overlay-multicolor.gif)<br>GIF | ![](forreadme/modes/github/graph-layout-overlay-lilac.png)<br>Lilac | ![](forreadme/modes/github/graph-layout-overlay-blue.png)<br>Blue |
| ![](forreadme/modes/github/graph-layout-overlay-pink.png)<br>Pink | ![](forreadme/modes/github/graph-layout-overlay-red.png)<br>Red | ![](forreadme/modes/github/graph-layout-overlay-green.png)<br>Green | ![](forreadme/modes/github/graph-layout-overlay-white.png)<br>White |

<p><strong>GitHub mark + total</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/graph-layout-logo-multicolor.png)<br>Multicolor | ![](forreadme/modes/github/graph-layout-logo-multicolor.gif)<br>GIF | ![](forreadme/modes/github/graph-layout-logo-lilac.png)<br>Lilac | ![](forreadme/modes/github/graph-layout-logo-blue.png)<br>Blue |
| ![](forreadme/modes/github/graph-layout-logo-pink.png)<br>Pink | ![](forreadme/modes/github/graph-layout-logo-red.png)<br>Red | ![](forreadme/modes/github/graph-layout-logo-green.png)<br>Green | ![](forreadme/modes/github/graph-layout-logo-white.png)<br>White |

<p><strong>Contribution Count: Contribution periods</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/count-period-today-multicolor.png)<br>Today | ![](forreadme/modes/github/count-period-week-multicolor.png)<br>This week | ![](forreadme/modes/github/count-period-month-multicolor.png)<br>This month | ![](forreadme/modes/github/count-period-year-multicolor.png)<br>This year | ![](forreadme/modes/github/count-period-last365-multicolor.png)<br>Last 365 days |
| ![](forreadme/modes/github/count-period-yesterday-multicolor.png)<br>Yesterday | ![](forreadme/modes/github/count-period-last7-multicolor.png)<br>Last 7 days | ![](forreadme/modes/github/count-period-last30-multicolor.png)<br>Last 30 days | ![](forreadme/modes/github/count-period-lifetime-multicolor.png)<br>Lifetime |  |

<p><strong>Contribution Graph: Graph data sources</strong></p>

|   |   |
|:-:|:-:|
| ![](forreadme/modes/github/graph-source-all-multicolor.png)<br>All contributions | ![](forreadme/modes/github/graph-source-commits-multicolor.png)<br>Commits only · 7 weeks |

<p><strong>Contribution Graph: Graph range</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/graph-weeks-4-multicolor.png)<br>4 | ![](forreadme/modes/github/graph-weeks-7-multicolor.png)<br>7 | ![](forreadme/modes/github/graph-weeks-8-multicolor.png)<br>8 | ![](forreadme/modes/github/graph-weeks-12-multicolor.png)<br>12 |

<p><strong>Contribution Graph: Week alignment</strong></p>

|   |   |
|:-:|:-:|
| ![](forreadme/modes/github/week-monday-multicolor.png)<br>Week starts on Monday | ![](forreadme/modes/github/week-sunday-multicolor.png)<br>Week starts on Sunday |

<p><strong>Contribution Streak: Contribution streaks</strong></p>

|   |   |
|:-:|:-:|
| ![](forreadme/modes/github/streak-false-multicolor.png)<br>Current streak | ![](forreadme/modes/github/streak-true-multicolor.png)<br>Longest streak |

<p><strong>Contribution Graph: Grid only · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/github/graph-layout-grid-no-title-multicolor.png)<br>No title | ![](forreadme/modes/github/graph-layout-grid-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/github/graph-layout-grid-neither-multicolor.png)<br>Neither |

<p><strong>Contribution Graph: Grid + total · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/github/graph-layout-overlay-no-title-multicolor.png)<br>No title | ![](forreadme/modes/github/graph-layout-overlay-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/github/graph-layout-overlay-neither-multicolor.png)<br>Neither |

<p><strong>Contribution Graph: GitHub mark + total · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/github/graph-layout-logo-no-title-multicolor.png)<br>No title | ![](forreadme/modes/github/graph-layout-logo-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/github/graph-layout-logo-neither-multicolor.png)<br>Neither |

<p><strong>Contribution Graph: Built-in themes</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/github/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/github/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/github/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/github/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/github/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/github/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/github/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/github/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/github/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>All seven key palettes</strong></p>

<p><strong>Contribution Count</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/palette-count-multicolor.png)<br>Multicolor | ![](forreadme/modes/github/palette-count-lilac.png)<br>Lilac | ![](forreadme/modes/github/palette-count-blue.png)<br>Blue | ![](forreadme/modes/github/palette-count-pink.png)<br>Pink |
| ![](forreadme/modes/github/palette-count-red.png)<br>Red | ![](forreadme/modes/github/palette-count-green.png)<br>Green | ![](forreadme/modes/github/palette-count-white.png)<br>White |  |

<p><strong>Contribution Graph</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/palette-graph-multicolor.png)<br>Multicolor | ![](forreadme/modes/github/palette-graph-lilac.png)<br>Lilac | ![](forreadme/modes/github/palette-graph-blue.png)<br>Blue | ![](forreadme/modes/github/palette-graph-pink.png)<br>Pink |
| ![](forreadme/modes/github/palette-graph-red.png)<br>Red | ![](forreadme/modes/github/palette-graph-green.png)<br>Green | ![](forreadme/modes/github/palette-graph-white.png)<br>White |  |

<p><strong>Contribution Streak</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/palette-streak-multicolor.png)<br>Multicolor | ![](forreadme/modes/github/palette-streak-lilac.png)<br>Lilac | ![](forreadme/modes/github/palette-streak-blue.png)<br>Blue | ![](forreadme/modes/github/palette-streak-pink.png)<br>Pink |
| ![](forreadme/modes/github/palette-streak-red.png)<br>Red | ![](forreadme/modes/github/palette-streak-green.png)<br>Green | ![](forreadme/modes/github/palette-streak-white.png)<br>White |  |

<p><strong>GitHub Overview</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/palette-overview-multicolor.png)<br>Multicolor | ![](forreadme/modes/github/palette-overview-lilac.png)<br>Lilac | ![](forreadme/modes/github/palette-overview-blue.png)<br>Blue | ![](forreadme/modes/github/palette-overview-pink.png)<br>Pink |
| ![](forreadme/modes/github/palette-overview-red.png)<br>Red | ![](forreadme/modes/github/palette-overview-green.png)<br>Green | ![](forreadme/modes/github/palette-overview-white.png)<br>White |  |

<p><strong>Title, decoration and motion</strong></p>

<p><strong>Contribution Count</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/github/count-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/github/count-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/github/count-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/github/count-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/github/count-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/github/count-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/github/count-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Contribution Graph</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/github/graph-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/github/graph-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/github/graph-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/github/graph-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/github/graph-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/github/graph-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/github/graph-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Contribution Streak</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/github/streak-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/github/streak-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/github/streak-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/github/streak-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/github/streak-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/github/streak-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/github/streak-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>GitHub Overview</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/github/overview-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/github/overview-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/github/overview-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/github/overview-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/github/overview-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/github/overview-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/github/overview-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

### Media Canvas

<p><strong>All seven key palettes</strong></p>

<p><strong>Canvas Tile</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/media/palette-tile-multicolor.png)<br>Multicolor | ![](forreadme/modes/media/palette-tile-lilac.png)<br>Lilac | ![](forreadme/modes/media/palette-tile-blue.png)<br>Blue | ![](forreadme/modes/media/palette-tile-pink.png)<br>Pink |
| ![](forreadme/modes/media/palette-tile-red.png)<br>Red | ![](forreadme/modes/media/palette-tile-green.png)<br>Green | ![](forreadme/modes/media/palette-tile-white.png)<br>White |  |

<p><strong>Title, decoration and motion</strong></p>

<p><strong>Canvas Tile</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/media/tile-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/media/tile-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/media/tile-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/media/tile-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/media/tile-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/media/tile-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/media/tile-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

The numbered guide shows the fifteen positions. Fit, Fill and Stretch are demonstrated with the same source where applicable. Video is shown as a recorded sequence of frames from the tile renderer.

<table>
<tr>
<td><img src="forreadme/demos/15-key-setup.png" width="686" alt="15 positions"/><br/><sub>15 positions</sub></td>
</tr>
</table>

<table>
<tr>
<td><img src="forreadme/modes/media/photo-fit.png" width="350" alt="Photo · Fit · PNG"/><br/><sub>Photo · Fit · PNG</sub></td>
</tr>
<tr>
<td><img src="forreadme/modes/media/gif-fit.png" width="350" alt="GIF · Fit · PNG"/><br/><sub>GIF · Fit · PNG</sub></td>
<td><img src="forreadme/modes/media/gif-fit.gif" width="350" alt="GIF · Fit"/><br/><sub>GIF · Fit</sub></td>
</tr>
<tr>
<td><img src="forreadme/modes/media/gif-fill.png" width="350" alt="GIF · Fill · PNG"/><br/><sub>GIF · Fill · PNG</sub></td>
<td><img src="forreadme/modes/media/gif-fill.gif" width="350" alt="GIF · Fill"/><br/><sub>GIF · Fill</sub></td>
</tr>
<tr>
<td><img src="forreadme/modes/media/video-fill.png" width="350" alt="Video · Fill · PNG"/><br/><sub>Video · Fill · PNG</sub></td>
<td><img src="forreadme/modes/media/video-fill.gif" width="350" alt="Video · Fill"/><br/><sub>Video · Fill</sub></td>
</tr>
</table>

<p><strong>Stretch · synchronized frames across the whole deck</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/15-key-pig.gif" width="686" alt="Stretch"/><br/><sub>Stretch</sub></td>
</tr>
</table>

<table>
<tr>
<td><img src="forreadme/pig-running-pig.gif" width="245" alt="Source animation"/><br/><sub>Source animation</sub></td>
</tr>
</table>

### Image Key

Fit keeps the full image. Fill centres the crop and fills the square. In the deck preview only the centre key plays the animation.

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/demos/image_key/image-full.png)<br>Empty | ![](forreadme/modes/image_key/fit.png)<br>Fit · PNG | ![](forreadme/modes/image_key/fit.gif)<br>Fit · GIF | ![](forreadme/modes/image_key/fill.png)<br>Fill · PNG | ![](forreadme/modes/image_key/fill.gif)<br>Fill · GIF |

<table>
<tr>
<td><img src="forreadme/demos/single-key-pig.gif" width="686" alt="Fill"/><br/><sub>Fill</sub></td>
</tr>
</table>

|   |
|:-:|
| ![](forreadme/demos/image_key/image-motion.gif)<br>Centre tile · GIF |

### Audio Switcher

<p><strong>Cycle Outputs: Cycle targets</strong></p>

<p><strong>Output</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/cycleOutput-cycleKind-output-multicolor.png)<br>Multicolor | ![](forreadme/modes/audio/cycleOutput-cycleKind-output-lilac.png)<br>Lilac | ![](forreadme/modes/audio/cycleOutput-cycleKind-output-blue.png)<br>Blue | ![](forreadme/modes/audio/cycleOutput-cycleKind-output-pink.png)<br>Pink |
| ![](forreadme/modes/audio/cycleOutput-cycleKind-output-red.png)<br>Red | ![](forreadme/modes/audio/cycleOutput-cycleKind-output-green.png)<br>Green | ![](forreadme/modes/audio/cycleOutput-cycleKind-output-white.png)<br>White |  |

<p><strong>Microphone</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/cycleOutput-cycleKind-input-multicolor.png)<br>Multicolor | ![](forreadme/modes/audio/cycleOutput-cycleKind-input-lilac.png)<br>Lilac | ![](forreadme/modes/audio/cycleOutput-cycleKind-input-blue.png)<br>Blue | ![](forreadme/modes/audio/cycleOutput-cycleKind-input-pink.png)<br>Pink |
| ![](forreadme/modes/audio/cycleOutput-cycleKind-input-red.png)<br>Red | ![](forreadme/modes/audio/cycleOutput-cycleKind-input-green.png)<br>Green | ![](forreadme/modes/audio/cycleOutput-cycleKind-input-white.png)<br>White |  |

<p><strong>System sounds</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-multicolor.png)<br>Multicolor | ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-lilac.png)<br>Lilac | ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-blue.png)<br>Blue | ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-pink.png)<br>Pink |
| ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-red.png)<br>Red | ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-green.png)<br>Green | ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-white.png)<br>White |  |

<p><strong>Headphones ↔ Speakers: Device and profile states</strong></p>

|   |   |
|:-:|:-:|
| ![](forreadme/modes/audio/toggleOutput-configured-multicolor.png)<br>Output pair selected | ![](forreadme/modes/audio/toggleOutput-empty-multicolor.png)<br>No output pair |

<p><strong>Select Microphone: Device and profile states</strong></p>

|   |
|:-:|
| ![](forreadme/modes/audio/selectInput-choose-multicolor.png)<br>Choose an input |

<p><strong>Select Output: Device and profile states</strong></p>

|   |
|:-:|
| ![](forreadme/modes/audio/selectOutput-choose-multicolor.png)<br>Choose an output |

<p><strong>Audio Profile: Device and profile states</strong></p>

|   |
|:-:|
| ![](forreadme/modes/audio/profile-studio-multicolor.png)<br>Studio audio profile |

<p><strong>Microphone Lock: Device and profile states</strong></p>

|   |
|:-:|
| ![](forreadme/modes/audio/lockInput-mic-multicolor.png)<br>Microphone selected |

<p><strong>Cycle Outputs: Output · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/audio/cycleOutput-cycleKind-output-no-title-multicolor.png)<br>No title | ![](forreadme/modes/audio/cycleOutput-cycleKind-output-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/audio/cycleOutput-cycleKind-output-neither-multicolor.png)<br>Neither |

<p><strong>Cycle Outputs: Microphone · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/audio/cycleOutput-cycleKind-input-no-title-multicolor.png)<br>No title | ![](forreadme/modes/audio/cycleOutput-cycleKind-input-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/audio/cycleOutput-cycleKind-input-neither-multicolor.png)<br>Neither |

<p><strong>Cycle Outputs: System sounds · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-no-title-multicolor.png)<br>No title | ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-neither-multicolor.png)<br>Neither |

<p><strong>Select Microphone: Built-in themes</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/audio/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/audio/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/audio/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/audio/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/audio/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/audio/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/audio/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/audio/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/audio/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>Select Microphone: Icon motion settings</strong></p>

|  |  |  |  |  |
| :---: | :---: | :---: | :---: | :---: |
| ![](forreadme/modes/audio/example-motion-off-multicolor.png)<br>Off | ![](forreadme/modes/audio/example-motion-slow-multicolor.png)<br>Slow | ![](forreadme/modes/audio/example-motion-slow-multicolor.gif)<br>Slow · GIF | ![](forreadme/modes/audio/example-motion-auto-multicolor.png)<br>Adaptive | ![](forreadme/modes/audio/example-motion-auto-multicolor.gif)<br>Adaptive · GIF |
| ![](forreadme/modes/audio/example-motion-fluid-multicolor.png)<br>Smooth | ![](forreadme/modes/audio/example-motion-fluid-multicolor.gif)<br>Smooth · GIF | ![](forreadme/modes/audio/example-motion-adaptive30-multicolor.png)<br>Adaptive 30 Hz | ![](forreadme/modes/audio/example-motion-adaptive30-multicolor.gif)<br>Adaptive 30 Hz · GIF |  |
| ![](forreadme/modes/audio/example-motion-experimental60-multicolor.png)<br>Experimental 60 Hz | ![](forreadme/modes/audio/example-motion-experimental60-multicolor.gif)<br>Experimental 60 Hz · GIF |  |  |  |

<p><strong>All seven key palettes</strong></p>

<p><strong>Select Microphone</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/palette-selectInput-multicolor.png)<br>Multicolor | ![](forreadme/modes/audio/palette-selectInput-lilac.png)<br>Lilac | ![](forreadme/modes/audio/palette-selectInput-blue.png)<br>Blue | ![](forreadme/modes/audio/palette-selectInput-pink.png)<br>Pink |
| ![](forreadme/modes/audio/palette-selectInput-red.png)<br>Red | ![](forreadme/modes/audio/palette-selectInput-green.png)<br>Green | ![](forreadme/modes/audio/palette-selectInput-white.png)<br>White |  |

<p><strong>Select Output</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/palette-selectOutput-multicolor.png)<br>Multicolor | ![](forreadme/modes/audio/palette-selectOutput-lilac.png)<br>Lilac | ![](forreadme/modes/audio/palette-selectOutput-blue.png)<br>Blue | ![](forreadme/modes/audio/palette-selectOutput-pink.png)<br>Pink |
| ![](forreadme/modes/audio/palette-selectOutput-red.png)<br>Red | ![](forreadme/modes/audio/palette-selectOutput-green.png)<br>Green | ![](forreadme/modes/audio/palette-selectOutput-white.png)<br>White |  |

<p><strong>Cycle Outputs</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/palette-cycleOutput-multicolor.png)<br>Multicolor | ![](forreadme/modes/audio/palette-cycleOutput-lilac.png)<br>Lilac | ![](forreadme/modes/audio/palette-cycleOutput-blue.png)<br>Blue | ![](forreadme/modes/audio/palette-cycleOutput-pink.png)<br>Pink |
| ![](forreadme/modes/audio/palette-cycleOutput-red.png)<br>Red | ![](forreadme/modes/audio/palette-cycleOutput-green.png)<br>Green | ![](forreadme/modes/audio/palette-cycleOutput-white.png)<br>White |  |

<p><strong>Headphones ↔ Speakers</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/palette-toggleOutput-multicolor.png)<br>Multicolor | ![](forreadme/modes/audio/palette-toggleOutput-lilac.png)<br>Lilac | ![](forreadme/modes/audio/palette-toggleOutput-blue.png)<br>Blue | ![](forreadme/modes/audio/palette-toggleOutput-pink.png)<br>Pink |
| ![](forreadme/modes/audio/palette-toggleOutput-red.png)<br>Red | ![](forreadme/modes/audio/palette-toggleOutput-green.png)<br>Green | ![](forreadme/modes/audio/palette-toggleOutput-white.png)<br>White |  |

<p><strong>Audio Profile</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/palette-profile-multicolor.png)<br>Multicolor | ![](forreadme/modes/audio/palette-profile-lilac.png)<br>Lilac | ![](forreadme/modes/audio/palette-profile-blue.png)<br>Blue | ![](forreadme/modes/audio/palette-profile-pink.png)<br>Pink |
| ![](forreadme/modes/audio/palette-profile-red.png)<br>Red | ![](forreadme/modes/audio/palette-profile-green.png)<br>Green | ![](forreadme/modes/audio/palette-profile-white.png)<br>White |  |

<p><strong>Microphone Lock</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/palette-lockInput-multicolor.png)<br>Multicolor | ![](forreadme/modes/audio/palette-lockInput-lilac.png)<br>Lilac | ![](forreadme/modes/audio/palette-lockInput-blue.png)<br>Blue | ![](forreadme/modes/audio/palette-lockInput-pink.png)<br>Pink |
| ![](forreadme/modes/audio/palette-lockInput-red.png)<br>Red | ![](forreadme/modes/audio/palette-lockInput-green.png)<br>Green | ![](forreadme/modes/audio/palette-lockInput-white.png)<br>White |  |

<p><strong>Audio Status</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/palette-status-multicolor.png)<br>Multicolor | ![](forreadme/modes/audio/palette-status-lilac.png)<br>Lilac | ![](forreadme/modes/audio/palette-status-blue.png)<br>Blue | ![](forreadme/modes/audio/palette-status-pink.png)<br>Pink |
| ![](forreadme/modes/audio/palette-status-red.png)<br>Red | ![](forreadme/modes/audio/palette-status-green.png)<br>Green | ![](forreadme/modes/audio/palette-status-white.png)<br>White |  |

<p><strong>Title, decoration and motion</strong></p>

<p><strong>Select Microphone</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/audio/selectInput-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/audio/selectInput-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/audio/selectInput-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/audio/selectInput-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/audio/selectInput-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/audio/selectInput-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/audio/selectInput-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Select Output</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/audio/selectOutput-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/audio/selectOutput-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/audio/selectOutput-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/audio/selectOutput-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/audio/selectOutput-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/audio/selectOutput-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/audio/selectOutput-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Cycle Outputs</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/audio/cycleOutput-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/audio/cycleOutput-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/audio/cycleOutput-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/audio/cycleOutput-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/audio/cycleOutput-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/audio/cycleOutput-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/audio/cycleOutput-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Headphones ↔ Speakers</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/audio/toggleOutput-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/audio/toggleOutput-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/audio/toggleOutput-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/audio/toggleOutput-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/audio/toggleOutput-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/audio/toggleOutput-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/audio/toggleOutput-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Audio Profile</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/audio/profile-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/audio/profile-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/audio/profile-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/audio/profile-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/audio/profile-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/audio/profile-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/audio/profile-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Microphone Lock</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/audio/lockInput-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/audio/lockInput-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/audio/lockInput-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/audio/lockInput-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/audio/lockInput-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/audio/lockInput-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/audio/lockInput-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Audio Status</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/audio/status-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/audio/status-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/audio/status-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/audio/status-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/audio/status-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/audio/status-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/audio/status-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

### AI Usage Monitor

<p><strong>Codex Dual Limits: Layouts</strong></p>

<p><strong>Dual rings</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-rings-multicolor.png)<br>Multicolor | ![](forreadme/modes/ai_usage/dual-layout-rings-lilac.png)<br>Lilac | ![](forreadme/modes/ai_usage/dual-layout-rings-blue.png)<br>Blue | ![](forreadme/modes/ai_usage/dual-layout-rings-pink.png)<br>Pink |
| ![](forreadme/modes/ai_usage/dual-layout-rings-red.png)<br>Red | ![](forreadme/modes/ai_usage/dual-layout-rings-green.png)<br>Green | ![](forreadme/modes/ai_usage/dual-layout-rings-white.png)<br>White |  |

<p><strong>Horizontal bars</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-bars-multicolor.png)<br>Multicolor | ![](forreadme/modes/ai_usage/dual-layout-bars-lilac.png)<br>Lilac | ![](forreadme/modes/ai_usage/dual-layout-bars-blue.png)<br>Blue | ![](forreadme/modes/ai_usage/dual-layout-bars-pink.png)<br>Pink |
| ![](forreadme/modes/ai_usage/dual-layout-bars-red.png)<br>Red | ![](forreadme/modes/ai_usage/dual-layout-bars-green.png)<br>Green | ![](forreadme/modes/ai_usage/dual-layout-bars-white.png)<br>White |  |

<p><strong>Concentric rings</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-concentric-multicolor.png)<br>Multicolor | ![](forreadme/modes/ai_usage/dual-layout-concentric-lilac.png)<br>Lilac | ![](forreadme/modes/ai_usage/dual-layout-concentric-blue.png)<br>Blue | ![](forreadme/modes/ai_usage/dual-layout-concentric-pink.png)<br>Pink |
| ![](forreadme/modes/ai_usage/dual-layout-concentric-red.png)<br>Red | ![](forreadme/modes/ai_usage/dual-layout-concentric-green.png)<br>Green | ![](forreadme/modes/ai_usage/dual-layout-concentric-white.png)<br>White |  |

<p><strong>Nested semicircles</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-semicircles-multicolor.png)<br>Multicolor | ![](forreadme/modes/ai_usage/dual-layout-semicircles-lilac.png)<br>Lilac | ![](forreadme/modes/ai_usage/dual-layout-semicircles-blue.png)<br>Blue | ![](forreadme/modes/ai_usage/dual-layout-semicircles-pink.png)<br>Pink |
| ![](forreadme/modes/ai_usage/dual-layout-semicircles-red.png)<br>Red | ![](forreadme/modes/ai_usage/dual-layout-semicircles-green.png)<br>Green | ![](forreadme/modes/ai_usage/dual-layout-semicircles-white.png)<br>White |  |

<p><strong>Codex Dual Limits: Exact reset times</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-rings-exact-multicolor.png)<br>Dual rings · exact reset times | ![](forreadme/modes/ai_usage/dual-bars-exact-multicolor.png)<br>Horizontal bars · exact reset times | ![](forreadme/modes/ai_usage/dual-concentric-exact-multicolor.png)<br>Concentric rings · exact reset times | ![](forreadme/modes/ai_usage/dual-semicircles-exact-multicolor.png)<br>Nested semicircles · exact reset times |

<p><strong>Codex Reset Countdown: Layouts</strong></p>

<p><strong>Dual rings</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-rings-multicolor.png)<br>Multicolor | ![](forreadme/modes/ai_usage/countdown-layout-rings-lilac.png)<br>Lilac | ![](forreadme/modes/ai_usage/countdown-layout-rings-blue.png)<br>Blue | ![](forreadme/modes/ai_usage/countdown-layout-rings-pink.png)<br>Pink |
| ![](forreadme/modes/ai_usage/countdown-layout-rings-red.png)<br>Red | ![](forreadme/modes/ai_usage/countdown-layout-rings-green.png)<br>Green | ![](forreadme/modes/ai_usage/countdown-layout-rings-white.png)<br>White |  |

<p><strong>Horizontal bars</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-bars-multicolor.png)<br>Multicolor | ![](forreadme/modes/ai_usage/countdown-layout-bars-lilac.png)<br>Lilac | ![](forreadme/modes/ai_usage/countdown-layout-bars-blue.png)<br>Blue | ![](forreadme/modes/ai_usage/countdown-layout-bars-pink.png)<br>Pink |
| ![](forreadme/modes/ai_usage/countdown-layout-bars-red.png)<br>Red | ![](forreadme/modes/ai_usage/countdown-layout-bars-green.png)<br>Green | ![](forreadme/modes/ai_usage/countdown-layout-bars-white.png)<br>White |  |

<p><strong>Concentric rings</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-concentric-multicolor.png)<br>Multicolor | ![](forreadme/modes/ai_usage/countdown-layout-concentric-lilac.png)<br>Lilac | ![](forreadme/modes/ai_usage/countdown-layout-concentric-blue.png)<br>Blue | ![](forreadme/modes/ai_usage/countdown-layout-concentric-pink.png)<br>Pink |
| ![](forreadme/modes/ai_usage/countdown-layout-concentric-red.png)<br>Red | ![](forreadme/modes/ai_usage/countdown-layout-concentric-green.png)<br>Green | ![](forreadme/modes/ai_usage/countdown-layout-concentric-white.png)<br>White |  |

<p><strong>Nested semicircles</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-semicircles-multicolor.png)<br>Multicolor | ![](forreadme/modes/ai_usage/countdown-layout-semicircles-lilac.png)<br>Lilac | ![](forreadme/modes/ai_usage/countdown-layout-semicircles-blue.png)<br>Blue | ![](forreadme/modes/ai_usage/countdown-layout-semicircles-pink.png)<br>Pink |
| ![](forreadme/modes/ai_usage/countdown-layout-semicircles-red.png)<br>Red | ![](forreadme/modes/ai_usage/countdown-layout-semicircles-green.png)<br>Green | ![](forreadme/modes/ai_usage/countdown-layout-semicircles-white.png)<br>White |  |

<p><strong>Codex Reset Countdown: Exact reset times</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-rings-exact-multicolor.png)<br>Dual rings · exact reset times | ![](forreadme/modes/ai_usage/countdown-bars-exact-multicolor.png)<br>Horizontal bars · exact reset times | ![](forreadme/modes/ai_usage/countdown-concentric-exact-multicolor.png)<br>Concentric rings · exact reset times | ![](forreadme/modes/ai_usage/countdown-semicircles-exact-multicolor.png)<br>Nested semicircles · exact reset times |

<p><strong>Codex Single Limit: Limit window</strong></p>

<p><strong>Short window</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/single-window-short-multicolor.png)<br>Multicolor | ![](forreadme/modes/ai_usage/single-window-short-lilac.png)<br>Lilac | ![](forreadme/modes/ai_usage/single-window-short-blue.png)<br>Blue | ![](forreadme/modes/ai_usage/single-window-short-pink.png)<br>Pink |
| ![](forreadme/modes/ai_usage/single-window-short-red.png)<br>Red | ![](forreadme/modes/ai_usage/single-window-short-green.png)<br>Green | ![](forreadme/modes/ai_usage/single-window-short-white.png)<br>White |  |

<p><strong>Long window</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/single-window-long-multicolor.png)<br>Multicolor | ![](forreadme/modes/ai_usage/single-window-long-lilac.png)<br>Lilac | ![](forreadme/modes/ai_usage/single-window-long-blue.png)<br>Blue | ![](forreadme/modes/ai_usage/single-window-long-pink.png)<br>Pink |
| ![](forreadme/modes/ai_usage/single-window-long-red.png)<br>Red | ![](forreadme/modes/ai_usage/single-window-long-green.png)<br>Green | ![](forreadme/modes/ai_usage/single-window-long-white.png)<br>White |  |

<p><strong>Codex Single Limit: Exact reset times</strong></p>

|   |   |
|:-:|:-:|
| ![](forreadme/modes/ai_usage/single-short-exact-multicolor.png)<br>Short window · exact reset time | ![](forreadme/modes/ai_usage/single-long-exact-multicolor.png)<br>Long window · exact reset time |

<p><strong>Codex Dual Limits: Dual rings · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-rings-no-title-multicolor.png)<br>No title | ![](forreadme/modes/ai_usage/dual-layout-rings-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/ai_usage/dual-layout-rings-neither-multicolor.png)<br>Neither |

<p><strong>Codex Dual Limits: Horizontal bars · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-bars-no-title-multicolor.png)<br>No title | ![](forreadme/modes/ai_usage/dual-layout-bars-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/ai_usage/dual-layout-bars-neither-multicolor.png)<br>Neither |

<p><strong>Codex Dual Limits: Concentric rings · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-concentric-no-title-multicolor.png)<br>No title | ![](forreadme/modes/ai_usage/dual-layout-concentric-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/ai_usage/dual-layout-concentric-neither-multicolor.png)<br>Neither |

<p><strong>Codex Dual Limits: Nested semicircles · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-semicircles-no-title-multicolor.png)<br>No title | ![](forreadme/modes/ai_usage/dual-layout-semicircles-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/ai_usage/dual-layout-semicircles-neither-multicolor.png)<br>Neither |

<p><strong>Codex Reset Countdown: Dual rings · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-rings-no-title-multicolor.png)<br>No title | ![](forreadme/modes/ai_usage/countdown-layout-rings-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/ai_usage/countdown-layout-rings-neither-multicolor.png)<br>Neither |

<p><strong>Codex Reset Countdown: Horizontal bars · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-bars-no-title-multicolor.png)<br>No title | ![](forreadme/modes/ai_usage/countdown-layout-bars-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/ai_usage/countdown-layout-bars-neither-multicolor.png)<br>Neither |

<p><strong>Codex Reset Countdown: Concentric rings · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-concentric-no-title-multicolor.png)<br>No title | ![](forreadme/modes/ai_usage/countdown-layout-concentric-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/ai_usage/countdown-layout-concentric-neither-multicolor.png)<br>Neither |

<p><strong>Codex Reset Countdown: Nested semicircles · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-semicircles-no-title-multicolor.png)<br>No title | ![](forreadme/modes/ai_usage/countdown-layout-semicircles-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/ai_usage/countdown-layout-semicircles-neither-multicolor.png)<br>Neither |

<p><strong>Codex Single Limit: Short window · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/single-window-short-no-title-multicolor.png)<br>No title | ![](forreadme/modes/ai_usage/single-window-short-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/ai_usage/single-window-short-neither-multicolor.png)<br>Neither |

<p><strong>Codex Single Limit: Long window · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/single-window-long-no-title-multicolor.png)<br>No title | ![](forreadme/modes/ai_usage/single-window-long-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/ai_usage/single-window-long-neither-multicolor.png)<br>Neither |

<p><strong>Codex Dual Limits: Built-in themes</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/ai_usage/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/ai_usage/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/ai_usage/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/ai_usage/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/ai_usage/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/ai_usage/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/ai_usage/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/ai_usage/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/ai_usage/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>All seven key palettes</strong></p>

<p><strong>Codex Dual Limits</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/palette-dual-multicolor.png)<br>Multicolor | ![](forreadme/modes/ai_usage/palette-dual-lilac.png)<br>Lilac | ![](forreadme/modes/ai_usage/palette-dual-blue.png)<br>Blue | ![](forreadme/modes/ai_usage/palette-dual-pink.png)<br>Pink |
| ![](forreadme/modes/ai_usage/palette-dual-red.png)<br>Red | ![](forreadme/modes/ai_usage/palette-dual-green.png)<br>Green | ![](forreadme/modes/ai_usage/palette-dual-white.png)<br>White |  |

<p><strong>Codex Single Limit</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/palette-single-multicolor.png)<br>Multicolor | ![](forreadme/modes/ai_usage/palette-single-lilac.png)<br>Lilac | ![](forreadme/modes/ai_usage/palette-single-blue.png)<br>Blue | ![](forreadme/modes/ai_usage/palette-single-pink.png)<br>Pink |
| ![](forreadme/modes/ai_usage/palette-single-red.png)<br>Red | ![](forreadme/modes/ai_usage/palette-single-green.png)<br>Green | ![](forreadme/modes/ai_usage/palette-single-white.png)<br>White |  |

<p><strong>Codex Reset Countdown</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/palette-countdown-multicolor.png)<br>Multicolor | ![](forreadme/modes/ai_usage/palette-countdown-lilac.png)<br>Lilac | ![](forreadme/modes/ai_usage/palette-countdown-blue.png)<br>Blue | ![](forreadme/modes/ai_usage/palette-countdown-pink.png)<br>Pink |
| ![](forreadme/modes/ai_usage/palette-countdown-red.png)<br>Red | ![](forreadme/modes/ai_usage/palette-countdown-green.png)<br>Green | ![](forreadme/modes/ai_usage/palette-countdown-white.png)<br>White |  |

<p><strong>Codex Usage Overview</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/palette-overview-multicolor.png)<br>Multicolor | ![](forreadme/modes/ai_usage/palette-overview-lilac.png)<br>Lilac | ![](forreadme/modes/ai_usage/palette-overview-blue.png)<br>Blue | ![](forreadme/modes/ai_usage/palette-overview-pink.png)<br>Pink |
| ![](forreadme/modes/ai_usage/palette-overview-red.png)<br>Red | ![](forreadme/modes/ai_usage/palette-overview-green.png)<br>Green | ![](forreadme/modes/ai_usage/palette-overview-white.png)<br>White |  |

<p><strong>Title, decoration and motion</strong></p>

<p><strong>Codex Dual Limits</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/ai_usage/dual-full.png" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/ai_usage/dual-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/ai_usage/dual-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/ai_usage/dual-no-title.png" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/ai_usage/dual-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/ai_usage/dual-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/ai_usage/dual-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Codex Single Limit</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/ai_usage/single-full.png" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/ai_usage/single-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/ai_usage/single-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/ai_usage/single-no-title.png" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/ai_usage/single-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/ai_usage/single-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/ai_usage/single-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Codex Reset Countdown</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/ai_usage/countdown-full.png" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/ai_usage/countdown-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/ai_usage/countdown-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/ai_usage/countdown-no-title.png" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/ai_usage/countdown-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/ai_usage/countdown-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/ai_usage/countdown-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Codex Usage Overview</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/ai_usage/overview-full.png" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/ai_usage/overview-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/ai_usage/overview-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/ai_usage/overview-no-title.png" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/ai_usage/overview-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/ai_usage/overview-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/ai_usage/overview-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

### Spotify Now Playing

<p><strong>Playback layouts</strong></p>

<p><strong>Cover, track and artist</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/track-layout-combined-multicolor.png)<br>Multicolor | ![](forreadme/modes/spotify/track-layout-combined-multicolor.gif)<br>GIF | ![](forreadme/modes/spotify/track-layout-combined-lilac.png)<br>Lilac | ![](forreadme/modes/spotify/track-layout-combined-blue.png)<br>Blue |
| ![](forreadme/modes/spotify/track-layout-combined-pink.png)<br>Pink | ![](forreadme/modes/spotify/track-layout-combined-red.png)<br>Red | ![](forreadme/modes/spotify/track-layout-combined-green.png)<br>Green | ![](forreadme/modes/spotify/track-layout-combined-white.png)<br>White |

<p><strong>Cover only</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/track-layout-cover-multicolor.png)<br>Multicolor | ![](forreadme/modes/spotify/track-layout-cover-multicolor.gif)<br>GIF | ![](forreadme/modes/spotify/track-layout-cover-lilac.png)<br>Lilac | ![](forreadme/modes/spotify/track-layout-cover-blue.png)<br>Blue |
| ![](forreadme/modes/spotify/track-layout-cover-pink.png)<br>Pink | ![](forreadme/modes/spotify/track-layout-cover-red.png)<br>Red | ![](forreadme/modes/spotify/track-layout-cover-green.png)<br>Green | ![](forreadme/modes/spotify/track-layout-cover-white.png)<br>White |

<p><strong>Track and artist only</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/track-layout-text-multicolor.png)<br>Multicolor | ![](forreadme/modes/spotify/track-layout-text-multicolor.gif)<br>GIF | ![](forreadme/modes/spotify/track-layout-text-lilac.png)<br>Lilac | ![](forreadme/modes/spotify/track-layout-text-blue.png)<br>Blue |
| ![](forreadme/modes/spotify/track-layout-text-pink.png)<br>Pink | ![](forreadme/modes/spotify/track-layout-text-red.png)<br>Red | ![](forreadme/modes/spotify/track-layout-text-green.png)<br>Green | ![](forreadme/modes/spotify/track-layout-text-white.png)<br>White |

<p><strong>Equalizer off</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/combined-quiet-multicolor.png)<br>Cover, track and artist | ![](forreadme/modes/spotify/cover-quiet-multicolor.png)<br>Cover only | ![](forreadme/modes/spotify/text-quiet-multicolor.png)<br>Track and artist only |

<p><strong>Cover, track and artist · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/track-layout-combined-no-title-multicolor.png)<br>No title | ![](forreadme/modes/spotify/track-layout-combined-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/spotify/track-layout-combined-neither-multicolor.png)<br>Neither |

<p><strong>Cover only · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/track-layout-cover-no-title-multicolor.png)<br>No title | ![](forreadme/modes/spotify/track-layout-cover-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/spotify/track-layout-cover-neither-multicolor.png)<br>Neither |

<p><strong>Track and artist only · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/track-layout-text-no-title-multicolor.png)<br>No title | ![](forreadme/modes/spotify/track-layout-text-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/spotify/track-layout-text-neither-multicolor.png)<br>Neither |

<p><strong>Built-in themes</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/spotify/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/spotify/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/spotify/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/spotify/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/spotify/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/spotify/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/spotify/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/spotify/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/spotify/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>All seven key palettes</strong></p>

<p><strong>Now Playing</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/palette-track-multicolor.png)<br>Multicolor | ![](forreadme/modes/spotify/palette-track-lilac.png)<br>Lilac | ![](forreadme/modes/spotify/palette-track-blue.png)<br>Blue | ![](forreadme/modes/spotify/palette-track-pink.png)<br>Pink |
| ![](forreadme/modes/spotify/palette-track-red.png)<br>Red | ![](forreadme/modes/spotify/palette-track-green.png)<br>Green | ![](forreadme/modes/spotify/palette-track-white.png)<br>White |  |

<p><strong>Title, decoration and motion</strong></p>

<p><strong>Now Playing</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/spotify/track-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/spotify/track-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/spotify/track-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/spotify/track-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/spotify/track-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/spotify/track-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/spotify/track-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

### RGB Controller

<p><strong>RGB Effect: RGB effect key previews</strong></p>

<p><strong>Solid</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-solid-multicolor.png)<br>Multicolor | ![](forreadme/modes/rgb/effect-effect-solid-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-solid-lilac.png)<br>Lilac | ![](forreadme/modes/rgb/effect-effect-solid-blue.png)<br>Blue |
| ![](forreadme/modes/rgb/effect-effect-solid-pink.png)<br>Pink | ![](forreadme/modes/rgb/effect-effect-solid-red.png)<br>Red | ![](forreadme/modes/rgb/effect-effect-solid-green.png)<br>Green | ![](forreadme/modes/rgb/effect-effect-solid-white.png)<br>White |

<p><strong>Rainbow</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-rainbow-multicolor.png)<br>Multicolor | ![](forreadme/modes/rgb/effect-effect-rainbow-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-rainbow-lilac.png)<br>Lilac | ![](forreadme/modes/rgb/effect-effect-rainbow-blue.png)<br>Blue |
| ![](forreadme/modes/rgb/effect-effect-rainbow-pink.png)<br>Pink | ![](forreadme/modes/rgb/effect-effect-rainbow-red.png)<br>Red | ![](forreadme/modes/rgb/effect-effect-rainbow-green.png)<br>Green | ![](forreadme/modes/rgb/effect-effect-rainbow-white.png)<br>White |

<p><strong>Breathe</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-breathe-multicolor.png)<br>Multicolor | ![](forreadme/modes/rgb/effect-effect-breathe-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-breathe-lilac.png)<br>Lilac | ![](forreadme/modes/rgb/effect-effect-breathe-blue.png)<br>Blue |
| ![](forreadme/modes/rgb/effect-effect-breathe-pink.png)<br>Pink | ![](forreadme/modes/rgb/effect-effect-breathe-red.png)<br>Red | ![](forreadme/modes/rgb/effect-effect-breathe-green.png)<br>Green | ![](forreadme/modes/rgb/effect-effect-breathe-white.png)<br>White |

<p><strong>Meteor</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-meteor-multicolor.png)<br>Multicolor | ![](forreadme/modes/rgb/effect-effect-meteor-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-meteor-lilac.png)<br>Lilac | ![](forreadme/modes/rgb/effect-effect-meteor-blue.png)<br>Blue |
| ![](forreadme/modes/rgb/effect-effect-meteor-pink.png)<br>Pink | ![](forreadme/modes/rgb/effect-effect-meteor-red.png)<br>Red | ![](forreadme/modes/rgb/effect-effect-meteor-green.png)<br>Green | ![](forreadme/modes/rgb/effect-effect-meteor-white.png)<br>White |

<p><strong>Circle</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-circle-multicolor.png)<br>Multicolor | ![](forreadme/modes/rgb/effect-effect-circle-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-circle-lilac.png)<br>Lilac | ![](forreadme/modes/rgb/effect-effect-circle-blue.png)<br>Blue |
| ![](forreadme/modes/rgb/effect-effect-circle-pink.png)<br>Pink | ![](forreadme/modes/rgb/effect-effect-circle-red.png)<br>Red | ![](forreadme/modes/rgb/effect-effect-circle-green.png)<br>Green | ![](forreadme/modes/rgb/effect-effect-circle-white.png)<br>White |

<p><strong>Wave</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-wave-multicolor.png)<br>Multicolor | ![](forreadme/modes/rgb/effect-effect-wave-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-wave-lilac.png)<br>Lilac | ![](forreadme/modes/rgb/effect-effect-wave-blue.png)<br>Blue |
| ![](forreadme/modes/rgb/effect-effect-wave-pink.png)<br>Pink | ![](forreadme/modes/rgb/effect-effect-wave-red.png)<br>Red | ![](forreadme/modes/rgb/effect-effect-wave-green.png)<br>Green | ![](forreadme/modes/rgb/effect-effect-wave-white.png)<br>White |

<p><strong>Pulse</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-pulse-multicolor.png)<br>Multicolor | ![](forreadme/modes/rgb/effect-effect-pulse-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-pulse-lilac.png)<br>Lilac | ![](forreadme/modes/rgb/effect-effect-pulse-blue.png)<br>Blue |
| ![](forreadme/modes/rgb/effect-effect-pulse-pink.png)<br>Pink | ![](forreadme/modes/rgb/effect-effect-pulse-red.png)<br>Red | ![](forreadme/modes/rgb/effect-effect-pulse-green.png)<br>Green | ![](forreadme/modes/rgb/effect-effect-pulse-white.png)<br>White |

<p><strong>Off</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-off-multicolor.png)<br>Multicolor | ![](forreadme/modes/rgb/effect-effect-off-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-off-lilac.png)<br>Lilac | ![](forreadme/modes/rgb/effect-effect-off-blue.png)<br>Blue |
| ![](forreadme/modes/rgb/effect-effect-off-pink.png)<br>Pink | ![](forreadme/modes/rgb/effect-effect-off-red.png)<br>Red | ![](forreadme/modes/rgb/effect-effect-off-green.png)<br>Green | ![](forreadme/modes/rgb/effect-effect-off-white.png)<br>White |

<p><strong>RGB Power: Power commands</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/toggle-mode-toggle-multicolor.png)<br>Toggle | ![](forreadme/modes/rgb/toggle-mode-on-multicolor.png)<br>On | ![](forreadme/modes/rgb/toggle-mode-off-multicolor.png)<br>Off |

<p><strong>RGB Brightness: Brightness commands</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/brightness-brightnessMode-cycle-multicolor.png)<br>Cycle | ![](forreadme/modes/rgb/brightness-brightnessMode-increase-multicolor.png)<br>Increase | ![](forreadme/modes/rgb/brightness-brightnessMode-decrease-multicolor.png)<br>Decrease | ![](forreadme/modes/rgb/brightness-brightnessMode-set-multicolor.png)<br>Set value |

<p><strong>RGB Color: Color presets</strong></p>

|  |  |  |  |  |
| :---: | :---: | :---: | :---: | :---: |
| ![](forreadme/modes/rgb/preset-white-multicolor.png)<br>White | ![](forreadme/modes/rgb/preset-white-multicolor.gif)<br>White · GIF | ![](forreadme/modes/rgb/preset-blue-multicolor.png)<br>Blue | ![](forreadme/modes/rgb/preset-blue-multicolor.gif)<br>Blue · GIF |  |
| ![](forreadme/modes/rgb/preset-lilac-multicolor.png)<br>Lilac | ![](forreadme/modes/rgb/preset-lilac-multicolor.gif)<br>Lilac · GIF | ![](forreadme/modes/rgb/preset-pink-multicolor.png)<br>Pink | ![](forreadme/modes/rgb/preset-pink-multicolor.gif)<br>Pink · GIF |  |
| ![](forreadme/modes/rgb/preset-red-multicolor.png)<br>Red | ![](forreadme/modes/rgb/preset-red-multicolor.gif)<br>Red · GIF | ![](forreadme/modes/rgb/preset-green-multicolor.png)<br>Green | ![](forreadme/modes/rgb/preset-green-multicolor.gif)<br>Green · GIF |  |

<p><strong>RGB Brightness: Brightness steps</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/brightness-step-10-multicolor.png)<br>10% | ![](forreadme/modes/rgb/brightness-step-20-multicolor.png)<br>20% | ![](forreadme/modes/rgb/brightness-step-25-multicolor.png)<br>25% | ![](forreadme/modes/rgb/brightness-step-50-multicolor.png)<br>50% |

<p><strong>RGB Effect: Solid · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-solid-no-title-multicolor.png)<br>No title | ![](forreadme/modes/rgb/effect-effect-solid-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/rgb/effect-effect-solid-neither-multicolor.png)<br>Neither |

<p><strong>RGB Effect: Rainbow · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-rainbow-no-title-multicolor.png)<br>No title | ![](forreadme/modes/rgb/effect-effect-rainbow-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/rgb/effect-effect-rainbow-neither-multicolor.png)<br>Neither |

<p><strong>RGB Effect: Breathe · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-breathe-no-title-multicolor.png)<br>No title | ![](forreadme/modes/rgb/effect-effect-breathe-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/rgb/effect-effect-breathe-neither-multicolor.png)<br>Neither |

<p><strong>RGB Effect: Meteor · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-meteor-no-title-multicolor.png)<br>No title | ![](forreadme/modes/rgb/effect-effect-meteor-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/rgb/effect-effect-meteor-neither-multicolor.png)<br>Neither |

<p><strong>RGB Effect: Circle · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-circle-no-title-multicolor.png)<br>No title | ![](forreadme/modes/rgb/effect-effect-circle-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/rgb/effect-effect-circle-neither-multicolor.png)<br>Neither |

<p><strong>RGB Effect: Wave · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-wave-no-title-multicolor.png)<br>No title | ![](forreadme/modes/rgb/effect-effect-wave-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/rgb/effect-effect-wave-neither-multicolor.png)<br>Neither |

<p><strong>RGB Effect: Pulse · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-pulse-no-title-multicolor.png)<br>No title | ![](forreadme/modes/rgb/effect-effect-pulse-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/rgb/effect-effect-pulse-neither-multicolor.png)<br>Neither |

<p><strong>RGB Effect: Off · title and decoration</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-off-no-title-multicolor.png)<br>No title | ![](forreadme/modes/rgb/effect-effect-off-no-decor-multicolor.png)<br>No decoration | ![](forreadme/modes/rgb/effect-effect-off-neither-multicolor.png)<br>Neither |

<p><strong>RGB Effect: Built-in themes</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/rgb/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/rgb/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/rgb/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/rgb/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/rgb/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/rgb/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/rgb/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/rgb/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/rgb/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>All seven key palettes</strong></p>

<p><strong>RGB Power</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/palette-toggle-multicolor.png)<br>Multicolor | ![](forreadme/modes/rgb/palette-toggle-lilac.png)<br>Lilac | ![](forreadme/modes/rgb/palette-toggle-blue.png)<br>Blue | ![](forreadme/modes/rgb/palette-toggle-pink.png)<br>Pink |
| ![](forreadme/modes/rgb/palette-toggle-red.png)<br>Red | ![](forreadme/modes/rgb/palette-toggle-green.png)<br>Green | ![](forreadme/modes/rgb/palette-toggle-white.png)<br>White |  |

<p><strong>RGB Color</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/palette-preset-multicolor.png)<br>Multicolor | ![](forreadme/modes/rgb/palette-preset-lilac.png)<br>Lilac | ![](forreadme/modes/rgb/palette-preset-blue.png)<br>Blue | ![](forreadme/modes/rgb/palette-preset-pink.png)<br>Pink |
| ![](forreadme/modes/rgb/palette-preset-red.png)<br>Red | ![](forreadme/modes/rgb/palette-preset-green.png)<br>Green | ![](forreadme/modes/rgb/palette-preset-white.png)<br>White |  |

<p><strong>RGB Effect</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/palette-effect-multicolor.png)<br>Multicolor | ![](forreadme/modes/rgb/palette-effect-lilac.png)<br>Lilac | ![](forreadme/modes/rgb/palette-effect-blue.png)<br>Blue | ![](forreadme/modes/rgb/palette-effect-pink.png)<br>Pink |
| ![](forreadme/modes/rgb/palette-effect-red.png)<br>Red | ![](forreadme/modes/rgb/palette-effect-green.png)<br>Green | ![](forreadme/modes/rgb/palette-effect-white.png)<br>White |  |

<p><strong>RGB Brightness</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/palette-brightness-multicolor.png)<br>Multicolor | ![](forreadme/modes/rgb/palette-brightness-lilac.png)<br>Lilac | ![](forreadme/modes/rgb/palette-brightness-blue.png)<br>Blue | ![](forreadme/modes/rgb/palette-brightness-pink.png)<br>Pink |
| ![](forreadme/modes/rgb/palette-brightness-red.png)<br>Red | ![](forreadme/modes/rgb/palette-brightness-green.png)<br>Green | ![](forreadme/modes/rgb/palette-brightness-white.png)<br>White |  |

<p><strong>Title, decoration and motion</strong></p>

<p><strong>RGB Power</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/rgb/toggle-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/rgb/toggle-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/rgb/toggle-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/rgb/toggle-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/rgb/toggle-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/rgb/toggle-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/rgb/toggle-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>RGB Color</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/rgb/preset-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/rgb/preset-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/rgb/preset-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/rgb/preset-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/rgb/preset-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/rgb/preset-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/rgb/preset-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>RGB Effect</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/rgb/effect-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/rgb/effect-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/rgb/effect-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/rgb/effect-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/rgb/effect-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/rgb/effect-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/rgb/effect-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>RGB Brightness</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/rgb/brightness-motion.gif" width="80" alt="All on"/><br/><sub>All on</sub></td>
<td><img src="forreadme/demos/rgb/brightness-full.png" width="80" alt="Full still"/><br/><sub>Full still</sub></td>
<td><img src="forreadme/demos/rgb/brightness-motion-off.png" width="80" alt="Motion off"/><br/><sub>Motion off</sub></td>
<td><img src="forreadme/demos/rgb/brightness-no-title-motion.gif" width="80" alt="No title"/><br/><sub>No title</sub></td>
<td><img src="forreadme/demos/rgb/brightness-no-title.png" width="80" alt="No title or motion"/><br/><sub>No title or motion</sub></td>
<td><img src="forreadme/demos/rgb/brightness-no-decoration.png" width="80" alt="No decoration"/><br/><sub>No decoration</sub></td>
<td><img src="forreadme/demos/rgb/brightness-plain.png" width="80" alt="Title and decor off"/><br/><sub>Title and decor off</sub></td>
</tr>
</table>

<p><strong>Preview of the 23 RGB LEDs</strong></p>

The drawings use the RGB Controller’s effect generator. The key previews above show the LCD commands.

|  |  |  |  |  |
| :---: | :---: | :---: | :---: | :---: |
| ![](forreadme/modes/rgb/ring-solid.png)<br>Solid · PNG | ![](forreadme/modes/rgb/ring-rainbow.png)<br>Rainbow · PNG | ![](forreadme/modes/rgb/ring-rainbow.gif)<br>Rainbow · GIF | ![](forreadme/modes/rgb/ring-breathe.png)<br>Breathe · PNG | ![](forreadme/modes/rgb/ring-breathe.gif)<br>Breathe · GIF |
| ![](forreadme/modes/rgb/ring-meteor.png)<br>Meteor · PNG | ![](forreadme/modes/rgb/ring-meteor.gif)<br>Meteor · GIF | ![](forreadme/modes/rgb/ring-circle.png)<br>Circle · PNG | ![](forreadme/modes/rgb/ring-circle.gif)<br>Circle · GIF |  |
| ![](forreadme/modes/rgb/ring-wave.png)<br>Wave · PNG | ![](forreadme/modes/rgb/ring-wave.gif)<br>Wave · GIF | ![](forreadme/modes/rgb/ring-pulse.png)<br>Pulse · PNG | ![](forreadme/modes/rgb/ring-pulse.gif)<br>Pulse · GIF | ![](forreadme/modes/rgb/ring-off.png)<br>Off · PNG |

## Complete image and animation gallery

Each palette displays all plugin emblems and action icons by plugin, followed by all standalone covers. PNG and GIF versions occupy separate cells, in that order.

### Multicolor

<p><strong>Weather</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/multicolor/weather/plugin.png)<br>Weather | ![](icons/multicolor/weather/carousel.png)<br>Weather Carousel | ![](icons/multicolor/weather/current.png)<br>Current Weather | ![](icons/multicolor/weather/forecast.png)<br>Forecast | ![](icons/multicolor/weather/metric.png)<br>Weather Metric |
| ![](icons/multicolor/weather/overview.png)<br>Weather Overview |  |  |  |  |

<p><strong>Battery Monitor</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/multicolor/battery/plugin.png)<br>Battery Monitor | ![](icons/multicolor/battery/carousel.png)<br>Battery Carousel | ![](icons/multicolor/battery/device.png)<br>Battery Device | ![](icons/multicolor/battery/overview.png)<br>Battery Overview |

<p><strong>System Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/multicolor/system/plugin.png)<br>System Monitor | ![](icons/multicolor/system/carousel.png)<br>Metric Carousel | ![](icons/multicolor/system/graph.png)<br>Metric Graph | ![](icons/multicolor/system/metric.png)<br>System Metric | ![](icons/multicolor/system/overview.png)<br>System Overview |

<p><strong>Activity Tracker</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/multicolor/activity/plugin.png)<br>Activity Tracker | ![](icons/multicolor/activity/application.png)<br>Application Time | ![](icons/multicolor/activity/control.png)<br>Activity Control | ![](icons/multicolor/activity/goal.png)<br>Activity Goal | ![](icons/multicolor/activity/graph.png)<br>Activity Graph |
| ![](icons/multicolor/activity/time.png)<br>Activity Time |  |  |  |  |

<p><strong>Calendar</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/multicolor/calendar/plugin.png)<br>Calendar | ![](icons/multicolor/calendar/next.png)<br>Next Event | ![](icons/multicolor/calendar/overview.png)<br>Calendar Overview | ![](icons/multicolor/calendar/reminders.png)<br>Reminders Due | ![](icons/multicolor/calendar/today.png)<br>Calendar Today |
| ![](icons/multicolor/calendar/tomorrow.png)<br>Calendar Tomorrow |  |  |  |  |

<p><strong>GitHub Contributions</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/multicolor/github/plugin.png)<br>GitHub Contributions | ![](icons/multicolor/github/count.png)<br>Contribution Count | ![](icons/multicolor/github/graph.png)<br>Contribution Graph | ![](icons/multicolor/github/overview.png)<br>GitHub Overview | ![](icons/multicolor/github/streak.png)<br>Contribution Streak |

<p><strong>Media Canvas</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/multicolor/media/plugin.png)<br>Media Canvas | ![](icons/multicolor/media/tile.png)<br>Canvas Tile |

<p><strong>Image Key</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/multicolor/image_key/plugin.png)<br>Image Key | ![](icons/multicolor/image_key/image.png)<br>Image Key |

<p><strong>Audio Switcher</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/multicolor/audio/plugin.png)<br>Audio Switcher | ![](icons/multicolor/audio/cycle.png)<br>Cycle Outputs | ![](icons/multicolor/audio/input.png)<br>Select Microphone | ![](icons/multicolor/audio/lock.png)<br>Microphone Lock | ![](icons/multicolor/audio/output.png)<br>Select Output |
| ![](icons/multicolor/audio/profile.png)<br>Audio Profile | ![](icons/multicolor/audio/status.png)<br>Audio Status | ![](icons/multicolor/audio/toggle.png)<br>Headphones ↔ Speakers |  |  |

<p><strong>AI Usage Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/multicolor/ai_usage/plugin.png)<br>AI Usage Monitor | ![](icons/multicolor/ai_usage/countdown.png)<br>Codex Reset Countdown | ![](icons/multicolor/ai_usage/dual.png)<br>Codex Dual Limits | ![](icons/multicolor/ai_usage/overview.png)<br>Codex Usage Overview | ![](icons/multicolor/ai_usage/single.png)<br>Codex Single Limit |

<p><strong>Spotify Now Playing</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/multicolor/spotify/plugin.png)<br>Spotify Now Playing | ![](icons/multicolor/spotify/track.png)<br>Now Playing |

<p><strong>RGB Controller</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/multicolor/rgb/plugin.png)<br>RGB Controller | ![](icons/multicolor/rgb/brightness.png)<br>RGB Brightness | ![](icons/multicolor/rgb/effect.png)<br>RGB Effect | ![](icons/multicolor/rgb/preset.png)<br>RGB Color | ![](icons/multicolor/rgb/toggle.png)<br>RGB Power |

<p><strong>Applications</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/assistant.png)<br>assistant | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/assistant.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/automation.png)<br>automation | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/automation.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/books.png)<br>books | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/books.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/browser.png)<br>browser | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/browser.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/calculator.png)<br>calculator | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/calculator.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/calendar.png)<br>calendar | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/calendar.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/camera.png)<br>camera | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/camera.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/chrome.png)<br>chrome | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/chrome.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/clock.png)<br>clock | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/clock.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/cloud.png)<br>cloud | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/cloud.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/code.png)<br>code | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/code.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/discord.png)<br>discord | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/discord.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/docker.png)<br>docker | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/docker.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/download.png)<br>download | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/download.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/files.png)<br>files | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/files.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/finder.png)<br>finder | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/finder.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/firefox.png)<br>firefox | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/firefox.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/focus.png)<br>focus | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/focus.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/game.png)<br>game | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/game.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/github.png)<br>github | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/github.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/lock.png)<br>lock | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/lock.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/mail.png)<br>mail | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/mail.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/maps.png)<br>maps | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/maps.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/messages.png)<br>messages | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/messages.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/music.png)<br>music | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/music.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/notes.png)<br>notes | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/notes.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/obs.png)<br>obs | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/obs.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/photos.png)<br>photos | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/photos.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/podcasts.png)<br>podcasts | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/podcasts.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/reminders.png)<br>reminders | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/reminders.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/safari.png)<br>safari | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/safari.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/search.png)<br>search | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/search.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/siri.png)<br>siri | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/siri.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/slack.png)<br>slack | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/slack.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/smart-home.png)<br>smart home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/smart-home.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/spotify.png)<br>spotify | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/spotify.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/telegram.png)<br>telegram | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/telegram.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/terminal.png)<br>terminal | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/terminal.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/tools.png)<br>tools | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/tools.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/trash.png)<br>trash | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/trash.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/upload.png)<br>upload | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/upload.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/video.png)<br>video | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/video.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/vscode.png)<br>vscode | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/vscode.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/weather.png)<br>weather | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/weather.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/youtube.png)<br>youtube | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/youtube.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/zoom.png)<br>zoom | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/apps/zoom.gif) |

<p><strong>Devices and status</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/bandwidth.png)<br>bandwidth | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/bandwidth.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/battery.png)<br>battery | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/battery.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/bluetooth.png)<br>bluetooth | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/bluetooth.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/cpu.png)<br>cpu | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/cpu.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/headphones.png)<br>headphones | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/headphones.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/memory.png)<br>memory | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/memory.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/mic.png)<br>mic | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/mic.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/monitor.png)<br>monitor | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/monitor.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/network.png)<br>network | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/network.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/power-off.png)<br>power off | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/power-off.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/power-on.png)<br>power on | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/power-on.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/server.png)<br>server | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/server.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/settings.png)<br>settings | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/settings.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/speaker.png)<br>speaker | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/speaker.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/thermometer.png)<br>thermometer | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/thermometer.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/vpn-off.png)<br>vpn off | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/vpn-off.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/vpn-on.png)<br>vpn on | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/vpn-on.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/wifi.png)<br>wifi | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/wifi.gif) |

<p><strong>Folders</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-apps.png)<br>folder apps | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-apps.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-audio.png)<br>folder audio | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-audio.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-automation.png)<br>folder automation | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-automation.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-battery.png)<br>folder battery | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-battery.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-calendar.png)<br>folder calendar | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-calendar.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-dev.png)<br>folder dev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-dev.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-games.png)<br>folder games | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-games.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-home.png)<br>folder home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-home.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-media.png)<br>folder media | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-media.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-network.png)<br>folder network | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-network.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-security.png)<br>folder security | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-security.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-server.png)<br>folder server | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-server.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-study.png)<br>folder study | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-study.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-system.png)<br>folder system | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-system.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-work.png)<br>folder work | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/folders/folder-work.gif) |  |  |

<p><strong>Navigation</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/back-compact.png)<br>back compact | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/back-compact.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/back.png)<br>back | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/back.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/down.png)<br>down | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/down.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/folder-open.png)<br>folder open | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/folder-open.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/home.png)<br>home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/home.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/menu.png)<br>menu | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/menu.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/page-next.png)<br>page next | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/page-next.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/page-prev.png)<br>page prev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/page-prev.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/scene-grid.png)<br>scene grid | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/scene-grid.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/scene-next.png)<br>scene next | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/scene-next.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/scene-prev.png)<br>scene prev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/scene-prev.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/up.png)<br>up | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/navigation/up.gif) |

|   |
|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icon.png)<br>Pack emblem |

### Lilac

<p><strong>Weather</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/lilac/weather/plugin.png)<br>Weather | ![](icons/lilac/weather/carousel.png)<br>Weather Carousel | ![](icons/lilac/weather/current.png)<br>Current Weather | ![](icons/lilac/weather/forecast.png)<br>Forecast | ![](icons/lilac/weather/metric.png)<br>Weather Metric |
| ![](icons/lilac/weather/overview.png)<br>Weather Overview |  |  |  |  |

<p><strong>Battery Monitor</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/lilac/battery/plugin.png)<br>Battery Monitor | ![](icons/lilac/battery/carousel.png)<br>Battery Carousel | ![](icons/lilac/battery/device.png)<br>Battery Device | ![](icons/lilac/battery/overview.png)<br>Battery Overview |

<p><strong>System Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/lilac/system/plugin.png)<br>System Monitor | ![](icons/lilac/system/carousel.png)<br>Metric Carousel | ![](icons/lilac/system/graph.png)<br>Metric Graph | ![](icons/lilac/system/metric.png)<br>System Metric | ![](icons/lilac/system/overview.png)<br>System Overview |

<p><strong>Activity Tracker</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/lilac/activity/plugin.png)<br>Activity Tracker | ![](icons/lilac/activity/application.png)<br>Application Time | ![](icons/lilac/activity/control.png)<br>Activity Control | ![](icons/lilac/activity/goal.png)<br>Activity Goal | ![](icons/lilac/activity/graph.png)<br>Activity Graph |
| ![](icons/lilac/activity/time.png)<br>Activity Time |  |  |  |  |

<p><strong>Calendar</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/lilac/calendar/plugin.png)<br>Calendar | ![](icons/lilac/calendar/next.png)<br>Next Event | ![](icons/lilac/calendar/overview.png)<br>Calendar Overview | ![](icons/lilac/calendar/reminders.png)<br>Reminders Due | ![](icons/lilac/calendar/today.png)<br>Calendar Today |
| ![](icons/lilac/calendar/tomorrow.png)<br>Calendar Tomorrow |  |  |  |  |

<p><strong>GitHub Contributions</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/lilac/github/plugin.png)<br>GitHub Contributions | ![](icons/lilac/github/count.png)<br>Contribution Count | ![](icons/lilac/github/graph.png)<br>Contribution Graph | ![](icons/lilac/github/overview.png)<br>GitHub Overview | ![](icons/lilac/github/streak.png)<br>Contribution Streak |

<p><strong>Media Canvas</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/lilac/media/plugin.png)<br>Media Canvas | ![](icons/lilac/media/tile.png)<br>Canvas Tile |

<p><strong>Image Key</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/lilac/image_key/plugin.png)<br>Image Key | ![](icons/lilac/image_key/image.png)<br>Image Key |

<p><strong>Audio Switcher</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/lilac/audio/plugin.png)<br>Audio Switcher | ![](icons/lilac/audio/cycle.png)<br>Cycle Outputs | ![](icons/lilac/audio/input.png)<br>Select Microphone | ![](icons/lilac/audio/lock.png)<br>Microphone Lock | ![](icons/lilac/audio/output.png)<br>Select Output |
| ![](icons/lilac/audio/profile.png)<br>Audio Profile | ![](icons/lilac/audio/status.png)<br>Audio Status | ![](icons/lilac/audio/toggle.png)<br>Headphones ↔ Speakers |  |  |

<p><strong>AI Usage Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/lilac/ai_usage/plugin.png)<br>AI Usage Monitor | ![](icons/lilac/ai_usage/countdown.png)<br>Codex Reset Countdown | ![](icons/lilac/ai_usage/dual.png)<br>Codex Dual Limits | ![](icons/lilac/ai_usage/overview.png)<br>Codex Usage Overview | ![](icons/lilac/ai_usage/single.png)<br>Codex Single Limit |

<p><strong>Spotify Now Playing</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/lilac/spotify/plugin.png)<br>Spotify Now Playing | ![](icons/lilac/spotify/track.png)<br>Now Playing |

<p><strong>RGB Controller</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/lilac/rgb/plugin.png)<br>RGB Controller | ![](icons/lilac/rgb/brightness.png)<br>RGB Brightness | ![](icons/lilac/rgb/effect.png)<br>RGB Effect | ![](icons/lilac/rgb/preset.png)<br>RGB Color | ![](icons/lilac/rgb/toggle.png)<br>RGB Power |

<p><strong>Applications</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/assistant.png)<br>assistant | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/assistant.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/automation.png)<br>automation | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/automation.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/books.png)<br>books | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/books.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/browser.png)<br>browser | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/browser.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/calculator.png)<br>calculator | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/calculator.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/calendar.png)<br>calendar | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/calendar.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/camera.png)<br>camera | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/camera.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/chrome.png)<br>chrome | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/chrome.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/clock.png)<br>clock | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/clock.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/cloud.png)<br>cloud | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/cloud.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/code.png)<br>code | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/code.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/discord.png)<br>discord | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/discord.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/docker.png)<br>docker | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/docker.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/download.png)<br>download | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/download.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/files.png)<br>files | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/files.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/finder.png)<br>finder | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/finder.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/firefox.png)<br>firefox | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/firefox.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/focus.png)<br>focus | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/focus.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/game.png)<br>game | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/game.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/github.png)<br>github | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/github.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/lock.png)<br>lock | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/lock.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/mail.png)<br>mail | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/mail.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/maps.png)<br>maps | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/maps.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/messages.png)<br>messages | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/messages.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/music.png)<br>music | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/music.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/notes.png)<br>notes | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/notes.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/obs.png)<br>obs | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/obs.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/photos.png)<br>photos | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/photos.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/podcasts.png)<br>podcasts | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/podcasts.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/reminders.png)<br>reminders | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/reminders.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/safari.png)<br>safari | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/safari.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/search.png)<br>search | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/search.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/siri.png)<br>siri | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/siri.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/slack.png)<br>slack | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/slack.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/smart-home.png)<br>smart home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/smart-home.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/spotify.png)<br>spotify | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/spotify.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/telegram.png)<br>telegram | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/telegram.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/terminal.png)<br>terminal | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/terminal.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/tools.png)<br>tools | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/tools.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/trash.png)<br>trash | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/trash.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/upload.png)<br>upload | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/upload.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/video.png)<br>video | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/video.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/vscode.png)<br>vscode | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/vscode.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/weather.png)<br>weather | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/weather.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/youtube.png)<br>youtube | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/youtube.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/zoom.png)<br>zoom | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/apps/zoom.gif) |

<p><strong>Devices and status</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/bandwidth.png)<br>bandwidth | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/bandwidth.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/battery.png)<br>battery | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/battery.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/bluetooth.png)<br>bluetooth | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/bluetooth.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/cpu.png)<br>cpu | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/cpu.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/headphones.png)<br>headphones | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/headphones.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/memory.png)<br>memory | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/memory.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/mic.png)<br>mic | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/mic.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/monitor.png)<br>monitor | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/monitor.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/network.png)<br>network | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/network.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/power-off.png)<br>power off | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/power-off.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/power-on.png)<br>power on | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/power-on.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/server.png)<br>server | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/server.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/settings.png)<br>settings | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/settings.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/speaker.png)<br>speaker | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/speaker.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/thermometer.png)<br>thermometer | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/thermometer.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/vpn-off.png)<br>vpn off | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/vpn-off.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/vpn-on.png)<br>vpn on | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/vpn-on.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/wifi.png)<br>wifi | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/wifi.gif) |

<p><strong>Folders</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-apps.png)<br>folder apps | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-apps.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-audio.png)<br>folder audio | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-audio.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-automation.png)<br>folder automation | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-automation.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-battery.png)<br>folder battery | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-battery.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-calendar.png)<br>folder calendar | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-calendar.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-dev.png)<br>folder dev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-dev.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-games.png)<br>folder games | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-games.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-home.png)<br>folder home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-home.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-media.png)<br>folder media | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-media.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-network.png)<br>folder network | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-network.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-security.png)<br>folder security | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-security.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-server.png)<br>folder server | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-server.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-study.png)<br>folder study | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-study.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-system.png)<br>folder system | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-system.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-work.png)<br>folder work | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/folders/folder-work.gif) |  |  |

<p><strong>Navigation</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/back-compact.png)<br>back compact | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/back-compact.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/back.png)<br>back | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/back.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/down.png)<br>down | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/down.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/folder-open.png)<br>folder open | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/folder-open.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/home.png)<br>home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/home.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/menu.png)<br>menu | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/menu.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/page-next.png)<br>page next | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/page-next.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/page-prev.png)<br>page prev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/page-prev.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/scene-grid.png)<br>scene grid | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/scene-grid.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/scene-next.png)<br>scene next | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/scene-next.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/scene-prev.png)<br>scene prev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/scene-prev.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/up.png)<br>up | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/navigation/up.gif) |

|   |
|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icon.png)<br>Pack emblem |

### Blue

<p><strong>Weather</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/blue/weather/plugin.png)<br>Weather | ![](icons/blue/weather/carousel.png)<br>Weather Carousel | ![](icons/blue/weather/current.png)<br>Current Weather | ![](icons/blue/weather/forecast.png)<br>Forecast | ![](icons/blue/weather/metric.png)<br>Weather Metric |
| ![](icons/blue/weather/overview.png)<br>Weather Overview |  |  |  |  |

<p><strong>Battery Monitor</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/blue/battery/plugin.png)<br>Battery Monitor | ![](icons/blue/battery/carousel.png)<br>Battery Carousel | ![](icons/blue/battery/device.png)<br>Battery Device | ![](icons/blue/battery/overview.png)<br>Battery Overview |

<p><strong>System Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/blue/system/plugin.png)<br>System Monitor | ![](icons/blue/system/carousel.png)<br>Metric Carousel | ![](icons/blue/system/graph.png)<br>Metric Graph | ![](icons/blue/system/metric.png)<br>System Metric | ![](icons/blue/system/overview.png)<br>System Overview |

<p><strong>Activity Tracker</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/blue/activity/plugin.png)<br>Activity Tracker | ![](icons/blue/activity/application.png)<br>Application Time | ![](icons/blue/activity/control.png)<br>Activity Control | ![](icons/blue/activity/goal.png)<br>Activity Goal | ![](icons/blue/activity/graph.png)<br>Activity Graph |
| ![](icons/blue/activity/time.png)<br>Activity Time |  |  |  |  |

<p><strong>Calendar</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/blue/calendar/plugin.png)<br>Calendar | ![](icons/blue/calendar/next.png)<br>Next Event | ![](icons/blue/calendar/overview.png)<br>Calendar Overview | ![](icons/blue/calendar/reminders.png)<br>Reminders Due | ![](icons/blue/calendar/today.png)<br>Calendar Today |
| ![](icons/blue/calendar/tomorrow.png)<br>Calendar Tomorrow |  |  |  |  |

<p><strong>GitHub Contributions</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/blue/github/plugin.png)<br>GitHub Contributions | ![](icons/blue/github/count.png)<br>Contribution Count | ![](icons/blue/github/graph.png)<br>Contribution Graph | ![](icons/blue/github/overview.png)<br>GitHub Overview | ![](icons/blue/github/streak.png)<br>Contribution Streak |

<p><strong>Media Canvas</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/blue/media/plugin.png)<br>Media Canvas | ![](icons/blue/media/tile.png)<br>Canvas Tile |

<p><strong>Image Key</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/blue/image_key/plugin.png)<br>Image Key | ![](icons/blue/image_key/image.png)<br>Image Key |

<p><strong>Audio Switcher</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/blue/audio/plugin.png)<br>Audio Switcher | ![](icons/blue/audio/cycle.png)<br>Cycle Outputs | ![](icons/blue/audio/input.png)<br>Select Microphone | ![](icons/blue/audio/lock.png)<br>Microphone Lock | ![](icons/blue/audio/output.png)<br>Select Output |
| ![](icons/blue/audio/profile.png)<br>Audio Profile | ![](icons/blue/audio/status.png)<br>Audio Status | ![](icons/blue/audio/toggle.png)<br>Headphones ↔ Speakers |  |  |

<p><strong>AI Usage Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/blue/ai_usage/plugin.png)<br>AI Usage Monitor | ![](icons/blue/ai_usage/countdown.png)<br>Codex Reset Countdown | ![](icons/blue/ai_usage/dual.png)<br>Codex Dual Limits | ![](icons/blue/ai_usage/overview.png)<br>Codex Usage Overview | ![](icons/blue/ai_usage/single.png)<br>Codex Single Limit |

<p><strong>Spotify Now Playing</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/blue/spotify/plugin.png)<br>Spotify Now Playing | ![](icons/blue/spotify/track.png)<br>Now Playing |

<p><strong>RGB Controller</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/blue/rgb/plugin.png)<br>RGB Controller | ![](icons/blue/rgb/brightness.png)<br>RGB Brightness | ![](icons/blue/rgb/effect.png)<br>RGB Effect | ![](icons/blue/rgb/preset.png)<br>RGB Color | ![](icons/blue/rgb/toggle.png)<br>RGB Power |

<p><strong>Applications</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/assistant.png)<br>assistant | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/assistant.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/automation.png)<br>automation | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/automation.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/books.png)<br>books | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/books.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/browser.png)<br>browser | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/browser.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/calculator.png)<br>calculator | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/calculator.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/calendar.png)<br>calendar | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/calendar.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/camera.png)<br>camera | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/camera.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/chrome.png)<br>chrome | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/chrome.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/clock.png)<br>clock | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/clock.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/cloud.png)<br>cloud | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/cloud.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/code.png)<br>code | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/code.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/discord.png)<br>discord | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/discord.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/docker.png)<br>docker | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/docker.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/download.png)<br>download | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/download.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/files.png)<br>files | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/files.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/finder.png)<br>finder | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/finder.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/firefox.png)<br>firefox | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/firefox.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/focus.png)<br>focus | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/focus.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/game.png)<br>game | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/game.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/github.png)<br>github | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/github.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/lock.png)<br>lock | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/lock.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/mail.png)<br>mail | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/mail.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/maps.png)<br>maps | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/maps.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/messages.png)<br>messages | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/messages.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/music.png)<br>music | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/music.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/notes.png)<br>notes | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/notes.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/obs.png)<br>obs | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/obs.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/photos.png)<br>photos | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/photos.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/podcasts.png)<br>podcasts | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/podcasts.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/reminders.png)<br>reminders | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/reminders.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/safari.png)<br>safari | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/safari.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/search.png)<br>search | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/search.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/siri.png)<br>siri | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/siri.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/slack.png)<br>slack | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/slack.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/smart-home.png)<br>smart home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/smart-home.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/spotify.png)<br>spotify | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/spotify.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/telegram.png)<br>telegram | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/telegram.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/terminal.png)<br>terminal | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/terminal.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/tools.png)<br>tools | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/tools.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/trash.png)<br>trash | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/trash.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/upload.png)<br>upload | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/upload.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/video.png)<br>video | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/video.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/vscode.png)<br>vscode | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/vscode.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/weather.png)<br>weather | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/weather.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/youtube.png)<br>youtube | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/youtube.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/zoom.png)<br>zoom | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/apps/zoom.gif) |

<p><strong>Devices and status</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/bandwidth.png)<br>bandwidth | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/bandwidth.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/battery.png)<br>battery | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/battery.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/bluetooth.png)<br>bluetooth | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/bluetooth.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/cpu.png)<br>cpu | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/cpu.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/headphones.png)<br>headphones | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/headphones.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/memory.png)<br>memory | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/memory.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/mic.png)<br>mic | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/mic.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/monitor.png)<br>monitor | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/monitor.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/network.png)<br>network | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/network.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/power-off.png)<br>power off | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/power-off.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/power-on.png)<br>power on | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/power-on.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/server.png)<br>server | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/server.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/settings.png)<br>settings | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/settings.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/speaker.png)<br>speaker | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/speaker.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/thermometer.png)<br>thermometer | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/thermometer.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/vpn-off.png)<br>vpn off | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/vpn-off.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/vpn-on.png)<br>vpn on | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/vpn-on.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/wifi.png)<br>wifi | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/wifi.gif) |

<p><strong>Folders</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-apps.png)<br>folder apps | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-apps.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-audio.png)<br>folder audio | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-audio.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-automation.png)<br>folder automation | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-automation.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-battery.png)<br>folder battery | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-battery.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-calendar.png)<br>folder calendar | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-calendar.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-dev.png)<br>folder dev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-dev.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-games.png)<br>folder games | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-games.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-home.png)<br>folder home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-home.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-media.png)<br>folder media | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-media.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-network.png)<br>folder network | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-network.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-security.png)<br>folder security | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-security.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-server.png)<br>folder server | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-server.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-study.png)<br>folder study | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-study.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-system.png)<br>folder system | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-system.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-work.png)<br>folder work | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/folders/folder-work.gif) |  |  |

<p><strong>Navigation</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/back-compact.png)<br>back compact | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/back-compact.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/back.png)<br>back | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/back.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/down.png)<br>down | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/down.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/folder-open.png)<br>folder open | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/folder-open.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/home.png)<br>home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/home.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/menu.png)<br>menu | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/menu.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/page-next.png)<br>page next | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/page-next.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/page-prev.png)<br>page prev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/page-prev.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/scene-grid.png)<br>scene grid | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/scene-grid.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/scene-next.png)<br>scene next | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/scene-next.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/scene-prev.png)<br>scene prev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/scene-prev.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/up.png)<br>up | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/navigation/up.gif) |

|   |
|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icon.png)<br>Pack emblem |

### Pink

<p><strong>Weather</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/pink/weather/plugin.png)<br>Weather | ![](icons/pink/weather/carousel.png)<br>Weather Carousel | ![](icons/pink/weather/current.png)<br>Current Weather | ![](icons/pink/weather/forecast.png)<br>Forecast | ![](icons/pink/weather/metric.png)<br>Weather Metric |
| ![](icons/pink/weather/overview.png)<br>Weather Overview |  |  |  |  |

<p><strong>Battery Monitor</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/pink/battery/plugin.png)<br>Battery Monitor | ![](icons/pink/battery/carousel.png)<br>Battery Carousel | ![](icons/pink/battery/device.png)<br>Battery Device | ![](icons/pink/battery/overview.png)<br>Battery Overview |

<p><strong>System Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/pink/system/plugin.png)<br>System Monitor | ![](icons/pink/system/carousel.png)<br>Metric Carousel | ![](icons/pink/system/graph.png)<br>Metric Graph | ![](icons/pink/system/metric.png)<br>System Metric | ![](icons/pink/system/overview.png)<br>System Overview |

<p><strong>Activity Tracker</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/pink/activity/plugin.png)<br>Activity Tracker | ![](icons/pink/activity/application.png)<br>Application Time | ![](icons/pink/activity/control.png)<br>Activity Control | ![](icons/pink/activity/goal.png)<br>Activity Goal | ![](icons/pink/activity/graph.png)<br>Activity Graph |
| ![](icons/pink/activity/time.png)<br>Activity Time |  |  |  |  |

<p><strong>Calendar</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/pink/calendar/plugin.png)<br>Calendar | ![](icons/pink/calendar/next.png)<br>Next Event | ![](icons/pink/calendar/overview.png)<br>Calendar Overview | ![](icons/pink/calendar/reminders.png)<br>Reminders Due | ![](icons/pink/calendar/today.png)<br>Calendar Today |
| ![](icons/pink/calendar/tomorrow.png)<br>Calendar Tomorrow |  |  |  |  |

<p><strong>GitHub Contributions</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/pink/github/plugin.png)<br>GitHub Contributions | ![](icons/pink/github/count.png)<br>Contribution Count | ![](icons/pink/github/graph.png)<br>Contribution Graph | ![](icons/pink/github/overview.png)<br>GitHub Overview | ![](icons/pink/github/streak.png)<br>Contribution Streak |

<p><strong>Media Canvas</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/pink/media/plugin.png)<br>Media Canvas | ![](icons/pink/media/tile.png)<br>Canvas Tile |

<p><strong>Image Key</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/pink/image_key/plugin.png)<br>Image Key | ![](icons/pink/image_key/image.png)<br>Image Key |

<p><strong>Audio Switcher</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/pink/audio/plugin.png)<br>Audio Switcher | ![](icons/pink/audio/cycle.png)<br>Cycle Outputs | ![](icons/pink/audio/input.png)<br>Select Microphone | ![](icons/pink/audio/lock.png)<br>Microphone Lock | ![](icons/pink/audio/output.png)<br>Select Output |
| ![](icons/pink/audio/profile.png)<br>Audio Profile | ![](icons/pink/audio/status.png)<br>Audio Status | ![](icons/pink/audio/toggle.png)<br>Headphones ↔ Speakers |  |  |

<p><strong>AI Usage Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/pink/ai_usage/plugin.png)<br>AI Usage Monitor | ![](icons/pink/ai_usage/countdown.png)<br>Codex Reset Countdown | ![](icons/pink/ai_usage/dual.png)<br>Codex Dual Limits | ![](icons/pink/ai_usage/overview.png)<br>Codex Usage Overview | ![](icons/pink/ai_usage/single.png)<br>Codex Single Limit |

<p><strong>Spotify Now Playing</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/pink/spotify/plugin.png)<br>Spotify Now Playing | ![](icons/pink/spotify/track.png)<br>Now Playing |

<p><strong>RGB Controller</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/pink/rgb/plugin.png)<br>RGB Controller | ![](icons/pink/rgb/brightness.png)<br>RGB Brightness | ![](icons/pink/rgb/effect.png)<br>RGB Effect | ![](icons/pink/rgb/preset.png)<br>RGB Color | ![](icons/pink/rgb/toggle.png)<br>RGB Power |

<p><strong>Applications</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/assistant.png)<br>assistant | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/assistant.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/automation.png)<br>automation | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/automation.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/books.png)<br>books | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/books.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/browser.png)<br>browser | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/browser.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/calculator.png)<br>calculator | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/calculator.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/calendar.png)<br>calendar | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/calendar.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/camera.png)<br>camera | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/camera.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/chrome.png)<br>chrome | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/chrome.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/clock.png)<br>clock | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/clock.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/cloud.png)<br>cloud | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/cloud.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/code.png)<br>code | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/code.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/discord.png)<br>discord | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/discord.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/docker.png)<br>docker | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/docker.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/download.png)<br>download | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/download.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/files.png)<br>files | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/files.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/finder.png)<br>finder | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/finder.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/firefox.png)<br>firefox | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/firefox.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/focus.png)<br>focus | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/focus.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/game.png)<br>game | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/game.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/github.png)<br>github | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/github.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/lock.png)<br>lock | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/lock.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/mail.png)<br>mail | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/mail.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/maps.png)<br>maps | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/maps.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/messages.png)<br>messages | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/messages.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/music.png)<br>music | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/music.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/notes.png)<br>notes | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/notes.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/obs.png)<br>obs | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/obs.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/photos.png)<br>photos | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/photos.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/podcasts.png)<br>podcasts | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/podcasts.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/reminders.png)<br>reminders | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/reminders.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/safari.png)<br>safari | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/safari.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/search.png)<br>search | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/search.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/siri.png)<br>siri | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/siri.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/slack.png)<br>slack | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/slack.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/smart-home.png)<br>smart home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/smart-home.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/spotify.png)<br>spotify | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/spotify.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/telegram.png)<br>telegram | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/telegram.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/terminal.png)<br>terminal | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/terminal.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/tools.png)<br>tools | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/tools.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/trash.png)<br>trash | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/trash.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/upload.png)<br>upload | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/upload.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/video.png)<br>video | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/video.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/vscode.png)<br>vscode | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/vscode.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/weather.png)<br>weather | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/weather.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/youtube.png)<br>youtube | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/youtube.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/zoom.png)<br>zoom | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/apps/zoom.gif) |

<p><strong>Devices and status</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/bandwidth.png)<br>bandwidth | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/bandwidth.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/battery.png)<br>battery | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/battery.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/bluetooth.png)<br>bluetooth | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/bluetooth.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/cpu.png)<br>cpu | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/cpu.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/headphones.png)<br>headphones | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/headphones.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/memory.png)<br>memory | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/memory.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/mic.png)<br>mic | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/mic.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/monitor.png)<br>monitor | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/monitor.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/network.png)<br>network | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/network.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/power-off.png)<br>power off | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/power-off.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/power-on.png)<br>power on | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/power-on.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/server.png)<br>server | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/server.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/settings.png)<br>settings | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/settings.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/speaker.png)<br>speaker | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/speaker.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/thermometer.png)<br>thermometer | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/thermometer.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/vpn-off.png)<br>vpn off | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/vpn-off.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/vpn-on.png)<br>vpn on | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/vpn-on.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/wifi.png)<br>wifi | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/wifi.gif) |

<p><strong>Folders</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-apps.png)<br>folder apps | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-apps.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-audio.png)<br>folder audio | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-audio.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-automation.png)<br>folder automation | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-automation.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-battery.png)<br>folder battery | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-battery.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-calendar.png)<br>folder calendar | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-calendar.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-dev.png)<br>folder dev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-dev.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-games.png)<br>folder games | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-games.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-home.png)<br>folder home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-home.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-media.png)<br>folder media | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-media.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-network.png)<br>folder network | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-network.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-security.png)<br>folder security | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-security.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-server.png)<br>folder server | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-server.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-study.png)<br>folder study | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-study.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-system.png)<br>folder system | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-system.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-work.png)<br>folder work | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/folders/folder-work.gif) |  |  |

<p><strong>Navigation</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/back-compact.png)<br>back compact | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/back-compact.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/back.png)<br>back | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/back.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/down.png)<br>down | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/down.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/folder-open.png)<br>folder open | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/folder-open.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/home.png)<br>home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/home.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/menu.png)<br>menu | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/menu.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/page-next.png)<br>page next | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/page-next.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/page-prev.png)<br>page prev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/page-prev.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/scene-grid.png)<br>scene grid | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/scene-grid.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/scene-next.png)<br>scene next | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/scene-next.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/scene-prev.png)<br>scene prev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/scene-prev.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/up.png)<br>up | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/navigation/up.gif) |

|   |
|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icon.png)<br>Pack emblem |

### Red

<p><strong>Weather</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/red/weather/plugin.png)<br>Weather | ![](icons/red/weather/carousel.png)<br>Weather Carousel | ![](icons/red/weather/current.png)<br>Current Weather | ![](icons/red/weather/forecast.png)<br>Forecast | ![](icons/red/weather/metric.png)<br>Weather Metric |
| ![](icons/red/weather/overview.png)<br>Weather Overview |  |  |  |  |

<p><strong>Battery Monitor</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/red/battery/plugin.png)<br>Battery Monitor | ![](icons/red/battery/carousel.png)<br>Battery Carousel | ![](icons/red/battery/device.png)<br>Battery Device | ![](icons/red/battery/overview.png)<br>Battery Overview |

<p><strong>System Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/red/system/plugin.png)<br>System Monitor | ![](icons/red/system/carousel.png)<br>Metric Carousel | ![](icons/red/system/graph.png)<br>Metric Graph | ![](icons/red/system/metric.png)<br>System Metric | ![](icons/red/system/overview.png)<br>System Overview |

<p><strong>Activity Tracker</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/red/activity/plugin.png)<br>Activity Tracker | ![](icons/red/activity/application.png)<br>Application Time | ![](icons/red/activity/control.png)<br>Activity Control | ![](icons/red/activity/goal.png)<br>Activity Goal | ![](icons/red/activity/graph.png)<br>Activity Graph |
| ![](icons/red/activity/time.png)<br>Activity Time |  |  |  |  |

<p><strong>Calendar</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/red/calendar/plugin.png)<br>Calendar | ![](icons/red/calendar/next.png)<br>Next Event | ![](icons/red/calendar/overview.png)<br>Calendar Overview | ![](icons/red/calendar/reminders.png)<br>Reminders Due | ![](icons/red/calendar/today.png)<br>Calendar Today |
| ![](icons/red/calendar/tomorrow.png)<br>Calendar Tomorrow |  |  |  |  |

<p><strong>GitHub Contributions</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/red/github/plugin.png)<br>GitHub Contributions | ![](icons/red/github/count.png)<br>Contribution Count | ![](icons/red/github/graph.png)<br>Contribution Graph | ![](icons/red/github/overview.png)<br>GitHub Overview | ![](icons/red/github/streak.png)<br>Contribution Streak |

<p><strong>Media Canvas</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/red/media/plugin.png)<br>Media Canvas | ![](icons/red/media/tile.png)<br>Canvas Tile |

<p><strong>Image Key</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/red/image_key/plugin.png)<br>Image Key | ![](icons/red/image_key/image.png)<br>Image Key |

<p><strong>Audio Switcher</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/red/audio/plugin.png)<br>Audio Switcher | ![](icons/red/audio/cycle.png)<br>Cycle Outputs | ![](icons/red/audio/input.png)<br>Select Microphone | ![](icons/red/audio/lock.png)<br>Microphone Lock | ![](icons/red/audio/output.png)<br>Select Output |
| ![](icons/red/audio/profile.png)<br>Audio Profile | ![](icons/red/audio/status.png)<br>Audio Status | ![](icons/red/audio/toggle.png)<br>Headphones ↔ Speakers |  |  |

<p><strong>AI Usage Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/red/ai_usage/plugin.png)<br>AI Usage Monitor | ![](icons/red/ai_usage/countdown.png)<br>Codex Reset Countdown | ![](icons/red/ai_usage/dual.png)<br>Codex Dual Limits | ![](icons/red/ai_usage/overview.png)<br>Codex Usage Overview | ![](icons/red/ai_usage/single.png)<br>Codex Single Limit |

<p><strong>Spotify Now Playing</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/red/spotify/plugin.png)<br>Spotify Now Playing | ![](icons/red/spotify/track.png)<br>Now Playing |

<p><strong>RGB Controller</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/red/rgb/plugin.png)<br>RGB Controller | ![](icons/red/rgb/brightness.png)<br>RGB Brightness | ![](icons/red/rgb/effect.png)<br>RGB Effect | ![](icons/red/rgb/preset.png)<br>RGB Color | ![](icons/red/rgb/toggle.png)<br>RGB Power |

<p><strong>Applications</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/assistant.png)<br>assistant | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/assistant.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/automation.png)<br>automation | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/automation.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/books.png)<br>books | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/books.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/browser.png)<br>browser | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/browser.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/calculator.png)<br>calculator | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/calculator.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/calendar.png)<br>calendar | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/calendar.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/camera.png)<br>camera | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/camera.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/chrome.png)<br>chrome | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/chrome.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/clock.png)<br>clock | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/clock.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/cloud.png)<br>cloud | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/cloud.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/code.png)<br>code | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/code.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/discord.png)<br>discord | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/discord.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/docker.png)<br>docker | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/docker.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/download.png)<br>download | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/download.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/files.png)<br>files | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/files.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/finder.png)<br>finder | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/finder.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/firefox.png)<br>firefox | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/firefox.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/focus.png)<br>focus | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/focus.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/game.png)<br>game | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/game.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/github.png)<br>github | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/github.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/lock.png)<br>lock | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/lock.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/mail.png)<br>mail | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/mail.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/maps.png)<br>maps | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/maps.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/messages.png)<br>messages | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/messages.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/music.png)<br>music | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/music.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/notes.png)<br>notes | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/notes.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/obs.png)<br>obs | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/obs.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/photos.png)<br>photos | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/photos.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/podcasts.png)<br>podcasts | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/podcasts.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/reminders.png)<br>reminders | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/reminders.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/safari.png)<br>safari | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/safari.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/search.png)<br>search | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/search.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/siri.png)<br>siri | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/siri.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/slack.png)<br>slack | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/slack.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/smart-home.png)<br>smart home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/smart-home.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/spotify.png)<br>spotify | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/spotify.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/telegram.png)<br>telegram | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/telegram.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/terminal.png)<br>terminal | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/terminal.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/tools.png)<br>tools | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/tools.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/trash.png)<br>trash | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/trash.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/upload.png)<br>upload | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/upload.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/video.png)<br>video | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/video.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/vscode.png)<br>vscode | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/vscode.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/weather.png)<br>weather | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/weather.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/youtube.png)<br>youtube | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/youtube.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/zoom.png)<br>zoom | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/apps/zoom.gif) |

<p><strong>Devices and status</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/bandwidth.png)<br>bandwidth | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/bandwidth.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/battery.png)<br>battery | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/battery.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/bluetooth.png)<br>bluetooth | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/bluetooth.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/cpu.png)<br>cpu | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/cpu.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/headphones.png)<br>headphones | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/headphones.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/memory.png)<br>memory | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/memory.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/mic.png)<br>mic | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/mic.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/monitor.png)<br>monitor | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/monitor.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/network.png)<br>network | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/network.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/power-off.png)<br>power off | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/power-off.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/power-on.png)<br>power on | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/power-on.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/server.png)<br>server | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/server.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/settings.png)<br>settings | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/settings.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/speaker.png)<br>speaker | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/speaker.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/thermometer.png)<br>thermometer | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/thermometer.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/vpn-off.png)<br>vpn off | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/vpn-off.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/vpn-on.png)<br>vpn on | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/vpn-on.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/wifi.png)<br>wifi | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/wifi.gif) |

<p><strong>Folders</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-apps.png)<br>folder apps | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-apps.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-audio.png)<br>folder audio | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-audio.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-automation.png)<br>folder automation | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-automation.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-battery.png)<br>folder battery | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-battery.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-calendar.png)<br>folder calendar | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-calendar.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-dev.png)<br>folder dev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-dev.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-games.png)<br>folder games | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-games.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-home.png)<br>folder home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-home.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-media.png)<br>folder media | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-media.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-network.png)<br>folder network | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-network.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-security.png)<br>folder security | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-security.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-server.png)<br>folder server | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-server.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-study.png)<br>folder study | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-study.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-system.png)<br>folder system | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-system.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-work.png)<br>folder work | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/folders/folder-work.gif) |  |  |

<p><strong>Navigation</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/back-compact.png)<br>back compact | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/back-compact.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/back.png)<br>back | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/back.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/down.png)<br>down | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/down.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/folder-open.png)<br>folder open | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/folder-open.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/home.png)<br>home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/home.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/menu.png)<br>menu | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/menu.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/page-next.png)<br>page next | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/page-next.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/page-prev.png)<br>page prev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/page-prev.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/scene-grid.png)<br>scene grid | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/scene-grid.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/scene-next.png)<br>scene next | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/scene-next.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/scene-prev.png)<br>scene prev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/scene-prev.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/up.png)<br>up | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/navigation/up.gif) |

|   |
|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icon.png)<br>Pack emblem |

### Green

<p><strong>Weather</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/green/weather/plugin.png)<br>Weather | ![](icons/green/weather/carousel.png)<br>Weather Carousel | ![](icons/green/weather/current.png)<br>Current Weather | ![](icons/green/weather/forecast.png)<br>Forecast | ![](icons/green/weather/metric.png)<br>Weather Metric |
| ![](icons/green/weather/overview.png)<br>Weather Overview |  |  |  |  |

<p><strong>Battery Monitor</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/green/battery/plugin.png)<br>Battery Monitor | ![](icons/green/battery/carousel.png)<br>Battery Carousel | ![](icons/green/battery/device.png)<br>Battery Device | ![](icons/green/battery/overview.png)<br>Battery Overview |

<p><strong>System Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/green/system/plugin.png)<br>System Monitor | ![](icons/green/system/carousel.png)<br>Metric Carousel | ![](icons/green/system/graph.png)<br>Metric Graph | ![](icons/green/system/metric.png)<br>System Metric | ![](icons/green/system/overview.png)<br>System Overview |

<p><strong>Activity Tracker</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/green/activity/plugin.png)<br>Activity Tracker | ![](icons/green/activity/application.png)<br>Application Time | ![](icons/green/activity/control.png)<br>Activity Control | ![](icons/green/activity/goal.png)<br>Activity Goal | ![](icons/green/activity/graph.png)<br>Activity Graph |
| ![](icons/green/activity/time.png)<br>Activity Time |  |  |  |  |

<p><strong>Calendar</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/green/calendar/plugin.png)<br>Calendar | ![](icons/green/calendar/next.png)<br>Next Event | ![](icons/green/calendar/overview.png)<br>Calendar Overview | ![](icons/green/calendar/reminders.png)<br>Reminders Due | ![](icons/green/calendar/today.png)<br>Calendar Today |
| ![](icons/green/calendar/tomorrow.png)<br>Calendar Tomorrow |  |  |  |  |

<p><strong>GitHub Contributions</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/green/github/plugin.png)<br>GitHub Contributions | ![](icons/green/github/count.png)<br>Contribution Count | ![](icons/green/github/graph.png)<br>Contribution Graph | ![](icons/green/github/overview.png)<br>GitHub Overview | ![](icons/green/github/streak.png)<br>Contribution Streak |

<p><strong>Media Canvas</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/green/media/plugin.png)<br>Media Canvas | ![](icons/green/media/tile.png)<br>Canvas Tile |

<p><strong>Image Key</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/green/image_key/plugin.png)<br>Image Key | ![](icons/green/image_key/image.png)<br>Image Key |

<p><strong>Audio Switcher</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/green/audio/plugin.png)<br>Audio Switcher | ![](icons/green/audio/cycle.png)<br>Cycle Outputs | ![](icons/green/audio/input.png)<br>Select Microphone | ![](icons/green/audio/lock.png)<br>Microphone Lock | ![](icons/green/audio/output.png)<br>Select Output |
| ![](icons/green/audio/profile.png)<br>Audio Profile | ![](icons/green/audio/status.png)<br>Audio Status | ![](icons/green/audio/toggle.png)<br>Headphones ↔ Speakers |  |  |

<p><strong>AI Usage Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/green/ai_usage/plugin.png)<br>AI Usage Monitor | ![](icons/green/ai_usage/countdown.png)<br>Codex Reset Countdown | ![](icons/green/ai_usage/dual.png)<br>Codex Dual Limits | ![](icons/green/ai_usage/overview.png)<br>Codex Usage Overview | ![](icons/green/ai_usage/single.png)<br>Codex Single Limit |

<p><strong>Spotify Now Playing</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/green/spotify/plugin.png)<br>Spotify Now Playing | ![](icons/green/spotify/track.png)<br>Now Playing |

<p><strong>RGB Controller</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/green/rgb/plugin.png)<br>RGB Controller | ![](icons/green/rgb/brightness.png)<br>RGB Brightness | ![](icons/green/rgb/effect.png)<br>RGB Effect | ![](icons/green/rgb/preset.png)<br>RGB Color | ![](icons/green/rgb/toggle.png)<br>RGB Power |

<p><strong>Applications</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/assistant.png)<br>assistant | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/assistant.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/automation.png)<br>automation | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/automation.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/books.png)<br>books | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/books.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/browser.png)<br>browser | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/browser.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/calculator.png)<br>calculator | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/calculator.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/calendar.png)<br>calendar | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/calendar.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/camera.png)<br>camera | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/camera.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/chrome.png)<br>chrome | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/chrome.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/clock.png)<br>clock | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/clock.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/cloud.png)<br>cloud | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/cloud.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/code.png)<br>code | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/code.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/discord.png)<br>discord | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/discord.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/docker.png)<br>docker | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/docker.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/download.png)<br>download | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/download.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/files.png)<br>files | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/files.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/finder.png)<br>finder | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/finder.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/firefox.png)<br>firefox | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/firefox.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/focus.png)<br>focus | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/focus.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/game.png)<br>game | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/game.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/github.png)<br>github | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/github.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/lock.png)<br>lock | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/lock.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/mail.png)<br>mail | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/mail.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/maps.png)<br>maps | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/maps.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/messages.png)<br>messages | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/messages.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/music.png)<br>music | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/music.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/notes.png)<br>notes | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/notes.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/obs.png)<br>obs | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/obs.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/photos.png)<br>photos | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/photos.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/podcasts.png)<br>podcasts | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/podcasts.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/reminders.png)<br>reminders | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/reminders.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/safari.png)<br>safari | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/safari.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/search.png)<br>search | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/search.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/siri.png)<br>siri | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/siri.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/slack.png)<br>slack | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/slack.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/smart-home.png)<br>smart home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/smart-home.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/spotify.png)<br>spotify | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/spotify.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/telegram.png)<br>telegram | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/telegram.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/terminal.png)<br>terminal | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/terminal.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/tools.png)<br>tools | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/tools.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/trash.png)<br>trash | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/trash.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/upload.png)<br>upload | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/upload.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/video.png)<br>video | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/video.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/vscode.png)<br>vscode | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/vscode.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/weather.png)<br>weather | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/weather.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/youtube.png)<br>youtube | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/youtube.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/zoom.png)<br>zoom | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/apps/zoom.gif) |

<p><strong>Devices and status</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/bandwidth.png)<br>bandwidth | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/bandwidth.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/battery.png)<br>battery | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/battery.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/bluetooth.png)<br>bluetooth | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/bluetooth.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/cpu.png)<br>cpu | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/cpu.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/headphones.png)<br>headphones | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/headphones.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/memory.png)<br>memory | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/memory.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/mic.png)<br>mic | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/mic.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/monitor.png)<br>monitor | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/monitor.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/network.png)<br>network | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/network.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/power-off.png)<br>power off | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/power-off.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/power-on.png)<br>power on | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/power-on.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/server.png)<br>server | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/server.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/settings.png)<br>settings | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/settings.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/speaker.png)<br>speaker | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/speaker.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/thermometer.png)<br>thermometer | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/thermometer.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/vpn-off.png)<br>vpn off | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/vpn-off.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/vpn-on.png)<br>vpn on | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/vpn-on.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/wifi.png)<br>wifi | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/wifi.gif) |

<p><strong>Folders</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-apps.png)<br>folder apps | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-apps.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-audio.png)<br>folder audio | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-audio.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-automation.png)<br>folder automation | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-automation.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-battery.png)<br>folder battery | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-battery.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-calendar.png)<br>folder calendar | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-calendar.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-dev.png)<br>folder dev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-dev.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-games.png)<br>folder games | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-games.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-home.png)<br>folder home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-home.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-media.png)<br>folder media | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-media.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-network.png)<br>folder network | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-network.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-security.png)<br>folder security | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-security.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-server.png)<br>folder server | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-server.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-study.png)<br>folder study | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-study.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-system.png)<br>folder system | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-system.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-work.png)<br>folder work | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/folders/folder-work.gif) |  |  |

<p><strong>Navigation</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/back-compact.png)<br>back compact | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/back-compact.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/back.png)<br>back | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/back.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/down.png)<br>down | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/down.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/folder-open.png)<br>folder open | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/folder-open.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/home.png)<br>home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/home.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/menu.png)<br>menu | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/menu.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/page-next.png)<br>page next | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/page-next.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/page-prev.png)<br>page prev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/page-prev.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/scene-grid.png)<br>scene grid | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/scene-grid.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/scene-next.png)<br>scene next | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/scene-next.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/scene-prev.png)<br>scene prev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/scene-prev.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/up.png)<br>up | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/navigation/up.gif) |

|   |
|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icon.png)<br>Pack emblem |

### White

<p><strong>Weather</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/white/weather/plugin.png)<br>Weather | ![](icons/white/weather/carousel.png)<br>Weather Carousel | ![](icons/white/weather/current.png)<br>Current Weather | ![](icons/white/weather/forecast.png)<br>Forecast | ![](icons/white/weather/metric.png)<br>Weather Metric |
| ![](icons/white/weather/overview.png)<br>Weather Overview |  |  |  |  |

<p><strong>Battery Monitor</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/white/battery/plugin.png)<br>Battery Monitor | ![](icons/white/battery/carousel.png)<br>Battery Carousel | ![](icons/white/battery/device.png)<br>Battery Device | ![](icons/white/battery/overview.png)<br>Battery Overview |

<p><strong>System Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/white/system/plugin.png)<br>System Monitor | ![](icons/white/system/carousel.png)<br>Metric Carousel | ![](icons/white/system/graph.png)<br>Metric Graph | ![](icons/white/system/metric.png)<br>System Metric | ![](icons/white/system/overview.png)<br>System Overview |

<p><strong>Activity Tracker</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/white/activity/plugin.png)<br>Activity Tracker | ![](icons/white/activity/application.png)<br>Application Time | ![](icons/white/activity/control.png)<br>Activity Control | ![](icons/white/activity/goal.png)<br>Activity Goal | ![](icons/white/activity/graph.png)<br>Activity Graph |
| ![](icons/white/activity/time.png)<br>Activity Time |  |  |  |  |

<p><strong>Calendar</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/white/calendar/plugin.png)<br>Calendar | ![](icons/white/calendar/next.png)<br>Next Event | ![](icons/white/calendar/overview.png)<br>Calendar Overview | ![](icons/white/calendar/reminders.png)<br>Reminders Due | ![](icons/white/calendar/today.png)<br>Calendar Today |
| ![](icons/white/calendar/tomorrow.png)<br>Calendar Tomorrow |  |  |  |  |

<p><strong>GitHub Contributions</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/white/github/plugin.png)<br>GitHub Contributions | ![](icons/white/github/count.png)<br>Contribution Count | ![](icons/white/github/graph.png)<br>Contribution Graph | ![](icons/white/github/overview.png)<br>GitHub Overview | ![](icons/white/github/streak.png)<br>Contribution Streak |

<p><strong>Media Canvas</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/white/media/plugin.png)<br>Media Canvas | ![](icons/white/media/tile.png)<br>Canvas Tile |

<p><strong>Image Key</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/white/image_key/plugin.png)<br>Image Key | ![](icons/white/image_key/image.png)<br>Image Key |

<p><strong>Audio Switcher</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/white/audio/plugin.png)<br>Audio Switcher | ![](icons/white/audio/cycle.png)<br>Cycle Outputs | ![](icons/white/audio/input.png)<br>Select Microphone | ![](icons/white/audio/lock.png)<br>Microphone Lock | ![](icons/white/audio/output.png)<br>Select Output |
| ![](icons/white/audio/profile.png)<br>Audio Profile | ![](icons/white/audio/status.png)<br>Audio Status | ![](icons/white/audio/toggle.png)<br>Headphones ↔ Speakers |  |  |

<p><strong>AI Usage Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/white/ai_usage/plugin.png)<br>AI Usage Monitor | ![](icons/white/ai_usage/countdown.png)<br>Codex Reset Countdown | ![](icons/white/ai_usage/dual.png)<br>Codex Dual Limits | ![](icons/white/ai_usage/overview.png)<br>Codex Usage Overview | ![](icons/white/ai_usage/single.png)<br>Codex Single Limit |

<p><strong>Spotify Now Playing</strong></p>

|   |   |
|:-:|:-:|
| ![](icons/white/spotify/plugin.png)<br>Spotify Now Playing | ![](icons/white/spotify/track.png)<br>Now Playing |

<p><strong>RGB Controller</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](icons/white/rgb/plugin.png)<br>RGB Controller | ![](icons/white/rgb/brightness.png)<br>RGB Brightness | ![](icons/white/rgb/effect.png)<br>RGB Effect | ![](icons/white/rgb/preset.png)<br>RGB Color | ![](icons/white/rgb/toggle.png)<br>RGB Power |

<p><strong>Applications</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/assistant.png)<br>assistant | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/assistant.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/automation.png)<br>automation | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/automation.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/books.png)<br>books | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/books.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/browser.png)<br>browser | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/browser.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/calculator.png)<br>calculator | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/calculator.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/calendar.png)<br>calendar | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/calendar.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/camera.png)<br>camera | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/camera.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/chrome.png)<br>chrome | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/chrome.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/clock.png)<br>clock | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/clock.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/cloud.png)<br>cloud | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/cloud.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/code.png)<br>code | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/code.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/discord.png)<br>discord | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/discord.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/docker.png)<br>docker | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/docker.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/download.png)<br>download | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/download.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/files.png)<br>files | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/files.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/finder.png)<br>finder | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/finder.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/firefox.png)<br>firefox | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/firefox.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/focus.png)<br>focus | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/focus.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/game.png)<br>game | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/game.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/github.png)<br>github | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/github.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/lock.png)<br>lock | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/lock.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/mail.png)<br>mail | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/mail.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/maps.png)<br>maps | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/maps.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/messages.png)<br>messages | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/messages.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/music.png)<br>music | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/music.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/notes.png)<br>notes | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/notes.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/obs.png)<br>obs | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/obs.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/photos.png)<br>photos | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/photos.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/podcasts.png)<br>podcasts | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/podcasts.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/reminders.png)<br>reminders | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/reminders.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/safari.png)<br>safari | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/safari.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/search.png)<br>search | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/search.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/siri.png)<br>siri | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/siri.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/slack.png)<br>slack | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/slack.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/smart-home.png)<br>smart home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/smart-home.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/spotify.png)<br>spotify | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/spotify.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/telegram.png)<br>telegram | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/telegram.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/terminal.png)<br>terminal | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/terminal.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/tools.png)<br>tools | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/tools.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/trash.png)<br>trash | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/trash.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/upload.png)<br>upload | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/upload.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/video.png)<br>video | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/video.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/vscode.png)<br>vscode | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/vscode.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/weather.png)<br>weather | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/weather.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/youtube.png)<br>youtube | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/youtube.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/zoom.png)<br>zoom | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/apps/zoom.gif) |

<p><strong>Devices and status</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/bandwidth.png)<br>bandwidth | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/bandwidth.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/battery.png)<br>battery | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/battery.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/bluetooth.png)<br>bluetooth | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/bluetooth.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/cpu.png)<br>cpu | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/cpu.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/headphones.png)<br>headphones | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/headphones.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/memory.png)<br>memory | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/memory.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/mic.png)<br>mic | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/mic.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/monitor.png)<br>monitor | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/monitor.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/network.png)<br>network | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/network.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/power-off.png)<br>power off | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/power-off.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/power-on.png)<br>power on | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/power-on.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/server.png)<br>server | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/server.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/settings.png)<br>settings | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/settings.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/speaker.png)<br>speaker | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/speaker.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/thermometer.png)<br>thermometer | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/thermometer.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/vpn-off.png)<br>vpn off | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/vpn-off.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/vpn-on.png)<br>vpn on | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/vpn-on.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/wifi.png)<br>wifi | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/wifi.gif) |

<p><strong>Folders</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-apps.png)<br>folder apps | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-apps.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-audio.png)<br>folder audio | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-audio.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-automation.png)<br>folder automation | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-automation.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-battery.png)<br>folder battery | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-battery.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-calendar.png)<br>folder calendar | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-calendar.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-dev.png)<br>folder dev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-dev.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-games.png)<br>folder games | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-games.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-home.png)<br>folder home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-home.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-media.png)<br>folder media | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-media.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-network.png)<br>folder network | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-network.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-security.png)<br>folder security | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-security.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-server.png)<br>folder server | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-server.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-study.png)<br>folder study | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-study.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-system.png)<br>folder system | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-system.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-work.png)<br>folder work | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/folders/folder-work.gif) |  |  |

<p><strong>Navigation</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/back-compact.png)<br>back compact | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/back-compact.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/back.png)<br>back | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/back.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/down.png)<br>down | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/down.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/folder-open.png)<br>folder open | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/folder-open.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/home.png)<br>home | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/home.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/menu.png)<br>menu | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/menu.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/page-next.png)<br>page next | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/page-next.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/page-prev.png)<br>page prev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/page-prev.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/scene-grid.png)<br>scene grid | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/scene-grid.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/scene-next.png)<br>scene next | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/scene-next.gif) |
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/scene-prev.png)<br>scene prev | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/scene-prev.gif) | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/up.png)<br>up | ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/navigation/up.gif) |

|   |
|:-:|
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icon.png)<br>Pack emblem |

### Artwork bundled with the plugins

<p><strong>Weather</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](plugins/weather/com.theandreyzakharov.fifine.weather.sdPlugin/images/carousel.png)<br>Weather Carousel | ![](plugins/weather/com.theandreyzakharov.fifine.weather.sdPlugin/images/current.png)<br>Current Weather | ![](plugins/weather/com.theandreyzakharov.fifine.weather.sdPlugin/images/forecast.png)<br>Forecast | ![](plugins/weather/com.theandreyzakharov.fifine.weather.sdPlugin/images/metric.png)<br>Weather Metric | ![](plugins/weather/com.theandreyzakharov.fifine.weather.sdPlugin/images/overview.png)<br>Weather Overview |
| ![](plugins/weather/com.theandreyzakharov.fifine.weather.sdPlugin/images/plugin.png)<br>Weather |  |  |  |  |

<p><strong>Battery Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](plugins/battery/com.theandreyzakharov.fifine.battery.sdPlugin/images/carousel.png)<br>Battery Carousel | ![](plugins/battery/com.theandreyzakharov.fifine.battery.sdPlugin/images/device.png)<br>Battery Device | ![](plugins/battery/com.theandreyzakharov.fifine.battery.sdPlugin/images/overview-start.png)<br>overview-start | ![](plugins/battery/com.theandreyzakharov.fifine.battery.sdPlugin/images/overview.png)<br>Battery Overview | ![](plugins/battery/com.theandreyzakharov.fifine.battery.sdPlugin/images/plugin.png)<br>Battery Monitor |

<p><strong>System Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](plugins/system/com.theandreyzakharov.fifine.system.sdPlugin/images/carousel.png)<br>Metric Carousel | ![](plugins/system/com.theandreyzakharov.fifine.system.sdPlugin/images/graph.png)<br>Metric Graph | ![](plugins/system/com.theandreyzakharov.fifine.system.sdPlugin/images/metric.png)<br>System Metric | ![](plugins/system/com.theandreyzakharov.fifine.system.sdPlugin/images/overview.png)<br>System Overview | ![](plugins/system/com.theandreyzakharov.fifine.system.sdPlugin/images/plugin.png)<br>System Monitor |

<p><strong>Activity Tracker</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](plugins/activity/com.theandreyzakharov.fifine.activity.sdPlugin/images/application.png)<br>Application Time | ![](plugins/activity/com.theandreyzakharov.fifine.activity.sdPlugin/images/control.png)<br>Activity Control | ![](plugins/activity/com.theandreyzakharov.fifine.activity.sdPlugin/images/goal.png)<br>Activity Goal | ![](plugins/activity/com.theandreyzakharov.fifine.activity.sdPlugin/images/graph.png)<br>Activity Graph | ![](plugins/activity/com.theandreyzakharov.fifine.activity.sdPlugin/images/plugin.png)<br>Activity Tracker |
| ![](plugins/activity/com.theandreyzakharov.fifine.activity.sdPlugin/images/time.png)<br>Activity Time |  |  |  |  |

<p><strong>Calendar</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](plugins/calendar/com.theandreyzakharov.fifine.calendar.sdPlugin/images/next.png)<br>Next Event | ![](plugins/calendar/com.theandreyzakharov.fifine.calendar.sdPlugin/images/overview.png)<br>Calendar Overview | ![](plugins/calendar/com.theandreyzakharov.fifine.calendar.sdPlugin/images/plugin.png)<br>Calendar | ![](plugins/calendar/com.theandreyzakharov.fifine.calendar.sdPlugin/images/reminders.png)<br>Reminders Due | ![](plugins/calendar/com.theandreyzakharov.fifine.calendar.sdPlugin/images/today.png)<br>Calendar Today |
| ![](plugins/calendar/com.theandreyzakharov.fifine.calendar.sdPlugin/images/tomorrow.png)<br>Calendar Tomorrow |  |  |  |  |

<p><strong>GitHub Contributions</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](plugins/github/com.theandreyzakharov.fifine.github.sdPlugin/images/count.png)<br>Contribution Count | ![](plugins/github/com.theandreyzakharov.fifine.github.sdPlugin/images/graph.png)<br>Contribution Graph | ![](plugins/github/com.theandreyzakharov.fifine.github.sdPlugin/images/mark-github-16.svg)<br>mark-github-16 | ![](plugins/github/com.theandreyzakharov.fifine.github.sdPlugin/images/overview.png)<br>GitHub Overview | ![](plugins/github/com.theandreyzakharov.fifine.github.sdPlugin/images/plugin.png)<br>GitHub Contributions |
| ![](plugins/github/com.theandreyzakharov.fifine.github.sdPlugin/images/streak.png)<br>Contribution Streak |  |  |  |  |

<p><strong>Media Canvas</strong></p>

|   |   |
|:-:|:-:|
| ![](plugins/media/com.theandreyzakharov.fifine.media.sdPlugin/images/plugin.png)<br>Media Canvas | ![](plugins/media/com.theandreyzakharov.fifine.media.sdPlugin/images/tile.png)<br>Canvas Tile |

<p><strong>Image Key</strong></p>

|   |   |
|:-:|:-:|
| ![](plugins/image_key/com.theandreyzakharov.fifine.imagekey.sdPlugin/images/image.png)<br>Image Key | ![](plugins/image_key/com.theandreyzakharov.fifine.imagekey.sdPlugin/images/plugin.png)<br>Image Key |

<p><strong>Audio Switcher</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](plugins/audio/com.theandreyzakharov.fifine.audio.sdPlugin/images/cycle.png)<br>Cycle Outputs | ![](plugins/audio/com.theandreyzakharov.fifine.audio.sdPlugin/images/input.png)<br>Select Microphone | ![](plugins/audio/com.theandreyzakharov.fifine.audio.sdPlugin/images/lock.png)<br>Microphone Lock | ![](plugins/audio/com.theandreyzakharov.fifine.audio.sdPlugin/images/output.png)<br>Select Output | ![](plugins/audio/com.theandreyzakharov.fifine.audio.sdPlugin/images/plugin.png)<br>Audio Switcher |
| ![](plugins/audio/com.theandreyzakharov.fifine.audio.sdPlugin/images/profile.png)<br>Audio Profile | ![](plugins/audio/com.theandreyzakharov.fifine.audio.sdPlugin/images/status.png)<br>Audio Status | ![](plugins/audio/com.theandreyzakharov.fifine.audio.sdPlugin/images/toggle.png)<br>Headphones ↔ Speakers |  |  |

<p><strong>AI Usage Monitor</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](plugins/ai_usage/com.theandreyzakharov.fifine.aiusage.sdPlugin/images/countdown.png)<br>Codex Reset Countdown | ![](plugins/ai_usage/com.theandreyzakharov.fifine.aiusage.sdPlugin/images/dual.png)<br>Codex Dual Limits | ![](plugins/ai_usage/com.theandreyzakharov.fifine.aiusage.sdPlugin/images/overview.png)<br>Codex Usage Overview | ![](plugins/ai_usage/com.theandreyzakharov.fifine.aiusage.sdPlugin/images/plugin.png)<br>AI Usage Monitor | ![](plugins/ai_usage/com.theandreyzakharov.fifine.aiusage.sdPlugin/images/single.png)<br>Codex Single Limit |

<p><strong>Spotify Now Playing</strong></p>

|   |   |
|:-:|:-:|
| ![](plugins/spotify/com.theandreyzakharov.fifine.spotify.sdPlugin/images/plugin.png)<br>Spotify Now Playing | ![](plugins/spotify/com.theandreyzakharov.fifine.spotify.sdPlugin/images/track.png)<br>Now Playing |

<p><strong>RGB Controller</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](plugins/rgb/com.theandreyzakharov.fifine.rgb.sdPlugin/images/brightness.png)<br>RGB Brightness | ![](plugins/rgb/com.theandreyzakharov.fifine.rgb.sdPlugin/images/effect.png)<br>RGB Effect | ![](plugins/rgb/com.theandreyzakharov.fifine.rgb.sdPlugin/images/plugin.png)<br>RGB Controller | ![](plugins/rgb/com.theandreyzakharov.fifine.rgb.sdPlugin/images/preset.png)<br>RGB Color | ![](plugins/rgb/com.theandreyzakharov.fifine.rgb.sdPlugin/images/toggle.png)<br>RGB Power |

### Pack previews

<table>
<tr>
<td><img src="icons/key-art/packs/motion-preview.gif" width="350" alt="motion-preview"/><br/><sub>motion-preview</sub></td>
<td><img src="icons/key-art/packs/power-preview.gif" width="350" alt="power-preview"/><br/><sub>power-preview</sub></td>
</tr>
<tr>
<td><img src="icons/key-art/packs/preview.png" width="350" alt="preview"/><br/><sub>preview</sub></td>
<td><img src="icons/key-art/packs/vpn-preview.gif" width="350" alt="vpn-preview"/><br/><sub>vpn-preview</sub></td>
</tr>
</table>

### FIFINE images and the connection prototype

<table>
<tr>
<td><img src="forreadme/fifine-logo.png" width="125" alt="Logo"/><br/><sub>Logo</sub></td>
<td><img src="forreadme/fifine-orig.png" width="125" alt="Original"/><br/><sub>Original</sub></td>
<td><img src="forreadme/fifine_mask.png" width="125" alt="Masked icon"/><br/><sub>Masked icon</sub></td>
<td><img src="research/poc/com.theandreyzakharov.fifine.poc.sdPlugin/images/action.png" width="125" alt="Connection Test"/><br/><sub>Connection Test</sub></td>
<td><img src="forreadme/FIFINE-ampligame-D6-stream-controller-black-right-side-view-2.png" width="125" alt="FIFINE AmpliGame D6 Pro"/><br/><sub>AmpliGame D6 Pro</sub></td>
</tr>
</table>

# Weather for FIFINE Control Deck

Weather provides five actions for macOS, each with a black 126 × 126 key image and a moving accent. It uses [Open-Meteo](https://open-meteo.com/en/docs) over HTTPS without an API key. The Property Inspector credits Open-Meteo.

## Install

Run `./scripts/install.sh weather` from the repository root, then restart FIFINE Control Deck. The script backs up an existing installation and copies this `.sdPlugin` into the user plugin directory. No `sudo` is needed.

Run `./scripts/package.sh weather` to create a ZIP and SHA-256 file under `dist/`.

## Actions

Under **Appearance**, turn off **Show decoration** for larger readings and written conditions instead of animated icons. **Show title** is separate. The carousel still rotates between its weather views.

| Action | Display | Settings and key press |
| --- | --- | --- |
| Current Weather | Condition icon and current temperature | City, °C/°F; press to request a refresh |
| Weather Metric | One of 35 measurements | City, metric, °C/°F, forecast day or hour where applicable; press to request a refresh |
| Forecast | Day condition, high/low and rain probability | City, °C/°F, day in a seven-day forecast; press to advance one day |
| Weather Overview | Temperature, humidity, wind and precipitation | City, °C/°F; press to request a refresh |
| Weather Carousel | Rotates through current, humidity, tomorrow and overview | City, °C/°F, interval from 3 to 60 seconds; press to advance immediately |

To choose a location, type its name and press **Search** or Enter. Check the region and country in **Search results**, then press **Select**. Each key saves its own chosen location and settings. The city picker does not choose an ambiguous result automatically.

You can also enter coordinates directly. The plugin keeps up to 32 selected places, with an optional default for unbound keys. Forget removes a saved place without changing other key bindings. Units include °C/°F, km/h, mph, m/s, mm/inches, hPa/mmHg and 12/24-hour time. Select sunrise, sunset, daylight, daily highs/lows, hourly values, estimated precipitation timing, or a pollutant in Weather Metric. Only air-quality keys use the [Air Quality API](https://open-meteo.com/en/docs/air-quality-api); CAMS via Open-Meteo, including grass pollen only when provided. No location permission or paid API key is required. Use the public endpoint for non-commercial use within its terms.

Actions for the same coordinates and data source share concurrent requests. The plugin attempts to store up to 16 recent snapshots locally for up to 48 hours; storage-disabled web views use memory only. Long-press for at least 0.7 seconds to request a manual refresh. Weather refreshes after 15 minutes. Manual refresh is limited to one network attempt per minute per location. Requests time out after 12 seconds and use increasing retry delays. If a refresh fails, the previous value remains with a `STALE` label; without previous data the key shows `OFFLINE` or `TIMEOUT`.

Turn off **Appearance → Show title** on any action to enlarge the condition icon or readings. Each key remembers its own setting; measurement names, units and weather status stay visible.

## Verification and limits

`node plugins/weather/tests/model.test.js` checks the weather condition, units, metric and forecast transformations. On macOS 27.0.1 with FIFINE Control Deck 2.10.179.426 and D6 Pro firmware V3.D6.1.009, all five actions appeared in Control Deck and displayed live Moscow data in the app's key preview. Metric selection, explicit location search, and automatic carousel rotation were checked. Selected cities survived an app restart for Current Weather and Weather Metric. Physical LCD output and key presses still require direct observation.

`node plugins/weather/tests/runtime.test.js` exercises request sharing, city changes, offline cache, key removal and opt-in air quality. Remaining work includes broader live API verification and configurable carousel ordering.

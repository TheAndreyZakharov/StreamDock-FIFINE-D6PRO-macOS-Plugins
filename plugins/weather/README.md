# Weather for FIFINE Control Deck

An early working version of the Weather plugin for macOS. Its **Current Weather** action displays the current temperature and a weather symbol on a black 126 × 126 key image. A small arc moves around the symbol. Data comes from [Open-Meteo](https://open-meteo.com/en/docs); no API key is required.

## Install

Run `./scripts/install.sh weather` from the repository root, then restart FIFINE Control Deck. This copies only the Weather `.sdPlugin` into your user plugin directory. It does not require `sudo`.

Alternatively, copy `com.theandreyzakharov.fifine.weather.sdPlugin` into `~/Library/Application Support/HotSpot/StreamDock/plugins/` manually and restart Control Deck.

## Use

Drag **Custom → Current Weather** to a key. Enter a city in the Property Inspector, choose the correct result using its region and country, then select **Select**. The plugin saves that location's ID, coordinates, and timezone in Control Deck settings and fetches current conditions. Press the key to refresh. Automatic refresh runs every 15 minutes. If a refresh fails, the last value remains visible with an `OFFLINE` or `TIMEOUT` label; a new action with no data shows that status alone.

This plugin currently implements only the Current Weather action. Forecast, metrics, overview, carousel, localization, and release packaging remain in the development plan.

## Tested

On macOS 27.0.1, FIFINE Control Deck 2.10.179.426, and connected D6 Pro firmware V3.D6.1.009: the action appeared in Control Deck, displayed live data for Moscow, animated in the app preview, and restored the selected city after an app restart. A search for Paris showed several regions; explicitly choosing Paris, Texas displayed its weather, then selecting Moscow restored the original city. The physical LCD image and physical press to refresh are still awaiting direct verification.

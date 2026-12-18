<div align="center">

<img src="forreadme/fifine-logo.png" alt="Логотип FIFINE" width="300"/>

# StreamDock-FIFINE-D6PRO-macOS-Plugins

**Плагины для FIFINE Control Deck на macOS**

**Двенадцать плагинов и семь цветовых палитр для FIFINE AmpliGame D6 Pro**

[![Русский](https://img.shields.io/badge/README_Language-Русский-brightgreen)](README_RU.md)
[![English](https://img.shields.io/badge/README_Language-English-blue)](README.md)

</div>

В репозитории собраны двенадцать самостоятельных плагинов для FIFINE Control Deck на macOS. Они выводят данные на LCD-клавиши, переключают аудиоустройства, воспроизводят локальные файлы и управляют RGB-кольцом AmpliGame D6 Pro. Каждый плагин устанавливается отдельным пакетом `.sdPlugin`.

В проект также входят анимированные и статические обложки для штатных папок, страниц и клавиш запуска приложений. В галереях доступны исходные изображения, а в демонстрации показаны отдельные клавиши и всё полотно дека.

[Плагины](#плагины) · [Галерея иконок](#галерея-иконок) · [Демонстрация](#демонстрация) · [Установка](#установка) · [Настройка](#настройка)

## Плагины

| # | Плагин | Описание | Папка |
| ---: | --- | --- | --- |
| 1 | **Weather** | Текущая погода, прогноз, отдельные показатели и карусель. | [`weather`](plugins/weather/) |
| 2 | **Battery Monitor** | Уровень заряда Mac и поддерживаемых устройств, сводка и карусель. | [`battery`](plugins/battery/) |
| 3 | **System Monitor** | Показатели процессора, графики, памяти, накопителя, температуры, питания и сети. | [`system`](plugins/system/) |
| 4 | **Activity Tracker** | Активное время, время по приложениям, цели, недельный график и управление учётом. | [`activity`](plugins/activity/) |
| 5 | **Calendar** | События на сегодня и завтра, ближайшая встреча, напоминания и сводка из macOS. | [`calendar`](plugins/calendar/) |
| 6 | **GitHub Contributions** | Число вкладов, тепловые карты по дням и серии активности. | [`github`](plugins/github/) |
| 7 | **Media Canvas** | Одно изображение, GIF или видео на 15 клавишах с общим плейлистом и управлением воспроизведением. | [`media`](plugins/media/) |
| 8 | **Image Key** | Изображение или анимация на одной LCD-клавише с режимами Fit и Fill. | [`image_key`](plugins/image_key/) |
| 9 | **Audio Switcher** | Выбор входа и выхода, переключение выходов, профили звука и фиксация микрофона. | [`audio`](plugins/audio/) |
| 10 | **AI Usage Monitor** | Расход лимитов Codex за короткий и недельный периоды, время до сброса. | [`ai_usage`](plugins/ai_usage/) |
| 11 | **Spotify Now Playing** | Текущий трек из Spotify для Mac, обложка и три варианта отображения. | [`spotify`](plugins/spotify/) |
| 12 | **RGB Controller** | Включение, цвета, яркость и эффекты RGB-кольца D6 Pro. | [`rgb`](plugins/rgb/) |

## Галерея иконок

В каждой палитре собраны 56 PNG-иконок плагинов и 91 отдельная обложка. Каждая обложка представлена в PNG и GIF. На странице палитры для каждого исходного файла есть своя ячейка со ссылкой.

| Палитра | Пример PNG | Пример GIF | Все изображения |
| --- | --- | --- | --- |
| Разноцветная | <a href="icons/multicolor/calendar/plugin.png"><img src="icons/multicolor/calendar/plugin.png" width="70" alt="Calendar"/></a> | <a href="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/power-on.gif"><img src="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/power-on.gif" width="70" alt="Power ON"/></a> | [Открыть галерею](icons/gallery/multicolor.md) |
| Сиреневая | <a href="icons/lilac/calendar/plugin.png"><img src="icons/lilac/calendar/plugin.png" width="70" alt="Calendar"/></a> | <a href="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/power-on.gif"><img src="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/device/power-on.gif" width="70" alt="Power ON"/></a> | [Открыть галерею](icons/gallery/lilac.md) |
| Синяя | <a href="icons/blue/calendar/plugin.png"><img src="icons/blue/calendar/plugin.png" width="70" alt="Calendar"/></a> | <a href="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/power-on.gif"><img src="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/device/power-on.gif" width="70" alt="Power ON"/></a> | [Открыть галерею](icons/gallery/blue.md) |
| Розовая | <a href="icons/pink/calendar/plugin.png"><img src="icons/pink/calendar/plugin.png" width="70" alt="Calendar"/></a> | <a href="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/power-on.gif"><img src="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/device/power-on.gif" width="70" alt="Power ON"/></a> | [Открыть галерею](icons/gallery/pink.md) |
| Красная | <a href="icons/red/calendar/plugin.png"><img src="icons/red/calendar/plugin.png" width="70" alt="Calendar"/></a> | <a href="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/power-on.gif"><img src="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/device/power-on.gif" width="70" alt="Power ON"/></a> | [Открыть галерею](icons/gallery/red.md) |
| Зелёная | <a href="icons/green/calendar/plugin.png"><img src="icons/green/calendar/plugin.png" width="70" alt="Calendar"/></a> | <a href="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/power-on.gif"><img src="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/device/power-on.gif" width="70" alt="Power ON"/></a> | [Открыть галерею](icons/gallery/green.md) |
| Белая | <a href="icons/white/calendar/plugin.png"><img src="icons/white/calendar/plugin.png" width="70" alt="Calendar"/></a> | <a href="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/power-on.gif"><img src="icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/device/power-on.gif" width="70" alt="Power ON"/></a> | [Открыть галерею](icons/gallery/white.md) |

[Изображения из пакетов и предпросмотр наборов](icons/gallery/bundled.md) · [Установка обложек](icons/key-art/)

<details>
<summary>Все 56 разноцветных иконок плагинов</summary>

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

## Демонстрация

В примерах использованы кадры, отрисованные плагинами в изолированном режиме. Показатели сервисов приведены для демонстрации. По миниатюрам можно сравнить оформление и анимацию LCD-клавиш.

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

[Все действия и сочетания настроек оформления](forreadme/demos/README.md)

### Календарь и оформление клавиш

Calendar Today показывает число событий и напоминаний. **Show title** управляет заголовком, **Show decoration** — декоративной иконкой, а **Icon motion** — анимацией. Во всех ячейках показаны одни и те же данные календаря.

<table>
  <tr>
    <td align="center"><a href="forreadme/demos/calendar/today-motion.gif"><img src="forreadme/demos/calendar/today-motion.gif" width="102" alt="С заголовком и декором"/></a><br/><sub>С заголовком и декором</sub></td>
    <td align="center"><a href="forreadme/demos/calendar/today-no-title.png"><img src="forreadme/demos/calendar/today-no-title.png" width="102" alt="Без заголовка"/></a><br/><sub>Без заголовка</sub></td>
    <td align="center"><a href="forreadme/demos/calendar/today-no-decoration.png"><img src="forreadme/demos/calendar/today-no-decoration.png" width="102" alt="Без декора"/></a><br/><sub>Без декора</sub></td>
    <td align="center"><a href="forreadme/demos/calendar/today-plain.png"><img src="forreadme/demos/calendar/today-plain.png" width="102" alt="Без заголовка и декора"/></a><br/><sub>Без заголовка и декора</sub></td>
    <td align="center"><a href="forreadme/demos/calendar/today-motion-off.png"><img src="forreadme/demos/calendar/today-motion-off.png" width="102" alt="Без анимации"/></a><br/><sub>Без анимации</sub></td>
  </tr>
</table>

### Один GIF на пятнадцати клавишах

Media Canvas использует пять столбцов и три ряда. До выбора файла разметка с номерами показывает позицию каждой клавиши. При включённом **Wait for all 15 positions** для запуска требуются все пятнадцать позиций.

<div align="center">

<a href="forreadme/demos/15-key-setup.png"><img src="forreadme/demos/15-key-setup.png" width="686" alt="Пронумерованная раскладка полотна на пятнадцать клавиш"/></a>

</div>

В таблице представлены все пятнадцать фрагментов в порядке клавиш LCD. Каждая ячейка открывает отдельный GIF. В браузере эти файлы воспроизводятся независимо друг от друга.

<table>
  <tr>
    <td align="center"><a href="forreadme/demos/pig-tiles/01.gif"><img src="forreadme/demos/pig-tiles/01.gif" width="108" alt="Клавиша 01"/></a><br/><sub>01</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/02.gif"><img src="forreadme/demos/pig-tiles/02.gif" width="108" alt="Клавиша 02"/></a><br/><sub>02</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/03.gif"><img src="forreadme/demos/pig-tiles/03.gif" width="108" alt="Клавиша 03"/></a><br/><sub>03</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/04.gif"><img src="forreadme/demos/pig-tiles/04.gif" width="108" alt="Клавиша 04"/></a><br/><sub>04</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/05.gif"><img src="forreadme/demos/pig-tiles/05.gif" width="108" alt="Клавиша 05"/></a><br/><sub>05</sub></td>
  </tr>
  <tr>
    <td align="center"><a href="forreadme/demos/pig-tiles/06.gif"><img src="forreadme/demos/pig-tiles/06.gif" width="108" alt="Клавиша 06"/></a><br/><sub>06</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/07.gif"><img src="forreadme/demos/pig-tiles/07.gif" width="108" alt="Клавиша 07"/></a><br/><sub>07</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/08.gif"><img src="forreadme/demos/pig-tiles/08.gif" width="108" alt="Клавиша 08"/></a><br/><sub>08</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/09.gif"><img src="forreadme/demos/pig-tiles/09.gif" width="108" alt="Клавиша 09"/></a><br/><sub>09</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/10.gif"><img src="forreadme/demos/pig-tiles/10.gif" width="108" alt="Клавиша 10"/></a><br/><sub>10</sub></td>
  </tr>
  <tr>
    <td align="center"><a href="forreadme/demos/pig-tiles/11.gif"><img src="forreadme/demos/pig-tiles/11.gif" width="108" alt="Клавиша 11"/></a><br/><sub>11</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/12.gif"><img src="forreadme/demos/pig-tiles/12.gif" width="108" alt="Клавиша 12"/></a><br/><sub>12</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/13.gif"><img src="forreadme/demos/pig-tiles/13.gif" width="108" alt="Клавиша 13"/></a><br/><sub>13</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/14.gif"><img src="forreadme/demos/pig-tiles/14.gif" width="108" alt="Клавиша 14"/></a><br/><sub>14</sub></td>
    <td align="center"><a href="forreadme/demos/pig-tiles/15.gif"><img src="forreadme/demos/pig-tiles/15.gif" width="108" alt="Клавиша 15"/></a><br/><sub>15</sub></td>
  </tr>
</table>

В итоговой анимации каждый кадр собран из пятнадцати одновременно отрисованных фрагментов. Зазоры обозначают расстояние между LCD-клавишами.

<div align="center">

<a href="forreadme/demos/15-key-pig.gif"><img src="forreadme/demos/15-key-pig.gif" width="686" alt="Анимация бегущей свинки на пятнадцати раздельных LCD-клавишах"/></a>

</div>

### Один GIF на одной клавише

Image Key помещает тот же GIF на центральную клавишу. Остальные четырнадцать клавиш чёрные. В режиме Fit видно изображение целиком, а в режиме Fill края при необходимости обрезаются.

<div align="center">

<a href="forreadme/demos/single-key-pig.gif"><img src="forreadme/demos/single-key-pig.gif" width="686" alt="Анимация на центральной клавише, остальные четырнадцать чёрные"/></a>

</div>

[Исходный GIF для обеих демонстраций](forreadme/pig-running-pig.gif)

## Установка

### Системные требования

- Для полного комплекта требуется Mac с **Apple Silicon**, **macOS 14 или новее** и **FIFINE Control Deck 2.10 или новее**.
- Проект рассчитан на **FIFINE AmpliGame D6 Pro**. Media Canvas использует раскладку 5 × 3, а RGB Controller — кольцо подсветки этой модели.
- Для сборки из исходников требуются Xcode Command Line Tools со Swift 5.9 или новее и Python 3.9 или новее. В ZIP-архивах находятся собранные плагины.

### Установка со страницы GitHub Releases

1. Требуется скачать нужный ZIP-архив и файл `.zip.sha256` из раздела **Assets** на странице [GitHub Releases](https://github.com/TheAndreyZakharov/StreamDock-FIFINE-D6PRO-macOS-Plugins/releases).
   - Полный комплект — `AllPlugins-Development-macOS-arm64.zip`.
   - Отдельный плагин — `<папка>-macOS-arm64.zip`, например `calendar-macOS-arm64.zip`. Имена папок указаны в таблице плагинов.
2. Оба файла требуется поместить в одну папку. В этой папке выполняется команда `shasum -a 256 -c calendar-macOS-arm64.zip.sha256` с именем выбранного файла контрольной суммы. При совпадении выводится `OK`.
3. Требуется закрыть FIFINE Control Deck, распаковать ZIP-архив и открыть каталог плагинов в Finder через **Переход → Переход к папке** (⇧⌘G).

```text
~/Library/Application Support/HotSpot/StreamDock/plugins/
```

4. Требуется перенести нужные папки `.sdPlugin` в этот каталог. При обновлении резервная копия предыдущего пакета сохраняется вне каталога плагинов. Имя нового пакета сохраняется без изменений.
5. После запуска FIFINE Control Deck установленные действия доступны в списке. Их можно назначить на клавиши.

Пакеты для разработки подписаны локальной подписью ad hoc и распространяются без нотариального заверения Apple. Если macOS запрашивает подтверждение, для доверенного и проверенного пакета используется штатный раздел **Конфиденциальность и безопасность**.

### Установка из исходников

Следующие команды клонируют репозиторий, собирают и устанавливают полный комплект.

```bash
git clone https://github.com/TheAndreyZakharov/StreamDock-FIFINE-D6PRO-macOS-Plugins.git
cd StreamDock-FIFINE-D6PRO-macOS-Plugins
bash scripts/install.sh all
```

Для установки одного плагина вместо `all` требуется указать имя папки из таблицы. Например, команда ниже устанавливает Calendar.

```bash
bash scripts/install.sh calendar
```

Установщик проверяет каждый пакет и сохраняет резервную копию с датой при обновлении. После установки или обновления требуется перезапуск FIFINE Control Deck.

## Настройка

### Подключение и источники данных

| Плагин | Настройка или разрешение |
| --- | --- |
| **Weather** | Для клавиши выбирается город или координаты. Данные о погоде поступают из Open-Meteo. |
| **Calendar** | Доступ к календарю и напоминаниям выдаётся отдельно в macOS. Для каждой клавиши можно выбрать календари и списки. |
| **GitHub Contributions** | Кнопка Connect открывает защищённое поле для токена. Токен хранится в связке ключей macOS. |
| **AI Usage Monitor** | Лимиты Codex считываются через локальный сеанс Codex App Server. |
| **Spotify Now Playing** | Для отображения текущего трека требуются Spotify для macOS и соответствующее разрешение автоматизации. |
| **RGB Controller** | Контроллер переводится в режим управления с компьютера. RGB-плагин имеет экспериментальный статус. |

### Оформление и анимация

В **General** находятся настройки конкретного действия. На вкладке **Appearance** задаются палитра, цвета, масштаб, заголовок, декор и анимация, если действие их поддерживает. На вкладке **Advanced** можно выбрать английский или русский язык для настроек.

Стандартный размер графики — 126 × 126 px. Анимацию можно отключить, замедлить, оставить адаптивной или выбрать более быстрый режим на вкладке Appearance. Эти значения задают частоту отрисовки. Настройка уменьшения движения, режим энергосбережения и нагрев могут ограничивать анимацию.

#### Обновление клавиш при скрытом окне Control Deck

Если при скрытом окне FIFINE Control Deck анимации дёргаются или изображения на клавишах обновляются реже, для приложения можно отключить App Nap. Так называется функция энергосбережения macOS, которая может замедлять таймеры приложений без видимых окон. [Документация Apple об App Nap](https://developer.apple.com/library/archive/documentation/Performance/Conceptual/power_efficiency_guidelines_osx/AppNap.html)

Для применения настройки требуется выполнить команду в Терминале, полностью закрыть FIFINE Control Deck и открыть его снова.

```bash
defaults write -app "fifine Control Deck" NSAppSleepDisabled -bool YES
```

Для возврата к настройке по умолчанию требуется выполнить `defaults delete -app "fifine Control Deck" NSAppSleepDisabled` и снова перезапустить Control Deck.

### Настройка демонстраций с медиафайлами

1. Для общего полотна действие **Canvas Tile** назначается на пятнадцать клавиш одной страницы. Указывается один **Canvas ID**, а строки и столбцы остаются в режиме **Auto**. Порядок клавиш виден на пронумерованной разметке.
2. На вкладке **General** одной из клавиш требуется выбрать изображение, GIF или видео. Все клавиши используют общую позицию воспроизведения. В настройках полотна доступны Fit, Fill, Stretch, масштаб и компенсация физических зазоров.
3. Для одной клавиши действие **Image Key** назначается на нужную позицию, а файл выбирается на вкладке **General**. Режимы Fit и Fill задаются отдельно для каждой клавиши.

[Подробная настройка Media Canvas](plugins/media/) · [Настройка Image Key](plugins/image_key/) · [Инструкция к обложкам](icons/key-art/)

## Сборка, упаковка и удаление

Ниже приведены команды для сборки и проверки полного комплекта, создания архивов с контрольными суммами и удаления одного установленного плагина.

```bash
bash scripts/build.sh all
python3 scripts/validate.py all
bash scripts/package.sh all
(cd dist && shasum -a 256 -c SHA256SUMS.txt)
bash scripts/uninstall.sh calendar
```

Архивы сохраняются в `dist/`. При удалении выбранный пакет переносится в Корзину. Сохранённые настройки и учётные данные остаются доступны.

## Лицензия

Исходный код распространяется по лицензии [Apache 2.0](LICENSE).

## Правила коммитов

В каждом коммите единственным автором и коммитером указывается `TheAndreyZakharov <andrey.connections@gmail.com>`. Соавторы, строки `Co-authored-by` и указание ИИ исключаются. Каждый коммит подписывается ключом владельца, подпись проверяется перед отправкой.

Каждое завершённое исправление, новая функция, изменение документации, конфигурации или рефакторинг оформляется коммитом с ясным заголовком на английском. Коммит отправляется в отслеживаемую ветку, результат отправки проверяется.

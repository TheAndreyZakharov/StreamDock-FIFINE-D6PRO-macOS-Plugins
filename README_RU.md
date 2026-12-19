<div align="center">

<img src="forreadme/fifine-logo.png" alt="Логотип FIFINE" width="300"/>

# StreamDock FIFINE D6PRO macOS Plugins

**Плагины для FIFINE Control Deck на macOS**

**Двенадцать плагинов и семь цветовых палитр для FIFINE AmpliGame D6 Pro**

[![Русский](https://img.shields.io/badge/README_Language-Русский-brightgreen)](README_RU.md)
[![English](https://img.shields.io/badge/README_Language-English-blue)](README.md)

<img src="forreadme/FIFINE-ampligame-D6-stream-controller-black-right-side-view-2.png" alt="FIFINE AmpliGame D6 Pro" width="400"/>

</div>

В репозитории собраны двенадцать самостоятельных плагинов для FIFINE Control Deck на macOS. Они выводят данные на LCD-клавиши, переключают аудиоустройства, воспроизводят локальные файлы и управляют RGB-кольцом AmpliGame D6 Pro. Каждый плагин устанавливается отдельным пакетом `.sdPlugin`.

В проект также входят анимированные и статические обложки для штатных папок, страниц и клавиш запуска приложений. В галереях доступны исходные изображения, а в демонстрации показаны отдельные клавиши и всё полотно дека.

FIFINE Control Deck — отдельное приложение, необходимое для работы с D6. Версию для macOS можно скачать на странице [программной экосистемы FIFINE](https://fifinemicrophone.com/pages/fifine-software-ecosystem-own-your-sound) или в [разделе загрузки ПО для D6 и устранения неполадок](https://help.fifinedesign.com/en/articles/13242882-fifine-d6-software-download-trouble-shooting).

## Плагины

| # | Плагин | Описание | Папка |
| ---: | --- | --- | --- |
| 1 | **Weather** | Текущая погода, прогноз, отдельные показатели и карусель. | `weather` |
| 2 | **Battery Monitor** | Уровень заряда Mac и поддерживаемых устройств, сводка и карусель. | `battery` |
| 3 | **System Monitor** | Показатели процессора, графики, памяти, накопителя, температуры, питания и сети. | `system` |
| 4 | **Activity Tracker** | Активное время, время по приложениям, цели, недельный график и управление учётом. | `activity` |
| 5 | **Calendar** | События на сегодня и завтра, ближайшая встреча, напоминания и сводка из macOS. | `calendar` |
| 6 | **GitHub Contributions** | Число вкладов, тепловые карты по дням и серии активности. | `github` |
| 7 | **Media Canvas** | Одно изображение, GIF или видео на 15 клавишах с общим плейлистом и управлением воспроизведением. | `media` |
| 8 | **Image Key** | Изображение или анимация на одной LCD-клавише с режимами Fit и Fill. | `image_key` |
| 9 | **Audio Switcher** | Выбор входа и выхода, переключение выходов, профили звука и фиксация микрофона. | `audio` |
| 10 | **AI Usage Monitor** | Расход лимитов Codex за короткий и недельный периоды, время до сброса. | `ai_usage` |
| 11 | **Spotify Now Playing** | Текущий трек из Spotify для Mac, обложка и три варианта отображения. | `spotify` |
| 12 | **RGB Controller** | Включение, цвета, яркость и эффекты RGB-кольца D6 Pro. | `rgb` |

## Установка

### Системные требования

- Для полного комплекта требуется Mac с **Apple Silicon**, **macOS 14 или новее** и **FIFINE Control Deck 2.10 или новее**.
- Проект рассчитан на **FIFINE AmpliGame D6 Pro**. Media Canvas использует раскладку 5 × 3, а RGB Controller — кольцо подсветки этой модели.
- Для сборки из исходников требуются Xcode Command Line Tools со Swift 5.9 или новее и Python 3.9 или новее. В ZIP-архивах находятся собранные плагины.
- При нестабильном подключении сначала подключите D6 напрямую к Mac. FIFINE советует при диагностике использовать порт USB 3.0 и избегать удлинителей, хабов и док-станций. Если нужен хаб, в этой конфигурации проверен UGREEN CM615. Подробности — в [руководстве FIFINE по устранению неполадок](https://help.fifinedesign.com/en/articles/13242882-fifine-d6-software-download-trouble-shooting).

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
| **GitHub Contributions** | Connect открывает защищённое поле для personal access token. Для публичных взносов достаточно токена без дополнительных прав; `read:user` нужен только для подсчёта приватных взносов. Токен хранится в связке ключей macOS. |
| **AI Usage Monitor** | Лимиты Codex считываются через локальный сеанс Codex App Server. |
| **Spotify Now Playing** | Для отображения текущего трека требуются Spotify для macOS и соответствующее разрешение автоматизации. |
| **RGB Controller** | При включённой подсветке дважды нажмите физическую кнопку RGB, чтобы переключить управление на плагины. RGB-плагин имеет экспериментальный статус. |

### FIFINE Control Deck в Dock macOS

Пока Control Deck запущен, его значок остаётся в Dock. В этой конфигурации вместо стандартного значка используется `fifine_mask.png`. Замена значка выполняется локально в macOS; установщики плагинов не меняют приложение FIFINE.

### Оформление и анимация

В **General** находятся настройки конкретного действия. На вкладке **Appearance** задаются палитра, цвета, масштаб, заголовок, декор и анимация, если действие их поддерживает. На вкладке **Advanced** можно выбрать английский или русский язык для настроек.

Стандартный размер графики — 126 × 126 px. Анимацию можно отключить, замедлить, оставить адаптивной или выбрать более быстрый режим на вкладке Appearance. Эти значения задают частоту отрисовки. Настройка уменьшения движения, режим энергосбережения и нагрев могут ограничивать анимацию.

#### Обновление клавиш при скрытом окне Control Deck

Если при скрытом окне FIFINE Control Deck анимации дёргаются или изображения на клавишах обновляются реже, для приложения можно отключить App Nap. Так называется функция энергосбережения macOS, которая может замедлять таймеры приложений без видимых окон.

Для применения настройки требуется выполнить команду в Терминале, полностью закрыть FIFINE Control Deck и открыть его снова.

```bash
defaults write -app "fifine Control Deck" NSAppSleepDisabled -bool YES
```

Для возврата к настройке по умолчанию требуется выполнить `defaults delete -app "fifine Control Deck" NSAppSleepDisabled` и снова перезапустить Control Deck.

### Настройка демонстраций с медиафайлами

1. Для общего полотна действие **Canvas Tile** назначается на пятнадцать клавиш одной страницы. Указывается один **Canvas ID**, а строки и столбцы остаются в режиме **Auto**. Порядок клавиш виден на пронумерованной разметке.
2. На вкладке **General** одной из клавиш требуется выбрать изображение, GIF или видео. Все клавиши используют общую позицию воспроизведения. В настройках полотна доступны Fit, Fill, Stretch, масштаб и компенсация физических зазоров.
3. Для одной клавиши действие **Image Key** назначается на нужную позицию, а файл выбирается на вкладке **General**. Режимы Fit и Fill задаются отдельно для каждой клавиши.

## Сборка, упаковка и удаление

Первая команда собирает и проверяет все плагины, готовит полный комплект для релиза и проверяет контрольные суммы. Последняя команда удаляет установленный плагин.

```bash
bash scripts/prepare-release.sh
(cd dist/release-ready && shasum -a 256 -c SHA256SUMS.txt)
bash scripts/uninstall.sh calendar
```

Папка для релиза содержит общий комплект, двенадцать отдельных ZIP-архивов плагинов, файл `.sha256` для каждого архива и общий список `SHA256SUMS.txt`. Она создаётся в `dist/`, исключённой из Git. При удалении выбранный пакет переносится в Корзину; сохранённые настройки и учётные данные остаются доступны.


### Применение обложек к штатным действиям

После назначения штатного действия в FIFINE Control Deck требуется нажать правой кнопкой на значок клавиши, выбрать **Upload Local File** и указать локальный PNG или GIF.

## Демонстрации плагинов

В примерах показана отрисовка LCD-клавиш на демонстрационных данных. Для каждой клавиши приведено отдельное изображение. GIF показывают движение в отрисовщике. Частота обновления устройства зависит от Control Deck и аппаратной части.

В таблицах оформления сопоставлены заголовок, декор и анимация. При выключенном декоре его анимация не меняет изображение. В таблицах режимов показаны настройки, которые меняют вид клавиши.

### Weather

<p><strong>Weather Metric: Все показатели погоды</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/metric-metric-humidity-multicolor.png)<br>Влажность | ![](forreadme/modes/weather/metric-metric-feels-multicolor.png)<br>Ощущается как | ![](forreadme/modes/weather/metric-metric-wind-multicolor.png)<br>Скорость ветра | ![](forreadme/modes/weather/metric-metric-gust-multicolor.png)<br>Порывы ветра | ![](forreadme/modes/weather/metric-metric-pressure-multicolor.png)<br>Давление на уровне моря |
| ![](forreadme/modes/weather/metric-metric-rain-multicolor.png)<br>Осадки | ![](forreadme/modes/weather/metric-metric-rainChance-multicolor.png)<br>Вероятность дождя за день | ![](forreadme/modes/weather/metric-metric-cloud-multicolor.png)<br>Облачность | ![](forreadme/modes/weather/metric-metric-visibility-multicolor.png)<br>Видимость | ![](forreadme/modes/weather/metric-metric-dew-multicolor.png)<br>Точка росы |
| ![](forreadme/modes/weather/metric-metric-uv-multicolor.png)<br>УФ-индекс | ![](forreadme/modes/weather/metric-metric-temperature-multicolor.png)<br>Температура | ![](forreadme/modes/weather/metric-metric-direction-multicolor.png)<br>Направление ветра | ![](forreadme/modes/weather/metric-metric-daylight-multicolor.png)<br>День / ночь | ![](forreadme/modes/weather/metric-metric-condition-multicolor.png)<br>Состояние |
| ![](forreadme/modes/weather/metric-metric-high-multicolor.png)<br>Высокий | ![](forreadme/modes/weather/metric-metric-low-multicolor.png)<br>Низкий | ![](forreadme/modes/weather/metric-metric-sunrise-multicolor.png)<br>Восход | ![](forreadme/modes/weather/metric-metric-sunset-multicolor.png)<br>Закат | ![](forreadme/modes/weather/metric-metric-sun-multicolor.png)<br>Длительность дня |
| ![](forreadme/modes/weather/metric-metric-precip-multicolor.png)<br>Осадки | ![](forreadme/modes/weather/metric-metric-snow-multicolor.png)<br>Снегопад | ![](forreadme/modes/weather/metric-metric-windMax-multicolor.png)<br>Максимальный ветер | ![](forreadme/modes/weather/metric-metric-hourlyTemp-multicolor.png)<br>Почасовая температура | ![](forreadme/modes/weather/metric-metric-hourlyChance-multicolor.png)<br>Почасовая вероятность осадков |
| ![](forreadme/modes/weather/metric-metric-nextRain-multicolor.png)<br>Ближайший дождь | ![](forreadme/modes/weather/metric-metric-euAQI-multicolor.png)<br>Европейский индекс воздуха | ![](forreadme/modes/weather/metric-metric-usAQI-multicolor.png)<br>Индекс качества воздуха США | ![](forreadme/modes/weather/metric-metric-pm2-multicolor.png)<br>PM2.5 | ![](forreadme/modes/weather/metric-metric-pm10-multicolor.png)<br>PM10 |
| ![](forreadme/modes/weather/metric-metric-co-multicolor.png)<br>Угарный газ | ![](forreadme/modes/weather/metric-metric-no2-multicolor.png)<br>Диоксид азота | ![](forreadme/modes/weather/metric-metric-so2-multicolor.png)<br>Диоксид серы | ![](forreadme/modes/weather/metric-metric-ozone-multicolor.png)<br>Озон | ![](forreadme/modes/weather/metric-metric-grass-multicolor.png)<br>Пыльца трав |

<p><strong>Forecast: Семь дней прогноза</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/forecast-day-0-multicolor.png)<br>Сегодня | ![](forreadme/modes/weather/forecast-day-1-multicolor.png)<br>Завтра | ![](forreadme/modes/weather/forecast-day-2-multicolor.png)<br>День 3 | ![](forreadme/modes/weather/forecast-day-3-multicolor.png)<br>День 4 | ![](forreadme/modes/weather/forecast-day-4-multicolor.png)<br>День 5 |
| ![](forreadme/modes/weather/forecast-day-5-multicolor.png)<br>День 6 | ![](forreadme/modes/weather/forecast-day-6-multicolor.png)<br>День 7 |  |  |  |

<p><strong>Current Weather: Единицы температуры</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/current-unit-celsius-multicolor.png)<br>Цельсий | ![](forreadme/modes/weather/current-unit-celsius-multicolor.gif)<br>Цельсий · GIF | ![](forreadme/modes/weather/current-unit-fahrenheit-multicolor.png)<br>Фаренгейт | ![](forreadme/modes/weather/current-unit-fahrenheit-multicolor.gif)<br>Фаренгейт · GIF |

<p><strong>Weather Carousel: Виды карусели</strong></p>

|  |  |  |  |  |
| :---: | :---: | :---: | :---: | :---: |
| ![](forreadme/modes/weather/carousel-face-0-multicolor.png)<br>Текущая погода | ![](forreadme/modes/weather/carousel-face-0-multicolor.gif)<br>Текущая погода · GIF | ![](forreadme/modes/weather/carousel-face-1-multicolor.png)<br>Показатель | ![](forreadme/modes/weather/carousel-face-1-multicolor.gif)<br>Показатель · GIF |  |
| ![](forreadme/modes/weather/carousel-face-2-multicolor.png)<br>Прогноз | ![](forreadme/modes/weather/carousel-face-2-multicolor.gif)<br>Прогноз · GIF | ![](forreadme/modes/weather/carousel-face-3-multicolor.png)<br>Сводка | ![](forreadme/modes/weather/carousel-face-3-multicolor.gif)<br>Сводка · GIF |  |

<p><strong>Current Weather: Анимации погодных условий</strong></p>

|  |  |  |  |  |
| :---: | :---: | :---: | :---: | :---: |
| ![](forreadme/modes/weather/condition-0-1-multicolor.png)<br>Ясно | ![](forreadme/modes/weather/condition-0-1-multicolor.gif)<br>Ясно · GIF | ![](forreadme/modes/weather/condition-0-0-multicolor.png)<br>Ясная ночь | ![](forreadme/modes/weather/condition-0-0-multicolor.gif)<br>Ясная ночь · GIF |  |
| ![](forreadme/modes/weather/condition-2-1-multicolor.png)<br>Переменная облачность | ![](forreadme/modes/weather/condition-2-1-multicolor.gif)<br>Переменная облачность · GIF | ![](forreadme/modes/weather/condition-3-1-multicolor.png)<br>Пасмурно | ![](forreadme/modes/weather/condition-3-1-multicolor.gif)<br>Пасмурно · GIF |  |
| ![](forreadme/modes/weather/condition-45-1-multicolor.png)<br>Туман | ![](forreadme/modes/weather/condition-45-1-multicolor.gif)<br>Туман · GIF | ![](forreadme/modes/weather/condition-51-1-multicolor.png)<br>Морось | ![](forreadme/modes/weather/condition-51-1-multicolor.gif)<br>Морось · GIF |  |
| ![](forreadme/modes/weather/condition-61-1-multicolor.png)<br>Дождь | ![](forreadme/modes/weather/condition-61-1-multicolor.gif)<br>Дождь · GIF | ![](forreadme/modes/weather/condition-65-1-multicolor.png)<br>Сильный дождь | ![](forreadme/modes/weather/condition-65-1-multicolor.gif)<br>Сильный дождь · GIF |  |
| ![](forreadme/modes/weather/condition-71-1-multicolor.png)<br>Снег | ![](forreadme/modes/weather/condition-71-1-multicolor.gif)<br>Снег · GIF | ![](forreadme/modes/weather/condition-95-1-multicolor.png)<br>Гроза | ![](forreadme/modes/weather/condition-95-1-multicolor.gif)<br>Гроза · GIF |  |
| ![](forreadme/modes/weather/condition-2-0-multicolor.png)<br>Переменная облачность ночью | ![](forreadme/modes/weather/condition-2-0-multicolor.gif)<br>Переменная облачность ночью · GIF | ![](forreadme/modes/weather/condition-66-1-multicolor.png)<br>Ледяной дождь | ![](forreadme/modes/weather/condition-66-1-multicolor.gif)<br>Ледяной дождь · GIF |  |
| ![](forreadme/modes/weather/condition-75-1-multicolor.png)<br>Сильный снег | ![](forreadme/modes/weather/condition-75-1-multicolor.gif)<br>Сильный снег · GIF | ![](forreadme/modes/weather/condition-96-1-multicolor.png)<br>Град | ![](forreadme/modes/weather/condition-96-1-multicolor.gif)<br>Град · GIF |  |
| ![](forreadme/modes/weather/condition-80-1-multicolor.png)<br>Ливень | ![](forreadme/modes/weather/condition-80-1-multicolor.gif)<br>Ливень · GIF | ![](forreadme/modes/weather/condition--1-1-multicolor.png)<br>Неизвестные условия | ![](forreadme/modes/weather/condition--1-1-multicolor.gif)<br>Неизвестные условия · GIF |  |

<p><strong>Current Weather: Встроенные темы</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/weather/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/weather/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/weather/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/weather/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/weather/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/weather/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/weather/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/weather/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/weather/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>Все семь палитр клавиш</strong></p>

<p><strong>Погода сейчас</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/palette-current-multicolor.png)<br>Разноцветная | ![](forreadme/modes/weather/palette-current-lilac.png)<br>Сиреневая | ![](forreadme/modes/weather/palette-current-blue.png)<br>Синяя | ![](forreadme/modes/weather/palette-current-pink.png)<br>Розовая |
| ![](forreadme/modes/weather/palette-current-red.png)<br>Красная | ![](forreadme/modes/weather/palette-current-green.png)<br>Зелёная | ![](forreadme/modes/weather/palette-current-white.png)<br>Белая |  |

<p><strong>Показатель погоды</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/palette-metric-multicolor.png)<br>Разноцветная | ![](forreadme/modes/weather/palette-metric-lilac.png)<br>Сиреневая | ![](forreadme/modes/weather/palette-metric-blue.png)<br>Синяя | ![](forreadme/modes/weather/palette-metric-pink.png)<br>Розовая |
| ![](forreadme/modes/weather/palette-metric-red.png)<br>Красная | ![](forreadme/modes/weather/palette-metric-green.png)<br>Зелёная | ![](forreadme/modes/weather/palette-metric-white.png)<br>Белая |  |

<p><strong>Прогноз</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/palette-forecast-multicolor.png)<br>Разноцветная | ![](forreadme/modes/weather/palette-forecast-lilac.png)<br>Сиреневая | ![](forreadme/modes/weather/palette-forecast-blue.png)<br>Синяя | ![](forreadme/modes/weather/palette-forecast-pink.png)<br>Розовая |
| ![](forreadme/modes/weather/palette-forecast-red.png)<br>Красная | ![](forreadme/modes/weather/palette-forecast-green.png)<br>Зелёная | ![](forreadme/modes/weather/palette-forecast-white.png)<br>Белая |  |

<p><strong>Обзор погоды</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/palette-overview-multicolor.png)<br>Разноцветная | ![](forreadme/modes/weather/palette-overview-lilac.png)<br>Сиреневая | ![](forreadme/modes/weather/palette-overview-blue.png)<br>Синяя | ![](forreadme/modes/weather/palette-overview-pink.png)<br>Розовая |
| ![](forreadme/modes/weather/palette-overview-red.png)<br>Красная | ![](forreadme/modes/weather/palette-overview-green.png)<br>Зелёная | ![](forreadme/modes/weather/palette-overview-white.png)<br>Белая |  |

<p><strong>Карусель погоды</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/weather/palette-carousel-multicolor.png)<br>Разноцветная | ![](forreadme/modes/weather/palette-carousel-lilac.png)<br>Сиреневая | ![](forreadme/modes/weather/palette-carousel-blue.png)<br>Синяя | ![](forreadme/modes/weather/palette-carousel-pink.png)<br>Розовая |
| ![](forreadme/modes/weather/palette-carousel-red.png)<br>Красная | ![](forreadme/modes/weather/palette-carousel-green.png)<br>Зелёная | ![](forreadme/modes/weather/palette-carousel-white.png)<br>Белая |  |

<p><strong>Заголовок, декор и анимация</strong></p>

<p><strong>Current Weather</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/weather/current-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/weather/current-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/weather/current-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/weather/current-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/weather/current-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/weather/current-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/weather/current-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Weather Metric</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/weather/metric-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/weather/metric-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/weather/metric-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/weather/metric-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/weather/metric-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/weather/metric-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/weather/metric-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Forecast</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/weather/forecast-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/weather/forecast-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/weather/forecast-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/weather/forecast-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/weather/forecast-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/weather/forecast-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/weather/forecast-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Weather Overview</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/weather/overview-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/weather/overview-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/weather/overview-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/weather/overview-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/weather/overview-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/weather/overview-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/weather/overview-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Weather Carousel</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/weather/carousel-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/weather/carousel-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/weather/carousel-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/weather/carousel-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/weather/carousel-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/weather/carousel-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/weather/carousel-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

### Battery Monitor

<p><strong>Battery Overview: Варианты сводки</strong></p>

<p><strong>Анимация и проценты</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-animated-multicolor.png)<br>Разноцветная | ![](forreadme/modes/battery/overview-overviewLayout-animated-multicolor.gif)<br>GIF | ![](forreadme/modes/battery/overview-overviewLayout-animated-lilac.png)<br>Сиреневая | ![](forreadme/modes/battery/overview-overviewLayout-animated-blue.png)<br>Синяя |
| ![](forreadme/modes/battery/overview-overviewLayout-animated-pink.png)<br>Розовая | ![](forreadme/modes/battery/overview-overviewLayout-animated-red.png)<br>Красная | ![](forreadme/modes/battery/overview-overviewLayout-animated-green.png)<br>Зелёная | ![](forreadme/modes/battery/overview-overviewLayout-animated-white.png)<br>Белая |

<p><strong>Два кольца</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-rings-multicolor.png)<br>Разноцветная | ![](forreadme/modes/battery/overview-overviewLayout-rings-lilac.png)<br>Сиреневая | ![](forreadme/modes/battery/overview-overviewLayout-rings-blue.png)<br>Синяя | ![](forreadme/modes/battery/overview-overviewLayout-rings-pink.png)<br>Розовая |
| ![](forreadme/modes/battery/overview-overviewLayout-rings-red.png)<br>Красная | ![](forreadme/modes/battery/overview-overviewLayout-rings-green.png)<br>Зелёная | ![](forreadme/modes/battery/overview-overviewLayout-rings-white.png)<br>Белая |  |

<p><strong>Полосы</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-bars-multicolor.png)<br>Разноцветная | ![](forreadme/modes/battery/overview-overviewLayout-bars-lilac.png)<br>Сиреневая | ![](forreadme/modes/battery/overview-overviewLayout-bars-blue.png)<br>Синяя | ![](forreadme/modes/battery/overview-overviewLayout-bars-pink.png)<br>Розовая |
| ![](forreadme/modes/battery/overview-overviewLayout-bars-red.png)<br>Красная | ![](forreadme/modes/battery/overview-overviewLayout-bars-green.png)<br>Зелёная | ![](forreadme/modes/battery/overview-overviewLayout-bars-white.png)<br>Белая |  |

<p><strong>Вложенные кольца</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-concentric-multicolor.png)<br>Разноцветная | ![](forreadme/modes/battery/overview-overviewLayout-concentric-lilac.png)<br>Сиреневая | ![](forreadme/modes/battery/overview-overviewLayout-concentric-blue.png)<br>Синяя | ![](forreadme/modes/battery/overview-overviewLayout-concentric-pink.png)<br>Розовая |
| ![](forreadme/modes/battery/overview-overviewLayout-concentric-red.png)<br>Красная | ![](forreadme/modes/battery/overview-overviewLayout-concentric-green.png)<br>Зелёная | ![](forreadme/modes/battery/overview-overviewLayout-concentric-white.png)<br>Белая |  |

<p><strong>Вложенные полукруги</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-semicircles-multicolor.png)<br>Разноцветная | ![](forreadme/modes/battery/overview-overviewLayout-semicircles-lilac.png)<br>Сиреневая | ![](forreadme/modes/battery/overview-overviewLayout-semicircles-blue.png)<br>Синяя | ![](forreadme/modes/battery/overview-overviewLayout-semicircles-pink.png)<br>Розовая |
| ![](forreadme/modes/battery/overview-overviewLayout-semicircles-red.png)<br>Красная | ![](forreadme/modes/battery/overview-overviewLayout-semicircles-green.png)<br>Зелёная | ![](forreadme/modes/battery/overview-overviewLayout-semicircles-white.png)<br>Белая |  |

<p><strong>Battery Overview: Анимация и проценты · число устройств</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-animated-1-multicolor.png)<br>1 устройство | ![](forreadme/modes/battery/overview-animated-2-multicolor.png)<br>2 устройства | ![](forreadme/modes/battery/overview-animated-3-multicolor.png)<br>3 устройства | ![](forreadme/modes/battery/overview-animated-4-multicolor.png)<br>4 устройства |

<p><strong>Battery Overview: Два кольца · число устройств</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-rings-1-multicolor.png)<br>1 устройство | ![](forreadme/modes/battery/overview-rings-2-multicolor.png)<br>2 устройства | ![](forreadme/modes/battery/overview-rings-3-multicolor.png)<br>3 устройства | ![](forreadme/modes/battery/overview-rings-4-multicolor.png)<br>4 устройства |

<p><strong>Battery Overview: Полосы · число устройств</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-bars-1-multicolor.png)<br>1 устройство | ![](forreadme/modes/battery/overview-bars-2-multicolor.png)<br>2 устройства | ![](forreadme/modes/battery/overview-bars-3-multicolor.png)<br>3 устройства | ![](forreadme/modes/battery/overview-bars-4-multicolor.png)<br>4 устройства |

<p><strong>Battery Overview: Вложенные кольца · число устройств</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-concentric-1-multicolor.png)<br>1 устройство | ![](forreadme/modes/battery/overview-concentric-2-multicolor.png)<br>2 устройства | ![](forreadme/modes/battery/overview-concentric-3-multicolor.png)<br>3 устройства | ![](forreadme/modes/battery/overview-concentric-4-multicolor.png)<br>4 устройства |

<p><strong>Battery Overview: Вложенные полукруги · число устройств</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-semicircles-1-multicolor.png)<br>1 устройство | ![](forreadme/modes/battery/overview-semicircles-2-multicolor.png)<br>2 устройства | ![](forreadme/modes/battery/overview-semicircles-3-multicolor.png)<br>3 устройства | ![](forreadme/modes/battery/overview-semicircles-4-multicolor.png)<br>4 устройства |

<p><strong>Battery Device: Типы устройств</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/device-laptop-multicolor.png)<br>Ноутбук | ![](forreadme/modes/battery/device-buds-multicolor.png)<br>Наушники | ![](forreadme/modes/battery/device-mouse-multicolor.png)<br>Мышь | ![](forreadme/modes/battery/device-keys-multicolor.png)<br>Клавиатура |

<p><strong>Battery Device: Состояния устройства</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/device-state-online-multicolor.png)<br>Подключено | ![](forreadme/modes/battery/device-state-charging-multicolor.png)<br>На зарядке | ![](forreadme/modes/battery/device-state-empty-multicolor.png)<br>Разряжено | ![](forreadme/modes/battery/device-state-offline-multicolor.png)<br>Не подключено |

<p><strong>Battery Overview: Анимация и проценты · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-animated-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/battery/overview-overviewLayout-animated-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/battery/overview-overviewLayout-animated-neither-multicolor.png)<br>Без обоих |

<p><strong>Battery Overview: Два кольца · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-rings-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/battery/overview-overviewLayout-rings-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/battery/overview-overviewLayout-rings-neither-multicolor.png)<br>Без обоих |

<p><strong>Battery Overview: Полосы · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-bars-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/battery/overview-overviewLayout-bars-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/battery/overview-overviewLayout-bars-neither-multicolor.png)<br>Без обоих |

<p><strong>Battery Overview: Вложенные кольца · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-concentric-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/battery/overview-overviewLayout-concentric-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/battery/overview-overviewLayout-concentric-neither-multicolor.png)<br>Без обоих |

<p><strong>Battery Overview: Вложенные полукруги · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/battery/overview-overviewLayout-semicircles-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/battery/overview-overviewLayout-semicircles-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/battery/overview-overviewLayout-semicircles-neither-multicolor.png)<br>Без обоих |

<p><strong>Battery Overview: Встроенные темы</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/battery/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/battery/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/battery/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/battery/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/battery/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/battery/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/battery/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/battery/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/battery/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>Все семь палитр клавиш</strong></p>

<p><strong>Батарея устройства</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/palette-device-multicolor.png)<br>Разноцветная | ![](forreadme/modes/battery/palette-device-lilac.png)<br>Сиреневая | ![](forreadme/modes/battery/palette-device-blue.png)<br>Синяя | ![](forreadme/modes/battery/palette-device-pink.png)<br>Розовая |
| ![](forreadme/modes/battery/palette-device-red.png)<br>Красная | ![](forreadme/modes/battery/palette-device-green.png)<br>Зелёная | ![](forreadme/modes/battery/palette-device-white.png)<br>Белая |  |

<p><strong>Карусель батарей</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/palette-carousel-multicolor.png)<br>Разноцветная | ![](forreadme/modes/battery/palette-carousel-lilac.png)<br>Сиреневая | ![](forreadme/modes/battery/palette-carousel-blue.png)<br>Синяя | ![](forreadme/modes/battery/palette-carousel-pink.png)<br>Розовая |
| ![](forreadme/modes/battery/palette-carousel-red.png)<br>Красная | ![](forreadme/modes/battery/palette-carousel-green.png)<br>Зелёная | ![](forreadme/modes/battery/palette-carousel-white.png)<br>Белая |  |

<p><strong>Обзор батарей</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/battery/palette-overview-multicolor.png)<br>Разноцветная | ![](forreadme/modes/battery/palette-overview-lilac.png)<br>Сиреневая | ![](forreadme/modes/battery/palette-overview-blue.png)<br>Синяя | ![](forreadme/modes/battery/palette-overview-pink.png)<br>Розовая |
| ![](forreadme/modes/battery/palette-overview-red.png)<br>Красная | ![](forreadme/modes/battery/palette-overview-green.png)<br>Зелёная | ![](forreadme/modes/battery/palette-overview-white.png)<br>Белая |  |

<p><strong>Заголовок, декор и анимация</strong></p>

<p><strong>Battery Device</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/battery/device-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/battery/device-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/battery/device-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/battery/device-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/battery/device-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/battery/device-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/battery/device-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Battery Carousel</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/battery/carousel-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/battery/carousel-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/battery/carousel-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/battery/carousel-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/battery/carousel-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/battery/carousel-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/battery/carousel-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Battery Overview</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/battery/overview-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/battery/overview-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/battery/overview-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/battery/overview-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/battery/overview-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/battery/overview-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/battery/overview-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

### System Monitor

<p><strong>System Metric: Все системные показатели</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/system/metric-metric-cpu-multicolor.png)<br>Загрузка CPU | ![](forreadme/modes/system/metric-metric-ram-multicolor.png)<br>Использование памяти | ![](forreadme/modes/system/metric-metric-ramUsed-multicolor.png)<br>Используемая память (ГиБ) | ![](forreadme/modes/system/metric-metric-diskFree-multicolor.png)<br>Свободно на диске (ГиБ) | ![](forreadme/modes/system/metric-metric-diskUsed-multicolor.png)<br>Диск занят |
| ![](forreadme/modes/system/metric-metric-download-multicolor.png)<br>Скорость загрузки | ![](forreadme/modes/system/metric-metric-upload-multicolor.png)<br>Скорость отдачи | ![](forreadme/modes/system/metric-metric-load-multicolor.png)<br>Средняя нагрузка | ![](forreadme/modes/system/metric-metric-uptime-multicolor.png)<br>Время работы (ч) | ![](forreadme/modes/system/metric-metric-userCPU-multicolor.png)<br>Загрузка CPU приложениями |
| ![](forreadme/modes/system/metric-metric-kernelCPU-multicolor.png)<br>Загрузка CPU ядром | ![](forreadme/modes/system/metric-metric-idleCPU-multicolor.png)<br>Простой CPU | ![](forreadme/modes/system/metric-metric-cores-multicolor.png)<br>Активные ядра | ![](forreadme/modes/system/metric-metric-gpu-multicolor.png)<br>Загрузка GPU (если доступна) | ![](forreadme/modes/system/metric-metric-cpuTemp-multicolor.png)<br>Средняя температура CPU (°C, HID при наличии) |
| ![](forreadme/modes/system/metric-metric-cpuPeak-multicolor.png)<br>Наибольшая температура CPU (°C, HID при наличии) | ![](forreadme/modes/system/metric-metric-gpuTemp-multicolor.png)<br>Средняя температура GPU (°C, HID при наличии) | ![](forreadme/modes/system/metric-metric-gpuPeak-multicolor.png)<br>Наибольшая температура GPU (°C, HID при наличии) | ![](forreadme/modes/system/metric-metric-ramActive-multicolor.png)<br>Активная память (ГиБ) | ![](forreadme/modes/system/metric-metric-ramInactive-multicolor.png)<br>Неактивная память (ГиБ) |
| ![](forreadme/modes/system/metric-metric-ramPurgeable-multicolor.png)<br>Очищаемая память (ГиБ) | ![](forreadme/modes/system/metric-metric-ramAvailable-multicolor.png)<br>Оценка доступной памяти (ГиБ) | ![](forreadme/modes/system/metric-metric-ramFree-multicolor.png)<br>Свободная память (ГиБ) | ![](forreadme/modes/system/metric-metric-ramTotal-multicolor.png)<br>Всего памяти (ГиБ) | ![](forreadme/modes/system/metric-metric-ramWired-multicolor.png)<br>Закреплённая память (ГиБ) |
| ![](forreadme/modes/system/metric-metric-compressed-multicolor.png)<br>Сжатая память (ГиБ) | ![](forreadme/modes/system/metric-metric-swap-multicolor.png)<br>Занятый своп (ГиБ) | ![](forreadme/modes/system/metric-metric-swapFree-multicolor.png)<br>Свободный своп (ГиБ) | ![](forreadme/modes/system/metric-metric-swapTotal-multicolor.png)<br>Объём свопа (ГиБ) | ![](forreadme/modes/system/metric-metric-diskOccupied-multicolor.png)<br>Занято на диске (ГиБ) |
| ![](forreadme/modes/system/metric-metric-charging-multicolor.png)<br>Идёт зарядка | ![](forreadme/modes/system/metric-metric-diskTotal-multicolor.png)<br>Объём диска (ГиБ) | ![](forreadme/modes/system/metric-metric-load5-multicolor.png)<br>Средняя нагрузка за 5 минут | ![](forreadme/modes/system/metric-metric-load15-multicolor.png)<br>Средняя нагрузка за 15 минут | ![](forreadme/modes/system/metric-metric-thermal-multicolor.png)<br>Тепловое состояние системы |
| ![](forreadme/modes/system/metric-metric-lowPower-multicolor.png)<br>Режим энергосбережения | ![](forreadme/modes/system/metric-metric-charge-multicolor.png)<br>Заряд аккумулятора | ![](forreadme/modes/system/metric-metric-temperature-multicolor.png)<br>Температура аккумулятора (°C) | ![](forreadme/modes/system/metric-metric-cycles-multicolor.png)<br>Циклы аккумулятора | ![](forreadme/modes/system/metric-metric-voltage-multicolor.png)<br>Напряжение аккумулятора (В) |
| ![](forreadme/modes/system/metric-metric-current-multicolor.png)<br>Ток аккумулятора (А) | ![](forreadme/modes/system/metric-metric-power-multicolor.png)<br>Мощность аккумулятора (±Вт) | ![](forreadme/modes/system/metric-metric-health-multicolor.png)<br>Оценка состояния аккумулятора |  |  |

<p><strong>Metric Graph: Графики истории</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/system/graph-metric-cpu-multicolor.png)<br>Загрузка CPU | ![](forreadme/modes/system/graph-metric-ram-multicolor.png)<br>Использование памяти | ![](forreadme/modes/system/graph-metric-ramUsed-multicolor.png)<br>Используемая память (ГиБ) | ![](forreadme/modes/system/graph-metric-diskFree-multicolor.png)<br>Свободно на диске (ГиБ) | ![](forreadme/modes/system/graph-metric-diskUsed-multicolor.png)<br>Диск занят |
| ![](forreadme/modes/system/graph-metric-download-multicolor.png)<br>Скорость загрузки | ![](forreadme/modes/system/graph-metric-upload-multicolor.png)<br>Скорость отдачи | ![](forreadme/modes/system/graph-metric-load-multicolor.png)<br>Средняя нагрузка | ![](forreadme/modes/system/graph-metric-uptime-multicolor.png)<br>Время работы (ч) | ![](forreadme/modes/system/graph-metric-userCPU-multicolor.png)<br>Загрузка CPU приложениями |
| ![](forreadme/modes/system/graph-metric-kernelCPU-multicolor.png)<br>Загрузка CPU ядром | ![](forreadme/modes/system/graph-metric-idleCPU-multicolor.png)<br>Простой CPU | ![](forreadme/modes/system/graph-metric-cores-multicolor.png)<br>Активные ядра | ![](forreadme/modes/system/graph-metric-gpu-multicolor.png)<br>Загрузка GPU (если доступна) | ![](forreadme/modes/system/graph-metric-cpuTemp-multicolor.png)<br>Средняя температура CPU (°C, HID при наличии) |
| ![](forreadme/modes/system/graph-metric-cpuPeak-multicolor.png)<br>Наибольшая температура CPU (°C, HID при наличии) | ![](forreadme/modes/system/graph-metric-gpuTemp-multicolor.png)<br>Средняя температура GPU (°C, HID при наличии) | ![](forreadme/modes/system/graph-metric-gpuPeak-multicolor.png)<br>Наибольшая температура GPU (°C, HID при наличии) | ![](forreadme/modes/system/graph-metric-ramActive-multicolor.png)<br>Активная память (ГиБ) | ![](forreadme/modes/system/graph-metric-ramInactive-multicolor.png)<br>Неактивная память (ГиБ) |
| ![](forreadme/modes/system/graph-metric-ramPurgeable-multicolor.png)<br>Очищаемая память (ГиБ) | ![](forreadme/modes/system/graph-metric-ramAvailable-multicolor.png)<br>Оценка доступной памяти (ГиБ) | ![](forreadme/modes/system/graph-metric-ramFree-multicolor.png)<br>Свободная память (ГиБ) | ![](forreadme/modes/system/graph-metric-ramTotal-multicolor.png)<br>Всего памяти (ГиБ) | ![](forreadme/modes/system/graph-metric-ramWired-multicolor.png)<br>Закреплённая память (ГиБ) |
| ![](forreadme/modes/system/graph-metric-compressed-multicolor.png)<br>Сжатая память (ГиБ) | ![](forreadme/modes/system/graph-metric-swap-multicolor.png)<br>Занятый своп (ГиБ) | ![](forreadme/modes/system/graph-metric-swapFree-multicolor.png)<br>Свободный своп (ГиБ) | ![](forreadme/modes/system/graph-metric-swapTotal-multicolor.png)<br>Объём свопа (ГиБ) | ![](forreadme/modes/system/graph-metric-diskOccupied-multicolor.png)<br>Занято на диске (ГиБ) |
| ![](forreadme/modes/system/graph-metric-charging-multicolor.png)<br>Идёт зарядка | ![](forreadme/modes/system/graph-metric-diskTotal-multicolor.png)<br>Объём диска (ГиБ) | ![](forreadme/modes/system/graph-metric-load5-multicolor.png)<br>Средняя нагрузка за 5 минут | ![](forreadme/modes/system/graph-metric-load15-multicolor.png)<br>Средняя нагрузка за 15 минут | ![](forreadme/modes/system/graph-metric-thermal-multicolor.png)<br>Тепловое состояние системы |
| ![](forreadme/modes/system/graph-metric-lowPower-multicolor.png)<br>Режим энергосбережения | ![](forreadme/modes/system/graph-metric-charge-multicolor.png)<br>Заряд аккумулятора | ![](forreadme/modes/system/graph-metric-temperature-multicolor.png)<br>Температура аккумулятора (°C) | ![](forreadme/modes/system/graph-metric-cycles-multicolor.png)<br>Циклы аккумулятора | ![](forreadme/modes/system/graph-metric-voltage-multicolor.png)<br>Напряжение аккумулятора (В) |
| ![](forreadme/modes/system/graph-metric-current-multicolor.png)<br>Ток аккумулятора (А) | ![](forreadme/modes/system/graph-metric-power-multicolor.png)<br>Мощность аккумулятора (±Вт) | ![](forreadme/modes/system/graph-metric-health-multicolor.png)<br>Оценка состояния аккумулятора |  |  |

<p><strong>System Metric: Встроенные темы</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/system/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/system/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/system/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/system/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/system/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/system/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/system/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/system/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/system/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/system/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>Все семь палитр клавиш</strong></p>

<p><strong>Показатель системы</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/system/palette-metric-multicolor.png)<br>Разноцветная | ![](forreadme/modes/system/palette-metric-lilac.png)<br>Сиреневая | ![](forreadme/modes/system/palette-metric-blue.png)<br>Синяя | ![](forreadme/modes/system/palette-metric-pink.png)<br>Розовая |
| ![](forreadme/modes/system/palette-metric-red.png)<br>Красная | ![](forreadme/modes/system/palette-metric-green.png)<br>Зелёная | ![](forreadme/modes/system/palette-metric-white.png)<br>Белая |  |

<p><strong>Обзор системы</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/system/palette-overview-multicolor.png)<br>Разноцветная | ![](forreadme/modes/system/palette-overview-lilac.png)<br>Сиреневая | ![](forreadme/modes/system/palette-overview-blue.png)<br>Синяя | ![](forreadme/modes/system/palette-overview-pink.png)<br>Розовая |
| ![](forreadme/modes/system/palette-overview-red.png)<br>Красная | ![](forreadme/modes/system/palette-overview-green.png)<br>Зелёная | ![](forreadme/modes/system/palette-overview-white.png)<br>Белая |  |

<p><strong>График показателя</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/system/palette-graph-multicolor.png)<br>Разноцветная | ![](forreadme/modes/system/palette-graph-lilac.png)<br>Сиреневая | ![](forreadme/modes/system/palette-graph-blue.png)<br>Синяя | ![](forreadme/modes/system/palette-graph-pink.png)<br>Розовая |
| ![](forreadme/modes/system/palette-graph-red.png)<br>Красная | ![](forreadme/modes/system/palette-graph-green.png)<br>Зелёная | ![](forreadme/modes/system/palette-graph-white.png)<br>Белая |  |

<p><strong>Карусель показателей</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/system/palette-carousel-multicolor.png)<br>Разноцветная | ![](forreadme/modes/system/palette-carousel-lilac.png)<br>Сиреневая | ![](forreadme/modes/system/palette-carousel-blue.png)<br>Синяя | ![](forreadme/modes/system/palette-carousel-pink.png)<br>Розовая |
| ![](forreadme/modes/system/palette-carousel-red.png)<br>Красная | ![](forreadme/modes/system/palette-carousel-green.png)<br>Зелёная | ![](forreadme/modes/system/palette-carousel-white.png)<br>Белая |  |

<p><strong>Заголовок, декор и анимация</strong></p>

<p><strong>System Metric</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/system/metric-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/system/metric-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/system/metric-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/system/metric-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/system/metric-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/system/metric-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/system/metric-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>System Overview</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/system/overview-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/system/overview-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/system/overview-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/system/overview-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/system/overview-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/system/overview-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/system/overview-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Metric Graph</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/system/graph-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/system/graph-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/system/graph-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/system/graph-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/system/graph-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/system/graph-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/system/graph-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Metric Carousel</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/system/carousel-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/system/carousel-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/system/carousel-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/system/carousel-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/system/carousel-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/system/carousel-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/system/carousel-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

### Activity Tracker

<p><strong>Activity Time: Периоды активности</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/time-period-today-multicolor.png)<br>Сегодня | ![](forreadme/modes/activity/time-period-session-multicolor.png)<br>Текущая сессия | ![](forreadme/modes/activity/time-period-last7-multicolor.png)<br>Последние 7 дней | ![](forreadme/modes/activity/time-period-last30-multicolor.png)<br>Последние 30 дней | ![](forreadme/modes/activity/time-period-yesterday-multicolor.png)<br>Вчера |
| ![](forreadme/modes/activity/time-period-week-multicolor.png)<br>Эта неделя | ![](forreadme/modes/activity/time-period-lastWeek-multicolor.png)<br>Прошлая неделя | ![](forreadme/modes/activity/time-period-month-multicolor.png)<br>Этот месяц | ![](forreadme/modes/activity/time-period-lastMonth-multicolor.png)<br>Прошлый месяц | ![](forreadme/modes/activity/time-period-year-multicolor.png)<br>Этот год |
| ![](forreadme/modes/activity/time-period-lifetime-multicolor.png)<br>Всё время |  |  |  |  |

<p><strong>Application Time: Периоды активности</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/application-period-today-multicolor.png)<br>Сегодня | ![](forreadme/modes/activity/application-period-session-multicolor.png)<br>Текущая сессия | ![](forreadme/modes/activity/application-period-last7-multicolor.png)<br>Последние 7 дней | ![](forreadme/modes/activity/application-period-last30-multicolor.png)<br>Последние 30 дней | ![](forreadme/modes/activity/application-period-yesterday-multicolor.png)<br>Вчера |
| ![](forreadme/modes/activity/application-period-week-multicolor.png)<br>Эта неделя | ![](forreadme/modes/activity/application-period-lastWeek-multicolor.png)<br>Прошлая неделя | ![](forreadme/modes/activity/application-period-month-multicolor.png)<br>Этот месяц | ![](forreadme/modes/activity/application-period-lastMonth-multicolor.png)<br>Прошлый месяц | ![](forreadme/modes/activity/application-period-year-multicolor.png)<br>Этот год |
| ![](forreadme/modes/activity/application-period-lifetime-multicolor.png)<br>Всё время |  |  |  |  |

<p><strong>Activity Goal: Периоды целей</strong></p>

<p><strong>День</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/goal-goalPeriod-today-multicolor.png)<br>Разноцветная | ![](forreadme/modes/activity/goal-goalPeriod-today-lilac.png)<br>Сиреневая | ![](forreadme/modes/activity/goal-goalPeriod-today-blue.png)<br>Синяя | ![](forreadme/modes/activity/goal-goalPeriod-today-pink.png)<br>Розовая |
| ![](forreadme/modes/activity/goal-goalPeriod-today-red.png)<br>Красная | ![](forreadme/modes/activity/goal-goalPeriod-today-green.png)<br>Зелёная | ![](forreadme/modes/activity/goal-goalPeriod-today-white.png)<br>Белая |  |

<p><strong>Неделя</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/goal-goalPeriod-week-multicolor.png)<br>Разноцветная | ![](forreadme/modes/activity/goal-goalPeriod-week-lilac.png)<br>Сиреневая | ![](forreadme/modes/activity/goal-goalPeriod-week-blue.png)<br>Синяя | ![](forreadme/modes/activity/goal-goalPeriod-week-pink.png)<br>Розовая |
| ![](forreadme/modes/activity/goal-goalPeriod-week-red.png)<br>Красная | ![](forreadme/modes/activity/goal-goalPeriod-week-green.png)<br>Зелёная | ![](forreadme/modes/activity/goal-goalPeriod-week-white.png)<br>Белая |  |

<p><strong>Activity Goal: Встроенные темы</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/activity/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/activity/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/activity/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/activity/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/activity/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/activity/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/activity/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/activity/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/activity/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>Все семь палитр клавиш</strong></p>

<p><strong>Активное время</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/palette-time-multicolor.png)<br>Разноцветная | ![](forreadme/modes/activity/palette-time-lilac.png)<br>Сиреневая | ![](forreadme/modes/activity/palette-time-blue.png)<br>Синяя | ![](forreadme/modes/activity/palette-time-pink.png)<br>Розовая |
| ![](forreadme/modes/activity/palette-time-red.png)<br>Красная | ![](forreadme/modes/activity/palette-time-green.png)<br>Зелёная | ![](forreadme/modes/activity/palette-time-white.png)<br>Белая |  |

<p><strong>Время в приложении</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/palette-application-multicolor.png)<br>Разноцветная | ![](forreadme/modes/activity/palette-application-lilac.png)<br>Сиреневая | ![](forreadme/modes/activity/palette-application-blue.png)<br>Синяя | ![](forreadme/modes/activity/palette-application-pink.png)<br>Розовая |
| ![](forreadme/modes/activity/palette-application-red.png)<br>Красная | ![](forreadme/modes/activity/palette-application-green.png)<br>Зелёная | ![](forreadme/modes/activity/palette-application-white.png)<br>Белая |  |

<p><strong>Цель активности</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/palette-goal-multicolor.png)<br>Разноцветная | ![](forreadme/modes/activity/palette-goal-lilac.png)<br>Сиреневая | ![](forreadme/modes/activity/palette-goal-blue.png)<br>Синяя | ![](forreadme/modes/activity/palette-goal-pink.png)<br>Розовая |
| ![](forreadme/modes/activity/palette-goal-red.png)<br>Красная | ![](forreadme/modes/activity/palette-goal-green.png)<br>Зелёная | ![](forreadme/modes/activity/palette-goal-white.png)<br>Белая |  |

<p><strong>График активности</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/palette-graph-multicolor.png)<br>Разноцветная | ![](forreadme/modes/activity/palette-graph-lilac.png)<br>Сиреневая | ![](forreadme/modes/activity/palette-graph-blue.png)<br>Синяя | ![](forreadme/modes/activity/palette-graph-pink.png)<br>Розовая |
| ![](forreadme/modes/activity/palette-graph-red.png)<br>Красная | ![](forreadme/modes/activity/palette-graph-green.png)<br>Зелёная | ![](forreadme/modes/activity/palette-graph-white.png)<br>Белая |  |

<p><strong>Управление учётом времени</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/activity/palette-control-multicolor.png)<br>Разноцветная | ![](forreadme/modes/activity/palette-control-lilac.png)<br>Сиреневая | ![](forreadme/modes/activity/palette-control-blue.png)<br>Синяя | ![](forreadme/modes/activity/palette-control-pink.png)<br>Розовая |
| ![](forreadme/modes/activity/palette-control-red.png)<br>Красная | ![](forreadme/modes/activity/palette-control-green.png)<br>Зелёная | ![](forreadme/modes/activity/palette-control-white.png)<br>Белая |  |

<p><strong>Заголовок, декор и анимация</strong></p>

<p><strong>Activity Time</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/activity/time-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/activity/time-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/activity/time-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/activity/time-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/activity/time-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/activity/time-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/activity/time-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Application Time</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/activity/application-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/activity/application-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/activity/application-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/activity/application-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/activity/application-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/activity/application-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/activity/application-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Activity Goal</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/activity/goal-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/activity/goal-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/activity/goal-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/activity/goal-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/activity/goal-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/activity/goal-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/activity/goal-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Activity Graph</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/activity/graph-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/activity/graph-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/activity/graph-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/activity/graph-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/activity/graph-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/activity/graph-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/activity/graph-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Activity Control</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/activity/control-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/activity/control-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/activity/control-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/activity/control-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/activity/control-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/activity/control-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/activity/control-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

### Calendar

<p><strong>Calendar Today: Макеты на сегодня</strong></p>

<p><strong>Крупное число</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-todayDisplay-count-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/today-todayDisplay-count-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/today-todayDisplay-count-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/today-todayDisplay-count-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/today-todayDisplay-count-pink.png)<br>Розовая | ![](forreadme/modes/calendar/today-todayDisplay-count-red.png)<br>Красная | ![](forreadme/modes/calendar/today-todayDisplay-count-green.png)<br>Зелёная | ![](forreadme/modes/calendar/today-todayDisplay-count-white.png)<br>Белая |

<p><strong>Раздельный подсчёт</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-todayDisplay-split-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/today-todayDisplay-split-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/today-todayDisplay-split-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/today-todayDisplay-split-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/today-todayDisplay-split-pink.png)<br>Розовая | ![](forreadme/modes/calendar/today-todayDisplay-split-red.png)<br>Красная | ![](forreadme/modes/calendar/today-todayDisplay-split-green.png)<br>Зелёная | ![](forreadme/modes/calendar/today-todayDisplay-split-white.png)<br>Белая |

<p><strong>Прогресс выполнения задач</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-todayDisplay-progress-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/today-todayDisplay-progress-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/today-todayDisplay-progress-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/today-todayDisplay-progress-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/today-todayDisplay-progress-pink.png)<br>Розовая | ![](forreadme/modes/calendar/today-todayDisplay-progress-red.png)<br>Красная | ![](forreadme/modes/calendar/today-todayDisplay-progress-green.png)<br>Зелёная | ![](forreadme/modes/calendar/today-todayDisplay-progress-white.png)<br>Белая |

<p><strong>Calendar Today: Подсчёт событий</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-todayMode-remaining-multicolor.png)<br>Осталось | ![](forreadme/modes/calendar/today-todayMode-total-multicolor.png)<br>Все события | ![](forreadme/modes/calendar/today-todayMode-current-multicolor.png)<br>Текущие события | ![](forreadme/modes/calendar/today-todayMode-elapsed-multicolor.png)<br>Прошедшие события |

<p><strong>Calendar Today: События и напоминания</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-content-both-multicolor.png)<br>События и напоминания | ![](forreadme/modes/calendar/today-content-events-multicolor.png)<br>Только события | ![](forreadme/modes/calendar/today-content-tasks-multicolor.png)<br>Только напоминания |

<p><strong>Calendar Tomorrow: События и напоминания</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/tomorrow-content-both-multicolor.png)<br>События и напоминания | ![](forreadme/modes/calendar/tomorrow-content-events-multicolor.png)<br>Только события | ![](forreadme/modes/calendar/tomorrow-content-tasks-multicolor.png)<br>Только напоминания |

<p><strong>Calendar Overview: События и напоминания</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-content-both-multicolor.png)<br>События и напоминания | ![](forreadme/modes/calendar/overview-content-events-multicolor.png)<br>Только события | ![](forreadme/modes/calendar/overview-content-tasks-multicolor.png)<br>Только напоминания |

<p><strong>Calendar Tomorrow: Макеты на завтра</strong></p>

<p><strong>Крупное число</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-pink.png)<br>Розовая | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-red.png)<br>Красная | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-green.png)<br>Зелёная | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-white.png)<br>Белая |

<p><strong>Раздельный подсчёт</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-pink.png)<br>Розовая | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-red.png)<br>Красная | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-green.png)<br>Зелёная | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-white.png)<br>Белая |

<p><strong>Время первой и последней встречи</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-pink.png)<br>Розовая | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-red.png)<br>Красная | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-green.png)<br>Зелёная | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-white.png)<br>Белая |

<p><strong>Next Event: Макеты ближайшего события</strong></p>

<p><strong>Время и обратный отсчёт</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/next-nextDisplay-both-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/next-nextDisplay-both-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/next-nextDisplay-both-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/next-nextDisplay-both-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/next-nextDisplay-both-pink.png)<br>Розовая | ![](forreadme/modes/calendar/next-nextDisplay-both-red.png)<br>Красная | ![](forreadme/modes/calendar/next-nextDisplay-both-green.png)<br>Зелёная | ![](forreadme/modes/calendar/next-nextDisplay-both-white.png)<br>Белая |

<p><strong>Только время</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/next-nextDisplay-time-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/next-nextDisplay-time-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/next-nextDisplay-time-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/next-nextDisplay-time-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/next-nextDisplay-time-pink.png)<br>Розовая | ![](forreadme/modes/calendar/next-nextDisplay-time-red.png)<br>Красная | ![](forreadme/modes/calendar/next-nextDisplay-time-green.png)<br>Зелёная | ![](forreadme/modes/calendar/next-nextDisplay-time-white.png)<br>Белая |

<p><strong>Только обратный отсчёт</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/next-nextDisplay-countdown-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/next-nextDisplay-countdown-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/next-nextDisplay-countdown-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/next-nextDisplay-countdown-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/next-nextDisplay-countdown-pink.png)<br>Розовая | ![](forreadme/modes/calendar/next-nextDisplay-countdown-red.png)<br>Красная | ![](forreadme/modes/calendar/next-nextDisplay-countdown-green.png)<br>Зелёная | ![](forreadme/modes/calendar/next-nextDisplay-countdown-white.png)<br>Белая |

<p><strong>Reminders Due: Режимы напоминаний</strong></p>

<p><strong>На сегодня</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-today-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/reminders-reminderMode-today-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/reminders-reminderMode-today-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/reminders-reminderMode-today-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/reminders-reminderMode-today-pink.png)<br>Розовая | ![](forreadme/modes/calendar/reminders-reminderMode-today-red.png)<br>Красная | ![](forreadme/modes/calendar/reminders-reminderMode-today-green.png)<br>Зелёная | ![](forreadme/modes/calendar/reminders-reminderMode-today-white.png)<br>Белая |

<p><strong>На завтра</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-pink.png)<br>Розовая | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-red.png)<br>Красная | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-green.png)<br>Зелёная | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-white.png)<br>Белая |

<p><strong>Все незавершённые</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-all-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/reminders-reminderMode-all-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/reminders-reminderMode-all-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/reminders-reminderMode-all-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/reminders-reminderMode-all-pink.png)<br>Розовая | ![](forreadme/modes/calendar/reminders-reminderMode-all-red.png)<br>Красная | ![](forreadme/modes/calendar/reminders-reminderMode-all-green.png)<br>Зелёная | ![](forreadme/modes/calendar/reminders-reminderMode-all-white.png)<br>Белая |

<p><strong>Выполненные сегодня</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-completed-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/reminders-reminderMode-completed-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/reminders-reminderMode-completed-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/reminders-reminderMode-completed-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/reminders-reminderMode-completed-pink.png)<br>Розовая | ![](forreadme/modes/calendar/reminders-reminderMode-completed-red.png)<br>Красная | ![](forreadme/modes/calendar/reminders-reminderMode-completed-green.png)<br>Зелёная | ![](forreadme/modes/calendar/reminders-reminderMode-completed-white.png)<br>Белая |

<p><strong>Просроченные</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-overdue-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/reminders-reminderMode-overdue-pink.png)<br>Розовая | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-red.png)<br>Красная | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-green.png)<br>Зелёная | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-white.png)<br>Белая |

<p><strong>Ближайший срок</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-next-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/reminders-reminderMode-next-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/reminders-reminderMode-next-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/reminders-reminderMode-next-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/reminders-reminderMode-next-pink.png)<br>Розовая | ![](forreadme/modes/calendar/reminders-reminderMode-next-red.png)<br>Красная | ![](forreadme/modes/calendar/reminders-reminderMode-next-green.png)<br>Зелёная | ![](forreadme/modes/calendar/reminders-reminderMode-next-white.png)<br>Белая |

<p><strong>Calendar Overview: Макеты сводки</strong></p>

<p><strong>Сегодня и завтра</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-days-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/overview-overviewMode-days-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/overview-overviewMode-days-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/overview-overviewMode-days-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/overview-overviewMode-days-pink.png)<br>Розовая | ![](forreadme/modes/calendar/overview-overviewMode-days-red.png)<br>Красная | ![](forreadme/modes/calendar/overview-overviewMode-days-green.png)<br>Зелёная | ![](forreadme/modes/calendar/overview-overviewMode-days-white.png)<br>Белая |

<p><strong>Микрокалендарь</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-timeline-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/overview-overviewMode-timeline-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/overview-overviewMode-timeline-blue.png)<br>Синяя | ![](forreadme/modes/calendar/overview-overviewMode-timeline-pink.png)<br>Розовая |
| ![](forreadme/modes/calendar/overview-overviewMode-timeline-red.png)<br>Красная | ![](forreadme/modes/calendar/overview-overviewMode-timeline-green.png)<br>Зелёная | ![](forreadme/modes/calendar/overview-overviewMode-timeline-white.png)<br>Белая |  |

<p><strong>Эта неделя</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-week-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/overview-overviewMode-week-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/overview-overviewMode-week-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/overview-overviewMode-week-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/overview-overviewMode-week-pink.png)<br>Розовая | ![](forreadme/modes/calendar/overview-overviewMode-week-red.png)<br>Красная | ![](forreadme/modes/calendar/overview-overviewMode-week-green.png)<br>Зелёная | ![](forreadme/modes/calendar/overview-overviewMode-week-white.png)<br>Белая |

<p><strong>Остаток недели</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-pink.png)<br>Розовая | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-red.png)<br>Красная | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-green.png)<br>Зелёная | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-white.png)<br>Белая |

<p><strong>Следующая неделя</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-pink.png)<br>Розовая | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-red.png)<br>Красная | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-green.png)<br>Зелёная | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-white.png)<br>Белая |

<p><strong>Ближайший срок</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-deadline-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/overview-overviewMode-deadline-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/overview-overviewMode-deadline-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/overview-overviewMode-deadline-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/overview-overviewMode-deadline-pink.png)<br>Розовая | ![](forreadme/modes/calendar/overview-overviewMode-deadline-red.png)<br>Красная | ![](forreadme/modes/calendar/overview-overviewMode-deadline-green.png)<br>Зелёная | ![](forreadme/modes/calendar/overview-overviewMode-deadline-white.png)<br>Белая |

<p><strong>Выбранная дата</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-custom-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/overview-overviewMode-custom-multicolor.gif)<br>GIF | ![](forreadme/modes/calendar/overview-overviewMode-custom-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/overview-overviewMode-custom-blue.png)<br>Синяя |
| ![](forreadme/modes/calendar/overview-overviewMode-custom-pink.png)<br>Розовая | ![](forreadme/modes/calendar/overview-overviewMode-custom-red.png)<br>Красная | ![](forreadme/modes/calendar/overview-overviewMode-custom-green.png)<br>Зелёная | ![](forreadme/modes/calendar/overview-overviewMode-custom-white.png)<br>Белая |

<p><strong>Calendar Overview: Периоды Micro Calendar</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-timelineRange-today-multicolor.png)<br>Сегодня | ![](forreadme/modes/calendar/overview-timelineRange-tomorrow-multicolor.png)<br>Завтра | ![](forreadme/modes/calendar/overview-timelineRange-twoDays-multicolor.png)<br>Сегодня и завтра | ![](forreadme/modes/calendar/overview-timelineRange-week-multicolor.png)<br>Текущая календарная неделя |

<p><strong>Next Event: Дополнительные настройки отображения</strong></p>

|   |
|:-:|
| ![](forreadme/modes/calendar/private-title-multicolor.png)<br>Название события скрыто |

<p><strong>Calendar Tomorrow: Дополнительные настройки отображения</strong></p>

|   |   |
|:-:|:-:|
| ![](forreadme/modes/calendar/first-time-multicolor.png)<br>Время первой встречи | ![](forreadme/modes/calendar/first-title-multicolor.png)<br>Название первой встречи |

<p><strong>Calendar Today: Дополнительные настройки отображения</strong></p>

|   |
|:-:|
| ![](forreadme/modes/calendar/completed-multicolor.png)<br>Показаны выполненные задачи |

<p><strong>Calendar Overview: Дополнительные настройки отображения</strong></p>

|   |
|:-:|
| ![](forreadme/modes/calendar/source-colors-multicolor.png)<br>Цвета календарей на рамке |

<p><strong>Calendar Today: Крупное число · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-todayDisplay-count-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/today-todayDisplay-count-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/today-todayDisplay-count-neither-multicolor.png)<br>Без обоих |

<p><strong>Calendar Today: Раздельный подсчёт · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-todayDisplay-split-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/today-todayDisplay-split-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/today-todayDisplay-split-neither-multicolor.png)<br>Без обоих |

<p><strong>Calendar Today: Прогресс выполнения задач · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/today-todayDisplay-progress-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/today-todayDisplay-progress-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/today-todayDisplay-progress-neither-multicolor.png)<br>Без обоих |

<p><strong>Calendar Tomorrow: Крупное число · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-count-neither-multicolor.png)<br>Без обоих |

<p><strong>Calendar Tomorrow: Раздельный подсчёт · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-split-neither-multicolor.png)<br>Без обоих |

<p><strong>Calendar Tomorrow: Время первой и последней встречи · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/tomorrow-tomorrowDisplay-schedule-neither-multicolor.png)<br>Без обоих |

<p><strong>Next Event: Время и обратный отсчёт · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/next-nextDisplay-both-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/next-nextDisplay-both-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/next-nextDisplay-both-neither-multicolor.png)<br>Без обоих |

<p><strong>Next Event: Только время · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/next-nextDisplay-time-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/next-nextDisplay-time-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/next-nextDisplay-time-neither-multicolor.png)<br>Без обоих |

<p><strong>Next Event: Только обратный отсчёт · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/next-nextDisplay-countdown-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/next-nextDisplay-countdown-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/next-nextDisplay-countdown-neither-multicolor.png)<br>Без обоих |

<p><strong>Reminders Due: На сегодня · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-today-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/reminders-reminderMode-today-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/reminders-reminderMode-today-neither-multicolor.png)<br>Без обоих |

<p><strong>Reminders Due: На завтра · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/reminders-reminderMode-tomorrow-neither-multicolor.png)<br>Без обоих |

<p><strong>Reminders Due: Все незавершённые · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-all-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/reminders-reminderMode-all-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/reminders-reminderMode-all-neither-multicolor.png)<br>Без обоих |

<p><strong>Reminders Due: Выполненные сегодня · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-completed-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/reminders-reminderMode-completed-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/reminders-reminderMode-completed-neither-multicolor.png)<br>Без обоих |

<p><strong>Reminders Due: Просроченные · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-overdue-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/reminders-reminderMode-overdue-neither-multicolor.png)<br>Без обоих |

<p><strong>Reminders Due: Ближайший срок · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/reminders-reminderMode-next-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/reminders-reminderMode-next-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/reminders-reminderMode-next-neither-multicolor.png)<br>Без обоих |

<p><strong>Calendar Overview: Сегодня и завтра · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-days-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/overview-overviewMode-days-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/overview-overviewMode-days-neither-multicolor.png)<br>Без обоих |

<p><strong>Calendar Overview: Микрокалендарь · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-timeline-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/overview-overviewMode-timeline-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/overview-overviewMode-timeline-neither-multicolor.png)<br>Без обоих |

<p><strong>Calendar Overview: Эта неделя · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-week-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/overview-overviewMode-week-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/overview-overviewMode-week-neither-multicolor.png)<br>Без обоих |

<p><strong>Calendar Overview: Остаток недели · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/overview-overviewMode-weekLeft-neither-multicolor.png)<br>Без обоих |

<p><strong>Calendar Overview: Следующая неделя · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/overview-overviewMode-nextWeek-neither-multicolor.png)<br>Без обоих |

<p><strong>Calendar Overview: Ближайший срок · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-deadline-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/overview-overviewMode-deadline-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/overview-overviewMode-deadline-neither-multicolor.png)<br>Без обоих |

<p><strong>Calendar Overview: Выбранная дата · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/overview-overviewMode-custom-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/calendar/overview-overviewMode-custom-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/calendar/overview-overviewMode-custom-neither-multicolor.png)<br>Без обоих |

<p><strong>Calendar Today: Встроенные темы</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/calendar/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/calendar/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/calendar/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/calendar/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/calendar/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/calendar/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/calendar/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/calendar/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/calendar/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>Все семь палитр клавиш</strong></p>

<p><strong>Календарь на сегодня</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/palette-today-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/palette-today-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/palette-today-blue.png)<br>Синяя | ![](forreadme/modes/calendar/palette-today-pink.png)<br>Розовая |
| ![](forreadme/modes/calendar/palette-today-red.png)<br>Красная | ![](forreadme/modes/calendar/palette-today-green.png)<br>Зелёная | ![](forreadme/modes/calendar/palette-today-white.png)<br>Белая |  |

<p><strong>Календарь на завтра</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/palette-tomorrow-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/palette-tomorrow-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/palette-tomorrow-blue.png)<br>Синяя | ![](forreadme/modes/calendar/palette-tomorrow-pink.png)<br>Розовая |
| ![](forreadme/modes/calendar/palette-tomorrow-red.png)<br>Красная | ![](forreadme/modes/calendar/palette-tomorrow-green.png)<br>Зелёная | ![](forreadme/modes/calendar/palette-tomorrow-white.png)<br>Белая |  |

<p><strong>Следующее событие</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/palette-next-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/palette-next-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/palette-next-blue.png)<br>Синяя | ![](forreadme/modes/calendar/palette-next-pink.png)<br>Розовая |
| ![](forreadme/modes/calendar/palette-next-red.png)<br>Красная | ![](forreadme/modes/calendar/palette-next-green.png)<br>Зелёная | ![](forreadme/modes/calendar/palette-next-white.png)<br>Белая |  |

<p><strong>Задачи к сроку</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/palette-reminders-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/palette-reminders-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/palette-reminders-blue.png)<br>Синяя | ![](forreadme/modes/calendar/palette-reminders-pink.png)<br>Розовая |
| ![](forreadme/modes/calendar/palette-reminders-red.png)<br>Красная | ![](forreadme/modes/calendar/palette-reminders-green.png)<br>Зелёная | ![](forreadme/modes/calendar/palette-reminders-white.png)<br>Белая |  |

<p><strong>Обзор календаря</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/calendar/palette-overview-multicolor.png)<br>Разноцветная | ![](forreadme/modes/calendar/palette-overview-lilac.png)<br>Сиреневая | ![](forreadme/modes/calendar/palette-overview-blue.png)<br>Синяя | ![](forreadme/modes/calendar/palette-overview-pink.png)<br>Розовая |
| ![](forreadme/modes/calendar/palette-overview-red.png)<br>Красная | ![](forreadme/modes/calendar/palette-overview-green.png)<br>Зелёная | ![](forreadme/modes/calendar/palette-overview-white.png)<br>Белая |  |

<p><strong>Заголовок, декор и анимация</strong></p>

<p><strong>Calendar Today</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/calendar/today-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/calendar/today-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/calendar/today-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/calendar/today-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/calendar/today-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/calendar/today-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/calendar/today-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Calendar Tomorrow</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/calendar/tomorrow-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/calendar/tomorrow-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/calendar/tomorrow-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/calendar/tomorrow-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/calendar/tomorrow-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/calendar/tomorrow-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/calendar/tomorrow-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Next Event</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/calendar/next-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/calendar/next-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/calendar/next-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/calendar/next-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/calendar/next-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/calendar/next-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/calendar/next-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Reminders Due</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/calendar/reminders-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/calendar/reminders-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/calendar/reminders-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/calendar/reminders-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/calendar/reminders-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/calendar/reminders-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/calendar/reminders-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Calendar Overview</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/calendar/overview-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/calendar/overview-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/calendar/overview-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/calendar/overview-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/calendar/overview-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/calendar/overview-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/calendar/overview-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

### GitHub Contributions

<p><strong>Contribution Graph: Макеты графика</strong></p>

<p><strong>Только сетка</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/graph-layout-grid-multicolor.png)<br>Разноцветная | ![](forreadme/modes/github/graph-layout-grid-multicolor.gif)<br>GIF | ![](forreadme/modes/github/graph-layout-grid-lilac.png)<br>Сиреневая | ![](forreadme/modes/github/graph-layout-grid-blue.png)<br>Синяя |
| ![](forreadme/modes/github/graph-layout-grid-pink.png)<br>Розовая | ![](forreadme/modes/github/graph-layout-grid-red.png)<br>Красная | ![](forreadme/modes/github/graph-layout-grid-green.png)<br>Зелёная | ![](forreadme/modes/github/graph-layout-grid-white.png)<br>Белая |

<p><strong>Сетка и число</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/graph-layout-overlay-multicolor.png)<br>Разноцветная | ![](forreadme/modes/github/graph-layout-overlay-multicolor.gif)<br>GIF | ![](forreadme/modes/github/graph-layout-overlay-lilac.png)<br>Сиреневая | ![](forreadme/modes/github/graph-layout-overlay-blue.png)<br>Синяя |
| ![](forreadme/modes/github/graph-layout-overlay-pink.png)<br>Розовая | ![](forreadme/modes/github/graph-layout-overlay-red.png)<br>Красная | ![](forreadme/modes/github/graph-layout-overlay-green.png)<br>Зелёная | ![](forreadme/modes/github/graph-layout-overlay-white.png)<br>Белая |

<p><strong>Логотип и число</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/graph-layout-logo-multicolor.png)<br>Разноцветная | ![](forreadme/modes/github/graph-layout-logo-multicolor.gif)<br>GIF | ![](forreadme/modes/github/graph-layout-logo-lilac.png)<br>Сиреневая | ![](forreadme/modes/github/graph-layout-logo-blue.png)<br>Синяя |
| ![](forreadme/modes/github/graph-layout-logo-pink.png)<br>Розовая | ![](forreadme/modes/github/graph-layout-logo-red.png)<br>Красная | ![](forreadme/modes/github/graph-layout-logo-green.png)<br>Зелёная | ![](forreadme/modes/github/graph-layout-logo-white.png)<br>Белая |

<p><strong>Contribution Count: Периоды вкладов</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/count-period-today-multicolor.png)<br>Сегодня | ![](forreadme/modes/github/count-period-week-multicolor.png)<br>Эта неделя | ![](forreadme/modes/github/count-period-month-multicolor.png)<br>Этот месяц | ![](forreadme/modes/github/count-period-year-multicolor.png)<br>Этот год | ![](forreadme/modes/github/count-period-last365-multicolor.png)<br>Последние 365 дней |
| ![](forreadme/modes/github/count-period-yesterday-multicolor.png)<br>Вчера | ![](forreadme/modes/github/count-period-last7-multicolor.png)<br>Последние 7 дней | ![](forreadme/modes/github/count-period-last30-multicolor.png)<br>Последние 30 дней | ![](forreadme/modes/github/count-period-lifetime-multicolor.png)<br>Всё время |  |

<p><strong>Contribution Graph: Источники данных графика</strong></p>

|   |   |
|:-:|:-:|
| ![](forreadme/modes/github/graph-source-all-multicolor.png)<br>Все вклады | ![](forreadme/modes/github/graph-source-commits-multicolor.png)<br>Только коммиты · 7 недель |

<p><strong>Contribution Graph: Период графика</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/graph-weeks-4-multicolor.png)<br>4 | ![](forreadme/modes/github/graph-weeks-7-multicolor.png)<br>7 | ![](forreadme/modes/github/graph-weeks-8-multicolor.png)<br>8 | ![](forreadme/modes/github/graph-weeks-12-multicolor.png)<br>12 |

<p><strong>Contribution Graph: Начало недели</strong></p>

|   |   |
|:-:|:-:|
| ![](forreadme/modes/github/week-monday-multicolor.png)<br>Неделя начинается с понедельника | ![](forreadme/modes/github/week-sunday-multicolor.png)<br>Неделя начинается с воскресенья |

<p><strong>Contribution Streak: Серии вкладов</strong></p>

|   |   |
|:-:|:-:|
| ![](forreadme/modes/github/streak-false-multicolor.png)<br>Текущая серия | ![](forreadme/modes/github/streak-true-multicolor.png)<br>Самая длинная серия |

<p><strong>Contribution Graph: Только сетка · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/github/graph-layout-grid-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/github/graph-layout-grid-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/github/graph-layout-grid-neither-multicolor.png)<br>Без обоих |

<p><strong>Contribution Graph: Сетка и число · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/github/graph-layout-overlay-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/github/graph-layout-overlay-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/github/graph-layout-overlay-neither-multicolor.png)<br>Без обоих |

<p><strong>Contribution Graph: Логотип и число · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/github/graph-layout-logo-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/github/graph-layout-logo-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/github/graph-layout-logo-neither-multicolor.png)<br>Без обоих |

<p><strong>Contribution Graph: Встроенные темы</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/github/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/github/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/github/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/github/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/github/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/github/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/github/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/github/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/github/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>Все семь палитр клавиш</strong></p>

<p><strong>Число вкладов</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/palette-count-multicolor.png)<br>Разноцветная | ![](forreadme/modes/github/palette-count-lilac.png)<br>Сиреневая | ![](forreadme/modes/github/palette-count-blue.png)<br>Синяя | ![](forreadme/modes/github/palette-count-pink.png)<br>Розовая |
| ![](forreadme/modes/github/palette-count-red.png)<br>Красная | ![](forreadme/modes/github/palette-count-green.png)<br>Зелёная | ![](forreadme/modes/github/palette-count-white.png)<br>Белая |  |

<p><strong>График вкладов</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/palette-graph-multicolor.png)<br>Разноцветная | ![](forreadme/modes/github/palette-graph-lilac.png)<br>Сиреневая | ![](forreadme/modes/github/palette-graph-blue.png)<br>Синяя | ![](forreadme/modes/github/palette-graph-pink.png)<br>Розовая |
| ![](forreadme/modes/github/palette-graph-red.png)<br>Красная | ![](forreadme/modes/github/palette-graph-green.png)<br>Зелёная | ![](forreadme/modes/github/palette-graph-white.png)<br>Белая |  |

<p><strong>Серия дней</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/palette-streak-multicolor.png)<br>Разноцветная | ![](forreadme/modes/github/palette-streak-lilac.png)<br>Сиреневая | ![](forreadme/modes/github/palette-streak-blue.png)<br>Синяя | ![](forreadme/modes/github/palette-streak-pink.png)<br>Розовая |
| ![](forreadme/modes/github/palette-streak-red.png)<br>Красная | ![](forreadme/modes/github/palette-streak-green.png)<br>Зелёная | ![](forreadme/modes/github/palette-streak-white.png)<br>Белая |  |

<p><strong>Обзор GitHub</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/github/palette-overview-multicolor.png)<br>Разноцветная | ![](forreadme/modes/github/palette-overview-lilac.png)<br>Сиреневая | ![](forreadme/modes/github/palette-overview-blue.png)<br>Синяя | ![](forreadme/modes/github/palette-overview-pink.png)<br>Розовая |
| ![](forreadme/modes/github/palette-overview-red.png)<br>Красная | ![](forreadme/modes/github/palette-overview-green.png)<br>Зелёная | ![](forreadme/modes/github/palette-overview-white.png)<br>Белая |  |

<p><strong>Заголовок, декор и анимация</strong></p>

<p><strong>Contribution Count</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/github/count-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/github/count-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/github/count-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/github/count-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/github/count-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/github/count-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/github/count-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Contribution Graph</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/github/graph-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/github/graph-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/github/graph-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/github/graph-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/github/graph-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/github/graph-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/github/graph-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Contribution Streak</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/github/streak-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/github/streak-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/github/streak-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/github/streak-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/github/streak-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/github/streak-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/github/streak-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>GitHub Overview</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/github/overview-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/github/overview-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/github/overview-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/github/overview-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/github/overview-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/github/overview-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/github/overview-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

### Media Canvas

<p><strong>Все семь палитр клавиш</strong></p>

<p><strong>Canvas Tile</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/media/palette-tile-multicolor.png)<br>Разноцветная | ![](forreadme/modes/media/palette-tile-lilac.png)<br>Сиреневая | ![](forreadme/modes/media/palette-tile-blue.png)<br>Синяя | ![](forreadme/modes/media/palette-tile-pink.png)<br>Розовая |
| ![](forreadme/modes/media/palette-tile-red.png)<br>Красная | ![](forreadme/modes/media/palette-tile-green.png)<br>Зелёная | ![](forreadme/modes/media/palette-tile-white.png)<br>Белая |  |

<p><strong>Заголовок, декор и анимация</strong></p>

<p><strong>Canvas Tile</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/media/tile-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/media/tile-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/media/tile-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/media/tile-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/media/tile-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/media/tile-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/media/tile-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

Номера на схеме обозначают пятнадцать позиций. Режимы Fit, Fill и Stretch показаны на одном исходнике там, где это применимо. Для примера видео использована последовательность кадров отрисовки плиток.

<table>
<tr>
<td><img src="forreadme/demos/15-key-setup.png" width="686" alt="15 позиций"/><br/><sub>15 позиций</sub></td>
</tr>
</table>

<table>
<tr>
<td><img src="forreadme/modes/media/photo-fit.png" width="350" alt="Фото · Fit · PNG"/><br/><sub>Фото · Fit · PNG</sub></td>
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
<td><img src="forreadme/modes/media/video-fill.png" width="350" alt="Видео · Fill · PNG"/><br/><sub>Видео · Fill · PNG</sub></td>
<td><img src="forreadme/modes/media/video-fill.gif" width="350" alt="Видео · Fill"/><br/><sub>Видео · Fill</sub></td>
</tr>
</table>

<p><strong>Stretch · синхронные кадры на всём деке</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/15-key-pig.gif" width="686" alt="Stretch"/><br/><sub>Stretch</sub></td>
</tr>
</table>

<table>
<tr>
<td><img src="forreadme/pig-running-pig.gif" width="245" alt="Исходная анимация"/><br/><sub>Исходная анимация</sub></td>
</tr>
</table>

### Image Key

Fit сохраняет изображение целиком. Fill заполняет квадрат и обрезает изображение по центру. На схеме дека GIF воспроизводится только на центральной клавише.

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/demos/image_key/image-full.png)<br>Пустая клавиша | ![](forreadme/modes/image_key/fit.png)<br>Fit · PNG | ![](forreadme/modes/image_key/fit.gif)<br>Fit · GIF | ![](forreadme/modes/image_key/fill.png)<br>Fill · PNG | ![](forreadme/modes/image_key/fill.gif)<br>Fill · GIF |

<table>
<tr>
<td><img src="forreadme/demos/single-key-pig.gif" width="686" alt="Fill"/><br/><sub>Fill</sub></td>
</tr>
</table>

|   |
|:-:|
| ![](forreadme/demos/image_key/image-motion.gif)<br>Центральная клавиша · GIF |

### Audio Switcher

<p><strong>Cycle Outputs: Режимы переключения</strong></p>

<p><strong>Выход</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/cycleOutput-cycleKind-output-multicolor.png)<br>Разноцветная | ![](forreadme/modes/audio/cycleOutput-cycleKind-output-lilac.png)<br>Сиреневая | ![](forreadme/modes/audio/cycleOutput-cycleKind-output-blue.png)<br>Синяя | ![](forreadme/modes/audio/cycleOutput-cycleKind-output-pink.png)<br>Розовая |
| ![](forreadme/modes/audio/cycleOutput-cycleKind-output-red.png)<br>Красная | ![](forreadme/modes/audio/cycleOutput-cycleKind-output-green.png)<br>Зелёная | ![](forreadme/modes/audio/cycleOutput-cycleKind-output-white.png)<br>Белая |  |

<p><strong>Микрофон</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/cycleOutput-cycleKind-input-multicolor.png)<br>Разноцветная | ![](forreadme/modes/audio/cycleOutput-cycleKind-input-lilac.png)<br>Сиреневая | ![](forreadme/modes/audio/cycleOutput-cycleKind-input-blue.png)<br>Синяя | ![](forreadme/modes/audio/cycleOutput-cycleKind-input-pink.png)<br>Розовая |
| ![](forreadme/modes/audio/cycleOutput-cycleKind-input-red.png)<br>Красная | ![](forreadme/modes/audio/cycleOutput-cycleKind-input-green.png)<br>Зелёная | ![](forreadme/modes/audio/cycleOutput-cycleKind-input-white.png)<br>Белая |  |

<p><strong>Звуки системы</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-multicolor.png)<br>Разноцветная | ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-lilac.png)<br>Сиреневая | ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-blue.png)<br>Синяя | ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-pink.png)<br>Розовая |
| ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-red.png)<br>Красная | ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-green.png)<br>Зелёная | ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-white.png)<br>Белая |  |

<p><strong>Headphones ↔ Speakers: Устройства и профили</strong></p>

|   |   |
|:-:|:-:|
| ![](forreadme/modes/audio/toggleOutput-configured-multicolor.png)<br>Выбрана пара выходов | ![](forreadme/modes/audio/toggleOutput-empty-multicolor.png)<br>Пара выходов не настроена |

<p><strong>Select Microphone: Устройства и профили</strong></p>

|   |
|:-:|
| ![](forreadme/modes/audio/selectInput-choose-multicolor.png)<br>Выбор входа |

<p><strong>Select Output: Устройства и профили</strong></p>

|   |
|:-:|
| ![](forreadme/modes/audio/selectOutput-choose-multicolor.png)<br>Выбор выхода |

<p><strong>Audio Profile: Устройства и профили</strong></p>

|   |
|:-:|
| ![](forreadme/modes/audio/profile-studio-multicolor.png)<br>Студийный профиль |

<p><strong>Microphone Lock: Устройства и профили</strong></p>

|   |
|:-:|
| ![](forreadme/modes/audio/lockInput-mic-multicolor.png)<br>Выбран микрофон |

<p><strong>Cycle Outputs: Выход · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/audio/cycleOutput-cycleKind-output-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/audio/cycleOutput-cycleKind-output-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/audio/cycleOutput-cycleKind-output-neither-multicolor.png)<br>Без обоих |

<p><strong>Cycle Outputs: Микрофон · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/audio/cycleOutput-cycleKind-input-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/audio/cycleOutput-cycleKind-input-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/audio/cycleOutput-cycleKind-input-neither-multicolor.png)<br>Без обоих |

<p><strong>Cycle Outputs: Звуки системы · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/audio/cycleOutput-cycleKind-systemOutput-neither-multicolor.png)<br>Без обоих |

<p><strong>Select Microphone: Встроенные темы</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/audio/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/audio/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/audio/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/audio/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/audio/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/audio/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/audio/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/audio/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/audio/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>Select Microphone: Режимы анимации</strong></p>

|  |  |  |  |  |
| :---: | :---: | :---: | :---: | :---: |
| ![](forreadme/modes/audio/example-motion-off-multicolor.png)<br>Выключена | ![](forreadme/modes/audio/example-motion-slow-multicolor.png)<br>Медленная | ![](forreadme/modes/audio/example-motion-slow-multicolor.gif)<br>Медленная · GIF | ![](forreadme/modes/audio/example-motion-auto-multicolor.png)<br>Адаптивная | ![](forreadme/modes/audio/example-motion-auto-multicolor.gif)<br>Адаптивная · GIF |
| ![](forreadme/modes/audio/example-motion-fluid-multicolor.png)<br>Плавная | ![](forreadme/modes/audio/example-motion-fluid-multicolor.gif)<br>Плавная · GIF | ![](forreadme/modes/audio/example-motion-adaptive30-multicolor.png)<br>Адаптивная 30 Гц | ![](forreadme/modes/audio/example-motion-adaptive30-multicolor.gif)<br>Адаптивная 30 Гц · GIF |  |
| ![](forreadme/modes/audio/example-motion-experimental60-multicolor.png)<br>Экспериментальная 60 Гц | ![](forreadme/modes/audio/example-motion-experimental60-multicolor.gif)<br>Экспериментальная 60 Гц · GIF |  |  |  |

<p><strong>Все семь палитр клавиш</strong></p>

<p><strong>Select Microphone</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/palette-selectInput-multicolor.png)<br>Разноцветная | ![](forreadme/modes/audio/palette-selectInput-lilac.png)<br>Сиреневая | ![](forreadme/modes/audio/palette-selectInput-blue.png)<br>Синяя | ![](forreadme/modes/audio/palette-selectInput-pink.png)<br>Розовая |
| ![](forreadme/modes/audio/palette-selectInput-red.png)<br>Красная | ![](forreadme/modes/audio/palette-selectInput-green.png)<br>Зелёная | ![](forreadme/modes/audio/palette-selectInput-white.png)<br>Белая |  |

<p><strong>Select Output</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/palette-selectOutput-multicolor.png)<br>Разноцветная | ![](forreadme/modes/audio/palette-selectOutput-lilac.png)<br>Сиреневая | ![](forreadme/modes/audio/palette-selectOutput-blue.png)<br>Синяя | ![](forreadme/modes/audio/palette-selectOutput-pink.png)<br>Розовая |
| ![](forreadme/modes/audio/palette-selectOutput-red.png)<br>Красная | ![](forreadme/modes/audio/palette-selectOutput-green.png)<br>Зелёная | ![](forreadme/modes/audio/palette-selectOutput-white.png)<br>Белая |  |

<p><strong>Cycle Outputs</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/palette-cycleOutput-multicolor.png)<br>Разноцветная | ![](forreadme/modes/audio/palette-cycleOutput-lilac.png)<br>Сиреневая | ![](forreadme/modes/audio/palette-cycleOutput-blue.png)<br>Синяя | ![](forreadme/modes/audio/palette-cycleOutput-pink.png)<br>Розовая |
| ![](forreadme/modes/audio/palette-cycleOutput-red.png)<br>Красная | ![](forreadme/modes/audio/palette-cycleOutput-green.png)<br>Зелёная | ![](forreadme/modes/audio/palette-cycleOutput-white.png)<br>Белая |  |

<p><strong>Наушники ↔ Колонки</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/palette-toggleOutput-multicolor.png)<br>Разноцветная | ![](forreadme/modes/audio/palette-toggleOutput-lilac.png)<br>Сиреневая | ![](forreadme/modes/audio/palette-toggleOutput-blue.png)<br>Синяя | ![](forreadme/modes/audio/palette-toggleOutput-pink.png)<br>Розовая |
| ![](forreadme/modes/audio/palette-toggleOutput-red.png)<br>Красная | ![](forreadme/modes/audio/palette-toggleOutput-green.png)<br>Зелёная | ![](forreadme/modes/audio/palette-toggleOutput-white.png)<br>Белая |  |

<p><strong>Audio Profile</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/palette-profile-multicolor.png)<br>Разноцветная | ![](forreadme/modes/audio/palette-profile-lilac.png)<br>Сиреневая | ![](forreadme/modes/audio/palette-profile-blue.png)<br>Синяя | ![](forreadme/modes/audio/palette-profile-pink.png)<br>Розовая |
| ![](forreadme/modes/audio/palette-profile-red.png)<br>Красная | ![](forreadme/modes/audio/palette-profile-green.png)<br>Зелёная | ![](forreadme/modes/audio/palette-profile-white.png)<br>Белая |  |

<p><strong>Microphone Lock</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/palette-lockInput-multicolor.png)<br>Разноцветная | ![](forreadme/modes/audio/palette-lockInput-lilac.png)<br>Сиреневая | ![](forreadme/modes/audio/palette-lockInput-blue.png)<br>Синяя | ![](forreadme/modes/audio/palette-lockInput-pink.png)<br>Розовая |
| ![](forreadme/modes/audio/palette-lockInput-red.png)<br>Красная | ![](forreadme/modes/audio/palette-lockInput-green.png)<br>Зелёная | ![](forreadme/modes/audio/palette-lockInput-white.png)<br>Белая |  |

<p><strong>Audio Status</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/audio/palette-status-multicolor.png)<br>Разноцветная | ![](forreadme/modes/audio/palette-status-lilac.png)<br>Сиреневая | ![](forreadme/modes/audio/palette-status-blue.png)<br>Синяя | ![](forreadme/modes/audio/palette-status-pink.png)<br>Розовая |
| ![](forreadme/modes/audio/palette-status-red.png)<br>Красная | ![](forreadme/modes/audio/palette-status-green.png)<br>Зелёная | ![](forreadme/modes/audio/palette-status-white.png)<br>Белая |  |

<p><strong>Заголовок, декор и анимация</strong></p>

<p><strong>Select Microphone</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/audio/selectInput-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/audio/selectInput-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/audio/selectInput-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/audio/selectInput-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/audio/selectInput-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/audio/selectInput-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/audio/selectInput-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Select Output</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/audio/selectOutput-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/audio/selectOutput-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/audio/selectOutput-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/audio/selectOutput-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/audio/selectOutput-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/audio/selectOutput-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/audio/selectOutput-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Cycle Outputs</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/audio/cycleOutput-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/audio/cycleOutput-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/audio/cycleOutput-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/audio/cycleOutput-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/audio/cycleOutput-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/audio/cycleOutput-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/audio/cycleOutput-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Headphones ↔ Speakers</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/audio/toggleOutput-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/audio/toggleOutput-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/audio/toggleOutput-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/audio/toggleOutput-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/audio/toggleOutput-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/audio/toggleOutput-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/audio/toggleOutput-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Audio Profile</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/audio/profile-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/audio/profile-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/audio/profile-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/audio/profile-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/audio/profile-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/audio/profile-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/audio/profile-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Microphone Lock</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/audio/lockInput-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/audio/lockInput-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/audio/lockInput-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/audio/lockInput-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/audio/lockInput-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/audio/lockInput-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/audio/lockInput-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Audio Status</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/audio/status-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/audio/status-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/audio/status-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/audio/status-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/audio/status-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/audio/status-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/audio/status-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

### AI Usage Monitor

<p><strong>Codex Dual Limits: Макеты</strong></p>

<p><strong>Два кольца</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-rings-multicolor.png)<br>Разноцветная | ![](forreadme/modes/ai_usage/dual-layout-rings-lilac.png)<br>Сиреневая | ![](forreadme/modes/ai_usage/dual-layout-rings-blue.png)<br>Синяя | ![](forreadme/modes/ai_usage/dual-layout-rings-pink.png)<br>Розовая |
| ![](forreadme/modes/ai_usage/dual-layout-rings-red.png)<br>Красная | ![](forreadme/modes/ai_usage/dual-layout-rings-green.png)<br>Зелёная | ![](forreadme/modes/ai_usage/dual-layout-rings-white.png)<br>Белая |  |

<p><strong>Полосы</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-bars-multicolor.png)<br>Разноцветная | ![](forreadme/modes/ai_usage/dual-layout-bars-lilac.png)<br>Сиреневая | ![](forreadme/modes/ai_usage/dual-layout-bars-blue.png)<br>Синяя | ![](forreadme/modes/ai_usage/dual-layout-bars-pink.png)<br>Розовая |
| ![](forreadme/modes/ai_usage/dual-layout-bars-red.png)<br>Красная | ![](forreadme/modes/ai_usage/dual-layout-bars-green.png)<br>Зелёная | ![](forreadme/modes/ai_usage/dual-layout-bars-white.png)<br>Белая |  |

<p><strong>Вложенные кольца</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-concentric-multicolor.png)<br>Разноцветная | ![](forreadme/modes/ai_usage/dual-layout-concentric-lilac.png)<br>Сиреневая | ![](forreadme/modes/ai_usage/dual-layout-concentric-blue.png)<br>Синяя | ![](forreadme/modes/ai_usage/dual-layout-concentric-pink.png)<br>Розовая |
| ![](forreadme/modes/ai_usage/dual-layout-concentric-red.png)<br>Красная | ![](forreadme/modes/ai_usage/dual-layout-concentric-green.png)<br>Зелёная | ![](forreadme/modes/ai_usage/dual-layout-concentric-white.png)<br>Белая |  |

<p><strong>Вложенные полукруги</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-semicircles-multicolor.png)<br>Разноцветная | ![](forreadme/modes/ai_usage/dual-layout-semicircles-lilac.png)<br>Сиреневая | ![](forreadme/modes/ai_usage/dual-layout-semicircles-blue.png)<br>Синяя | ![](forreadme/modes/ai_usage/dual-layout-semicircles-pink.png)<br>Розовая |
| ![](forreadme/modes/ai_usage/dual-layout-semicircles-red.png)<br>Красная | ![](forreadme/modes/ai_usage/dual-layout-semicircles-green.png)<br>Зелёная | ![](forreadme/modes/ai_usage/dual-layout-semicircles-white.png)<br>Белая |  |

<p><strong>Codex Dual Limits: Точное время сброса</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-rings-exact-multicolor.png)<br>Два кольца · точное время сброса | ![](forreadme/modes/ai_usage/dual-bars-exact-multicolor.png)<br>Полосы · точное время сброса | ![](forreadme/modes/ai_usage/dual-concentric-exact-multicolor.png)<br>Вложенные кольца · точное время сброса | ![](forreadme/modes/ai_usage/dual-semicircles-exact-multicolor.png)<br>Вложенные полукруги · точное время сброса |

<p><strong>Codex Reset Countdown: Макеты</strong></p>

<p><strong>Два кольца</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-rings-multicolor.png)<br>Разноцветная | ![](forreadme/modes/ai_usage/countdown-layout-rings-lilac.png)<br>Сиреневая | ![](forreadme/modes/ai_usage/countdown-layout-rings-blue.png)<br>Синяя | ![](forreadme/modes/ai_usage/countdown-layout-rings-pink.png)<br>Розовая |
| ![](forreadme/modes/ai_usage/countdown-layout-rings-red.png)<br>Красная | ![](forreadme/modes/ai_usage/countdown-layout-rings-green.png)<br>Зелёная | ![](forreadme/modes/ai_usage/countdown-layout-rings-white.png)<br>Белая |  |

<p><strong>Полосы</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-bars-multicolor.png)<br>Разноцветная | ![](forreadme/modes/ai_usage/countdown-layout-bars-lilac.png)<br>Сиреневая | ![](forreadme/modes/ai_usage/countdown-layout-bars-blue.png)<br>Синяя | ![](forreadme/modes/ai_usage/countdown-layout-bars-pink.png)<br>Розовая |
| ![](forreadme/modes/ai_usage/countdown-layout-bars-red.png)<br>Красная | ![](forreadme/modes/ai_usage/countdown-layout-bars-green.png)<br>Зелёная | ![](forreadme/modes/ai_usage/countdown-layout-bars-white.png)<br>Белая |  |

<p><strong>Вложенные кольца</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-concentric-multicolor.png)<br>Разноцветная | ![](forreadme/modes/ai_usage/countdown-layout-concentric-lilac.png)<br>Сиреневая | ![](forreadme/modes/ai_usage/countdown-layout-concentric-blue.png)<br>Синяя | ![](forreadme/modes/ai_usage/countdown-layout-concentric-pink.png)<br>Розовая |
| ![](forreadme/modes/ai_usage/countdown-layout-concentric-red.png)<br>Красная | ![](forreadme/modes/ai_usage/countdown-layout-concentric-green.png)<br>Зелёная | ![](forreadme/modes/ai_usage/countdown-layout-concentric-white.png)<br>Белая |  |

<p><strong>Вложенные полукруги</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-semicircles-multicolor.png)<br>Разноцветная | ![](forreadme/modes/ai_usage/countdown-layout-semicircles-lilac.png)<br>Сиреневая | ![](forreadme/modes/ai_usage/countdown-layout-semicircles-blue.png)<br>Синяя | ![](forreadme/modes/ai_usage/countdown-layout-semicircles-pink.png)<br>Розовая |
| ![](forreadme/modes/ai_usage/countdown-layout-semicircles-red.png)<br>Красная | ![](forreadme/modes/ai_usage/countdown-layout-semicircles-green.png)<br>Зелёная | ![](forreadme/modes/ai_usage/countdown-layout-semicircles-white.png)<br>Белая |  |

<p><strong>Codex Reset Countdown: Точное время сброса</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-rings-exact-multicolor.png)<br>Два кольца · точное время сброса | ![](forreadme/modes/ai_usage/countdown-bars-exact-multicolor.png)<br>Полосы · точное время сброса | ![](forreadme/modes/ai_usage/countdown-concentric-exact-multicolor.png)<br>Вложенные кольца · точное время сброса | ![](forreadme/modes/ai_usage/countdown-semicircles-exact-multicolor.png)<br>Вложенные полукруги · точное время сброса |

<p><strong>Codex Single Limit: Период лимита</strong></p>

<p><strong>Короткое окно</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/single-window-short-multicolor.png)<br>Разноцветная | ![](forreadme/modes/ai_usage/single-window-short-lilac.png)<br>Сиреневая | ![](forreadme/modes/ai_usage/single-window-short-blue.png)<br>Синяя | ![](forreadme/modes/ai_usage/single-window-short-pink.png)<br>Розовая |
| ![](forreadme/modes/ai_usage/single-window-short-red.png)<br>Красная | ![](forreadme/modes/ai_usage/single-window-short-green.png)<br>Зелёная | ![](forreadme/modes/ai_usage/single-window-short-white.png)<br>Белая |  |

<p><strong>Длинное окно</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/single-window-long-multicolor.png)<br>Разноцветная | ![](forreadme/modes/ai_usage/single-window-long-lilac.png)<br>Сиреневая | ![](forreadme/modes/ai_usage/single-window-long-blue.png)<br>Синяя | ![](forreadme/modes/ai_usage/single-window-long-pink.png)<br>Розовая |
| ![](forreadme/modes/ai_usage/single-window-long-red.png)<br>Красная | ![](forreadme/modes/ai_usage/single-window-long-green.png)<br>Зелёная | ![](forreadme/modes/ai_usage/single-window-long-white.png)<br>Белая |  |

<p><strong>Codex Single Limit: Точное время сброса</strong></p>

|   |   |
|:-:|:-:|
| ![](forreadme/modes/ai_usage/single-short-exact-multicolor.png)<br>Короткое окно · точное время сброса | ![](forreadme/modes/ai_usage/single-long-exact-multicolor.png)<br>Длинное окно · точное время сброса |

<p><strong>Codex Dual Limits: Два кольца · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-rings-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/ai_usage/dual-layout-rings-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/ai_usage/dual-layout-rings-neither-multicolor.png)<br>Без обоих |

<p><strong>Codex Dual Limits: Полосы · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-bars-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/ai_usage/dual-layout-bars-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/ai_usage/dual-layout-bars-neither-multicolor.png)<br>Без обоих |

<p><strong>Codex Dual Limits: Вложенные кольца · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-concentric-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/ai_usage/dual-layout-concentric-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/ai_usage/dual-layout-concentric-neither-multicolor.png)<br>Без обоих |

<p><strong>Codex Dual Limits: Вложенные полукруги · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/dual-layout-semicircles-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/ai_usage/dual-layout-semicircles-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/ai_usage/dual-layout-semicircles-neither-multicolor.png)<br>Без обоих |

<p><strong>Codex Reset Countdown: Два кольца · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-rings-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/ai_usage/countdown-layout-rings-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/ai_usage/countdown-layout-rings-neither-multicolor.png)<br>Без обоих |

<p><strong>Codex Reset Countdown: Полосы · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-bars-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/ai_usage/countdown-layout-bars-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/ai_usage/countdown-layout-bars-neither-multicolor.png)<br>Без обоих |

<p><strong>Codex Reset Countdown: Вложенные кольца · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-concentric-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/ai_usage/countdown-layout-concentric-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/ai_usage/countdown-layout-concentric-neither-multicolor.png)<br>Без обоих |

<p><strong>Codex Reset Countdown: Вложенные полукруги · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/countdown-layout-semicircles-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/ai_usage/countdown-layout-semicircles-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/ai_usage/countdown-layout-semicircles-neither-multicolor.png)<br>Без обоих |

<p><strong>Codex Single Limit: Короткое окно · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/single-window-short-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/ai_usage/single-window-short-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/ai_usage/single-window-short-neither-multicolor.png)<br>Без обоих |

<p><strong>Codex Single Limit: Длинное окно · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/single-window-long-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/ai_usage/single-window-long-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/ai_usage/single-window-long-neither-multicolor.png)<br>Без обоих |

<p><strong>Codex Dual Limits: Встроенные темы</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/ai_usage/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/ai_usage/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/ai_usage/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/ai_usage/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/ai_usage/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/ai_usage/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/ai_usage/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/ai_usage/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/ai_usage/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>Все семь палитр клавиш</strong></p>

<p><strong>Codex Dual Limits</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/palette-dual-multicolor.png)<br>Разноцветная | ![](forreadme/modes/ai_usage/palette-dual-lilac.png)<br>Сиреневая | ![](forreadme/modes/ai_usage/palette-dual-blue.png)<br>Синяя | ![](forreadme/modes/ai_usage/palette-dual-pink.png)<br>Розовая |
| ![](forreadme/modes/ai_usage/palette-dual-red.png)<br>Красная | ![](forreadme/modes/ai_usage/palette-dual-green.png)<br>Зелёная | ![](forreadme/modes/ai_usage/palette-dual-white.png)<br>Белая |  |

<p><strong>Codex Single Limit</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/palette-single-multicolor.png)<br>Разноцветная | ![](forreadme/modes/ai_usage/palette-single-lilac.png)<br>Сиреневая | ![](forreadme/modes/ai_usage/palette-single-blue.png)<br>Синяя | ![](forreadme/modes/ai_usage/palette-single-pink.png)<br>Розовая |
| ![](forreadme/modes/ai_usage/palette-single-red.png)<br>Красная | ![](forreadme/modes/ai_usage/palette-single-green.png)<br>Зелёная | ![](forreadme/modes/ai_usage/palette-single-white.png)<br>Белая |  |

<p><strong>Codex Reset Countdown</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/palette-countdown-multicolor.png)<br>Разноцветная | ![](forreadme/modes/ai_usage/palette-countdown-lilac.png)<br>Сиреневая | ![](forreadme/modes/ai_usage/palette-countdown-blue.png)<br>Синяя | ![](forreadme/modes/ai_usage/palette-countdown-pink.png)<br>Розовая |
| ![](forreadme/modes/ai_usage/palette-countdown-red.png)<br>Красная | ![](forreadme/modes/ai_usage/palette-countdown-green.png)<br>Зелёная | ![](forreadme/modes/ai_usage/palette-countdown-white.png)<br>Белая |  |

<p><strong>Codex Usage Overview</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/ai_usage/palette-overview-multicolor.png)<br>Разноцветная | ![](forreadme/modes/ai_usage/palette-overview-lilac.png)<br>Сиреневая | ![](forreadme/modes/ai_usage/palette-overview-blue.png)<br>Синяя | ![](forreadme/modes/ai_usage/palette-overview-pink.png)<br>Розовая |
| ![](forreadme/modes/ai_usage/palette-overview-red.png)<br>Красная | ![](forreadme/modes/ai_usage/palette-overview-green.png)<br>Зелёная | ![](forreadme/modes/ai_usage/palette-overview-white.png)<br>Белая |  |

<p><strong>Заголовок, декор и анимация</strong></p>

<p><strong>Codex Dual Limits</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/ai_usage/dual-full.png" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/ai_usage/dual-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/ai_usage/dual-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/ai_usage/dual-no-title.png" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/ai_usage/dual-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/ai_usage/dual-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/ai_usage/dual-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Codex Single Limit</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/ai_usage/single-full.png" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/ai_usage/single-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/ai_usage/single-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/ai_usage/single-no-title.png" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/ai_usage/single-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/ai_usage/single-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/ai_usage/single-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Codex Reset Countdown</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/ai_usage/countdown-full.png" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/ai_usage/countdown-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/ai_usage/countdown-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/ai_usage/countdown-no-title.png" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/ai_usage/countdown-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/ai_usage/countdown-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/ai_usage/countdown-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Codex Usage Overview</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/ai_usage/overview-full.png" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/ai_usage/overview-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/ai_usage/overview-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/ai_usage/overview-no-title.png" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/ai_usage/overview-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/ai_usage/overview-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/ai_usage/overview-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

### Spotify Now Playing

<p><strong>Макеты воспроизведения</strong></p>

<p><strong>Обложка, трек и исполнитель</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/track-layout-combined-multicolor.png)<br>Разноцветная | ![](forreadme/modes/spotify/track-layout-combined-multicolor.gif)<br>GIF | ![](forreadme/modes/spotify/track-layout-combined-lilac.png)<br>Сиреневая | ![](forreadme/modes/spotify/track-layout-combined-blue.png)<br>Синяя |
| ![](forreadme/modes/spotify/track-layout-combined-pink.png)<br>Розовая | ![](forreadme/modes/spotify/track-layout-combined-red.png)<br>Красная | ![](forreadme/modes/spotify/track-layout-combined-green.png)<br>Зелёная | ![](forreadme/modes/spotify/track-layout-combined-white.png)<br>Белая |

<p><strong>Только обложка</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/track-layout-cover-multicolor.png)<br>Разноцветная | ![](forreadme/modes/spotify/track-layout-cover-multicolor.gif)<br>GIF | ![](forreadme/modes/spotify/track-layout-cover-lilac.png)<br>Сиреневая | ![](forreadme/modes/spotify/track-layout-cover-blue.png)<br>Синяя |
| ![](forreadme/modes/spotify/track-layout-cover-pink.png)<br>Розовая | ![](forreadme/modes/spotify/track-layout-cover-red.png)<br>Красная | ![](forreadme/modes/spotify/track-layout-cover-green.png)<br>Зелёная | ![](forreadme/modes/spotify/track-layout-cover-white.png)<br>Белая |

<p><strong>Трек и исполнитель</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/track-layout-text-multicolor.png)<br>Разноцветная | ![](forreadme/modes/spotify/track-layout-text-multicolor.gif)<br>GIF | ![](forreadme/modes/spotify/track-layout-text-lilac.png)<br>Сиреневая | ![](forreadme/modes/spotify/track-layout-text-blue.png)<br>Синяя |
| ![](forreadme/modes/spotify/track-layout-text-pink.png)<br>Розовая | ![](forreadme/modes/spotify/track-layout-text-red.png)<br>Красная | ![](forreadme/modes/spotify/track-layout-text-green.png)<br>Зелёная | ![](forreadme/modes/spotify/track-layout-text-white.png)<br>Белая |

<p><strong>Без эквалайзера</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/combined-quiet-multicolor.png)<br>Обложка, трек и исполнитель | ![](forreadme/modes/spotify/cover-quiet-multicolor.png)<br>Только обложка | ![](forreadme/modes/spotify/text-quiet-multicolor.png)<br>Трек и исполнитель |

<p><strong>Обложка, трек и исполнитель · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/track-layout-combined-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/spotify/track-layout-combined-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/spotify/track-layout-combined-neither-multicolor.png)<br>Без обоих |

<p><strong>Только обложка · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/track-layout-cover-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/spotify/track-layout-cover-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/spotify/track-layout-cover-neither-multicolor.png)<br>Без обоих |

<p><strong>Трек и исполнитель · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/track-layout-text-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/spotify/track-layout-text-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/spotify/track-layout-text-neither-multicolor.png)<br>Без обоих |

<p><strong>Встроенные темы</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/spotify/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/spotify/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/spotify/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/spotify/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/spotify/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/spotify/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/spotify/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/spotify/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/spotify/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>Все семь палитр клавиш</strong></p>

<p><strong>Now Playing</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/spotify/palette-track-multicolor.png)<br>Разноцветная | ![](forreadme/modes/spotify/palette-track-lilac.png)<br>Сиреневая | ![](forreadme/modes/spotify/palette-track-blue.png)<br>Синяя | ![](forreadme/modes/spotify/palette-track-pink.png)<br>Розовая |
| ![](forreadme/modes/spotify/palette-track-red.png)<br>Красная | ![](forreadme/modes/spotify/palette-track-green.png)<br>Зелёная | ![](forreadme/modes/spotify/palette-track-white.png)<br>Белая |  |

<p><strong>Заголовок, декор и анимация</strong></p>

<p><strong>Now Playing</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/spotify/track-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/spotify/track-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/spotify/track-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/spotify/track-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/spotify/track-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/spotify/track-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/spotify/track-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

### RGB Controller

<p><strong>RGB Effect: Вид клавиши для эффектов RGB</strong></p>

<p><strong>Постоянный</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-solid-multicolor.png)<br>Разноцветная | ![](forreadme/modes/rgb/effect-effect-solid-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-solid-lilac.png)<br>Сиреневая | ![](forreadme/modes/rgb/effect-effect-solid-blue.png)<br>Синяя |
| ![](forreadme/modes/rgb/effect-effect-solid-pink.png)<br>Розовая | ![](forreadme/modes/rgb/effect-effect-solid-red.png)<br>Красная | ![](forreadme/modes/rgb/effect-effect-solid-green.png)<br>Зелёная | ![](forreadme/modes/rgb/effect-effect-solid-white.png)<br>Белая |

<p><strong>Радуга</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-rainbow-multicolor.png)<br>Разноцветная | ![](forreadme/modes/rgb/effect-effect-rainbow-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-rainbow-lilac.png)<br>Сиреневая | ![](forreadme/modes/rgb/effect-effect-rainbow-blue.png)<br>Синяя |
| ![](forreadme/modes/rgb/effect-effect-rainbow-pink.png)<br>Розовая | ![](forreadme/modes/rgb/effect-effect-rainbow-red.png)<br>Красная | ![](forreadme/modes/rgb/effect-effect-rainbow-green.png)<br>Зелёная | ![](forreadme/modes/rgb/effect-effect-rainbow-white.png)<br>Белая |

<p><strong>Дыхание</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-breathe-multicolor.png)<br>Разноцветная | ![](forreadme/modes/rgb/effect-effect-breathe-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-breathe-lilac.png)<br>Сиреневая | ![](forreadme/modes/rgb/effect-effect-breathe-blue.png)<br>Синяя |
| ![](forreadme/modes/rgb/effect-effect-breathe-pink.png)<br>Розовая | ![](forreadme/modes/rgb/effect-effect-breathe-red.png)<br>Красная | ![](forreadme/modes/rgb/effect-effect-breathe-green.png)<br>Зелёная | ![](forreadme/modes/rgb/effect-effect-breathe-white.png)<br>Белая |

<p><strong>Метеор</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-meteor-multicolor.png)<br>Разноцветная | ![](forreadme/modes/rgb/effect-effect-meteor-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-meteor-lilac.png)<br>Сиреневая | ![](forreadme/modes/rgb/effect-effect-meteor-blue.png)<br>Синяя |
| ![](forreadme/modes/rgb/effect-effect-meteor-pink.png)<br>Розовая | ![](forreadme/modes/rgb/effect-effect-meteor-red.png)<br>Красная | ![](forreadme/modes/rgb/effect-effect-meteor-green.png)<br>Зелёная | ![](forreadme/modes/rgb/effect-effect-meteor-white.png)<br>Белая |

<p><strong>Круг</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-circle-multicolor.png)<br>Разноцветная | ![](forreadme/modes/rgb/effect-effect-circle-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-circle-lilac.png)<br>Сиреневая | ![](forreadme/modes/rgb/effect-effect-circle-blue.png)<br>Синяя |
| ![](forreadme/modes/rgb/effect-effect-circle-pink.png)<br>Розовая | ![](forreadme/modes/rgb/effect-effect-circle-red.png)<br>Красная | ![](forreadme/modes/rgb/effect-effect-circle-green.png)<br>Зелёная | ![](forreadme/modes/rgb/effect-effect-circle-white.png)<br>Белая |

<p><strong>Волна</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-wave-multicolor.png)<br>Разноцветная | ![](forreadme/modes/rgb/effect-effect-wave-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-wave-lilac.png)<br>Сиреневая | ![](forreadme/modes/rgb/effect-effect-wave-blue.png)<br>Синяя |
| ![](forreadme/modes/rgb/effect-effect-wave-pink.png)<br>Розовая | ![](forreadme/modes/rgb/effect-effect-wave-red.png)<br>Красная | ![](forreadme/modes/rgb/effect-effect-wave-green.png)<br>Зелёная | ![](forreadme/modes/rgb/effect-effect-wave-white.png)<br>Белая |

<p><strong>Пульс</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-pulse-multicolor.png)<br>Разноцветная | ![](forreadme/modes/rgb/effect-effect-pulse-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-pulse-lilac.png)<br>Сиреневая | ![](forreadme/modes/rgb/effect-effect-pulse-blue.png)<br>Синяя |
| ![](forreadme/modes/rgb/effect-effect-pulse-pink.png)<br>Розовая | ![](forreadme/modes/rgb/effect-effect-pulse-red.png)<br>Красная | ![](forreadme/modes/rgb/effect-effect-pulse-green.png)<br>Зелёная | ![](forreadme/modes/rgb/effect-effect-pulse-white.png)<br>Белая |

<p><strong>Выключено</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-off-multicolor.png)<br>Разноцветная | ![](forreadme/modes/rgb/effect-effect-off-multicolor.gif)<br>GIF | ![](forreadme/modes/rgb/effect-effect-off-lilac.png)<br>Сиреневая | ![](forreadme/modes/rgb/effect-effect-off-blue.png)<br>Синяя |
| ![](forreadme/modes/rgb/effect-effect-off-pink.png)<br>Розовая | ![](forreadme/modes/rgb/effect-effect-off-red.png)<br>Красная | ![](forreadme/modes/rgb/effect-effect-off-green.png)<br>Зелёная | ![](forreadme/modes/rgb/effect-effect-off-white.png)<br>Белая |

<p><strong>RGB Power: Команды питания</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/toggle-mode-toggle-multicolor.png)<br>Переключить | ![](forreadme/modes/rgb/toggle-mode-on-multicolor.png)<br>Включено | ![](forreadme/modes/rgb/toggle-mode-off-multicolor.png)<br>Выключено |

<p><strong>RGB Brightness: Команды яркости</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/brightness-brightnessMode-cycle-multicolor.png)<br>Цикл | ![](forreadme/modes/rgb/brightness-brightnessMode-increase-multicolor.png)<br>Увеличить | ![](forreadme/modes/rgb/brightness-brightnessMode-decrease-multicolor.png)<br>Уменьшить | ![](forreadme/modes/rgb/brightness-brightnessMode-set-multicolor.png)<br>Задать значение |

<p><strong>RGB Color: Цветовые пресеты</strong></p>

|  |  |  |  |  |
| :---: | :---: | :---: | :---: | :---: |
| ![](forreadme/modes/rgb/preset-white-multicolor.png)<br>Белая | ![](forreadme/modes/rgb/preset-white-multicolor.gif)<br>Белая · GIF | ![](forreadme/modes/rgb/preset-blue-multicolor.png)<br>Синяя | ![](forreadme/modes/rgb/preset-blue-multicolor.gif)<br>Синяя · GIF |  |
| ![](forreadme/modes/rgb/preset-lilac-multicolor.png)<br>Сиреневая | ![](forreadme/modes/rgb/preset-lilac-multicolor.gif)<br>Сиреневая · GIF | ![](forreadme/modes/rgb/preset-pink-multicolor.png)<br>Розовая | ![](forreadme/modes/rgb/preset-pink-multicolor.gif)<br>Розовая · GIF |  |
| ![](forreadme/modes/rgb/preset-red-multicolor.png)<br>Красная | ![](forreadme/modes/rgb/preset-red-multicolor.gif)<br>Красная · GIF | ![](forreadme/modes/rgb/preset-green-multicolor.png)<br>Зелёная | ![](forreadme/modes/rgb/preset-green-multicolor.gif)<br>Зелёная · GIF |  |

<p><strong>RGB Brightness: Шаг яркости</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/brightness-step-10-multicolor.png)<br>10% | ![](forreadme/modes/rgb/brightness-step-20-multicolor.png)<br>20% | ![](forreadme/modes/rgb/brightness-step-25-multicolor.png)<br>25% | ![](forreadme/modes/rgb/brightness-step-50-multicolor.png)<br>50% |

<p><strong>RGB Effect: Постоянный · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-solid-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/rgb/effect-effect-solid-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/rgb/effect-effect-solid-neither-multicolor.png)<br>Без обоих |

<p><strong>RGB Effect: Радуга · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-rainbow-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/rgb/effect-effect-rainbow-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/rgb/effect-effect-rainbow-neither-multicolor.png)<br>Без обоих |

<p><strong>RGB Effect: Дыхание · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-breathe-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/rgb/effect-effect-breathe-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/rgb/effect-effect-breathe-neither-multicolor.png)<br>Без обоих |

<p><strong>RGB Effect: Метеор · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-meteor-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/rgb/effect-effect-meteor-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/rgb/effect-effect-meteor-neither-multicolor.png)<br>Без обоих |

<p><strong>RGB Effect: Круг · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-circle-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/rgb/effect-effect-circle-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/rgb/effect-effect-circle-neither-multicolor.png)<br>Без обоих |

<p><strong>RGB Effect: Волна · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-wave-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/rgb/effect-effect-wave-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/rgb/effect-effect-wave-neither-multicolor.png)<br>Без обоих |

<p><strong>RGB Effect: Пульс · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-pulse-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/rgb/effect-effect-pulse-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/rgb/effect-effect-pulse-neither-multicolor.png)<br>Без обоих |

<p><strong>RGB Effect: Выключено · заголовок и декор</strong></p>

|   |   |   |
|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/effect-effect-off-no-title-multicolor.png)<br>Без заголовка | ![](forreadme/modes/rgb/effect-effect-off-no-decor-multicolor.png)<br>Без декора | ![](forreadme/modes/rgb/effect-effect-off-neither-multicolor.png)<br>Без обоих |

<p><strong>RGB Effect: Встроенные темы</strong></p>

|   |   |   |   |   |
|:-:|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/theme-midnight-multicolor.png)<br>Midnight | ![](forreadme/modes/rgb/theme-black-multicolor.png)<br>Black | ![](forreadme/modes/rgb/theme-light-multicolor.png)<br>Light | ![](forreadme/modes/rgb/theme-graphite-multicolor.png)<br>Graphite | ![](forreadme/modes/rgb/theme-terminal-multicolor.png)<br>Terminal |
| ![](forreadme/modes/rgb/theme-github-multicolor.png)<br>GitHub | ![](forreadme/modes/rgb/theme-nord-multicolor.png)<br>Nord | ![](forreadme/modes/rgb/theme-catppuccin-multicolor.png)<br>Catppuccin | ![](forreadme/modes/rgb/theme-macos-multicolor.png)<br>macOS | ![](forreadme/modes/rgb/theme-minimal-multicolor.png)<br>Minimal |

<p><strong>Все семь палитр клавиш</strong></p>

<p><strong>RGB Power</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/palette-toggle-multicolor.png)<br>Разноцветная | ![](forreadme/modes/rgb/palette-toggle-lilac.png)<br>Сиреневая | ![](forreadme/modes/rgb/palette-toggle-blue.png)<br>Синяя | ![](forreadme/modes/rgb/palette-toggle-pink.png)<br>Розовая |
| ![](forreadme/modes/rgb/palette-toggle-red.png)<br>Красная | ![](forreadme/modes/rgb/palette-toggle-green.png)<br>Зелёная | ![](forreadme/modes/rgb/palette-toggle-white.png)<br>Белая |  |

<p><strong>RGB Color</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/palette-preset-multicolor.png)<br>Разноцветная | ![](forreadme/modes/rgb/palette-preset-lilac.png)<br>Сиреневая | ![](forreadme/modes/rgb/palette-preset-blue.png)<br>Синяя | ![](forreadme/modes/rgb/palette-preset-pink.png)<br>Розовая |
| ![](forreadme/modes/rgb/palette-preset-red.png)<br>Красная | ![](forreadme/modes/rgb/palette-preset-green.png)<br>Зелёная | ![](forreadme/modes/rgb/palette-preset-white.png)<br>Белая |  |

<p><strong>RGB Effect</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/palette-effect-multicolor.png)<br>Разноцветная | ![](forreadme/modes/rgb/palette-effect-lilac.png)<br>Сиреневая | ![](forreadme/modes/rgb/palette-effect-blue.png)<br>Синяя | ![](forreadme/modes/rgb/palette-effect-pink.png)<br>Розовая |
| ![](forreadme/modes/rgb/palette-effect-red.png)<br>Красная | ![](forreadme/modes/rgb/palette-effect-green.png)<br>Зелёная | ![](forreadme/modes/rgb/palette-effect-white.png)<br>Белая |  |

<p><strong>RGB Brightness</strong></p>

|   |   |   |   |
|:-:|:-:|:-:|:-:|
| ![](forreadme/modes/rgb/palette-brightness-multicolor.png)<br>Разноцветная | ![](forreadme/modes/rgb/palette-brightness-lilac.png)<br>Сиреневая | ![](forreadme/modes/rgb/palette-brightness-blue.png)<br>Синяя | ![](forreadme/modes/rgb/palette-brightness-pink.png)<br>Розовая |
| ![](forreadme/modes/rgb/palette-brightness-red.png)<br>Красная | ![](forreadme/modes/rgb/palette-brightness-green.png)<br>Зелёная | ![](forreadme/modes/rgb/palette-brightness-white.png)<br>Белая |  |

<p><strong>Заголовок, декор и анимация</strong></p>

<p><strong>RGB Power</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/rgb/toggle-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/rgb/toggle-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/rgb/toggle-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/rgb/toggle-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/rgb/toggle-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/rgb/toggle-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/rgb/toggle-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>RGB Color</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/rgb/preset-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/rgb/preset-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/rgb/preset-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/rgb/preset-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/rgb/preset-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/rgb/preset-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/rgb/preset-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>RGB Effect</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/rgb/effect-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/rgb/effect-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/rgb/effect-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/rgb/effect-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/rgb/effect-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/rgb/effect-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/rgb/effect-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>RGB Brightness</strong></p>

<table>
<tr>
<td><img src="forreadme/demos/rgb/brightness-motion.gif" width="80" alt="Всё вкл."/><br/><sub>Всё вкл.</sub></td>
<td><img src="forreadme/demos/rgb/brightness-full.png" width="80" alt="Полный PNG"/><br/><sub>Полный PNG</sub></td>
<td><img src="forreadme/demos/rgb/brightness-motion-off.png" width="80" alt="Без анимации"/><br/><sub>Без анимации</sub></td>
<td><img src="forreadme/demos/rgb/brightness-no-title-motion.gif" width="80" alt="Без заголовка"/><br/><sub>Без заголовка</sub></td>
<td><img src="forreadme/demos/rgb/brightness-no-title.png" width="80" alt="Без заголовка и движения"/><br/><sub>Без заголовка и движения</sub></td>
<td><img src="forreadme/demos/rgb/brightness-no-decoration.png" width="80" alt="Без декора"/><br/><sub>Без декора</sub></td>
<td><img src="forreadme/demos/rgb/brightness-plain.png" width="80" alt="Без заголовка и декора"/><br/><sub>Без заголовка и декора</sub></td>
</tr>
</table>

<p><strong>Предпросмотр 23 светодиодов подсветки</strong></p>

Схемы используют генератор эффектов RGB Controller. Кадры выше показывают команды на LCD-клавишах.

|  |  |  |  |  |
| :---: | :---: | :---: | :---: | :---: |
| ![](forreadme/modes/rgb/ring-solid.png)<br>Solid · PNG | ![](forreadme/modes/rgb/ring-rainbow.png)<br>Rainbow · PNG | ![](forreadme/modes/rgb/ring-rainbow.gif)<br>Rainbow · GIF | ![](forreadme/modes/rgb/ring-breathe.png)<br>Breathe · PNG | ![](forreadme/modes/rgb/ring-breathe.gif)<br>Breathe · GIF |
| ![](forreadme/modes/rgb/ring-meteor.png)<br>Meteor · PNG | ![](forreadme/modes/rgb/ring-meteor.gif)<br>Meteor · GIF | ![](forreadme/modes/rgb/ring-circle.png)<br>Circle · PNG | ![](forreadme/modes/rgb/ring-circle.gif)<br>Circle · GIF |  |
| ![](forreadme/modes/rgb/ring-wave.png)<br>Wave · PNG | ![](forreadme/modes/rgb/ring-wave.gif)<br>Wave · GIF | ![](forreadme/modes/rgb/ring-pulse.png)<br>Pulse · PNG | ![](forreadme/modes/rgb/ring-pulse.gif)<br>Pulse · GIF | ![](forreadme/modes/rgb/ring-off.png)<br>Off · PNG |

## Полная галерея изображений и анимаций

В каждой палитре сначала показаны все значки и иконки действий по плагинам, затем все отдельные обложки. Версии PNG и GIF занимают отдельные соседние ячейки в этом порядке.

### Разноцветная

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

<p><strong>Приложения</strong></p>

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

<p><strong>Устройства и статусы</strong></p>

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

<p><strong>Папки</strong></p>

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

<p><strong>Навигация</strong></p>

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
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icon.png)<br>Значок набора |

### Сиреневая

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

<p><strong>Приложения</strong></p>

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

<p><strong>Устройства и статусы</strong></p>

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

<p><strong>Папки</strong></p>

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

<p><strong>Навигация</strong></p>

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
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icon.png)<br>Значок набора |

### Синяя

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

<p><strong>Приложения</strong></p>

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

<p><strong>Устройства и статусы</strong></p>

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

<p><strong>Папки</strong></p>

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

<p><strong>Навигация</strong></p>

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
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icon.png)<br>Значок набора |

### Розовая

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

<p><strong>Приложения</strong></p>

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

<p><strong>Устройства и статусы</strong></p>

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

<p><strong>Папки</strong></p>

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

<p><strong>Навигация</strong></p>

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
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icon.png)<br>Значок набора |

### Красная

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

<p><strong>Приложения</strong></p>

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

<p><strong>Устройства и статусы</strong></p>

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

<p><strong>Папки</strong></p>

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

<p><strong>Навигация</strong></p>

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
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icon.png)<br>Значок набора |

### Зелёная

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

<p><strong>Приложения</strong></p>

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

<p><strong>Устройства и статусы</strong></p>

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

<p><strong>Папки</strong></p>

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

<p><strong>Навигация</strong></p>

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
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icon.png)<br>Значок набора |

### Белая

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

<p><strong>Приложения</strong></p>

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

<p><strong>Устройства и статусы</strong></p>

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

<p><strong>Папки</strong></p>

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

<p><strong>Навигация</strong></p>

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
| ![](icons/key-art/packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icon.png)<br>Значок набора |

### Графика из пакетов плагинов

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

### Предпросмотр наборов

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

### Изображения FIFINE и прототип подключения

<table>
<tr>
<td><img src="forreadme/fifine-logo.png" width="125" alt="Логотип"/><br/><sub>Логотип</sub></td>
<td><img src="forreadme/fifine-orig.png" width="125" alt="Исходное изображение"/><br/><sub>Исходное изображение</sub></td>
<td><img src="forreadme/fifine_mask.png" width="125" alt="Иконка с маской"/><br/><sub>Иконка с маской</sub></td>
<td><img src="research/poc/com.theandreyzakharov.fifine.poc.sdPlugin/images/action.png" width="125" alt="Connection Test"/><br/><sub>Connection Test</sub></td>
<td><img src="forreadme/FIFINE-ampligame-D6-stream-controller-black-right-side-view-2.png" width="125" alt="FIFINE AmpliGame D6 Pro"/><br/><sub>AmpliGame D6 Pro</sub></td>
</tr>
</table>

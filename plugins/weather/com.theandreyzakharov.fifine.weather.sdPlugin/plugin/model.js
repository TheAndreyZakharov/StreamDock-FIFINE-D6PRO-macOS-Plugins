'use strict';

const WeatherModel = (() => {
  const METRICS = {
    temperature: { label: 'TEMPERATURE', field: 'temperature_2m', kind: 'temp', color: '#99d6ff' },
    direction: { label: 'WIND DIRECTION', field: 'wind_direction_10m', kind: 'compass', color: '#99d6ff' },
    daylight: { label: 'DAY / NIGHT', field: 'is_day', kind: 'day', color: '#99d6ff' },
    condition: { label: 'CONDITION', field: 'weather_code', kind: 'condition', color: '#99d6ff' },
    high: { label: 'HIGH', field: 'temperature_2m_max', kind: 'temp', source: 'daily', color: '#99d6ff' },
    low: { label: 'LOW', field: 'temperature_2m_min', kind: 'temp', source: 'daily', color: '#99d6ff' },
    sunrise: { label: 'SUNRISE', field: 'sunrise', kind: 'clock', source: 'daily', color: '#99d6ff' },
    sunset: { label: 'SUNSET', field: 'sunset', kind: 'clock', source: 'daily', color: '#99d6ff' },
    sun: { label: 'DAYLIGHT', field: 'daylight_duration', kind: 'duration', source: 'daily', color: '#99d6ff' },
    precip: { label: 'PRECIPITATION', field: 'precipitation_sum', kind: 'rain', source: 'daily', color: '#99d6ff' },
    snow: { label: 'SNOWFALL', field: 'snowfall_sum', kind: 'snow', source: 'daily', color: '#99d6ff' },
    windMax: { label: 'PEAK WIND', field: 'wind_speed_10m_max', kind: 'wind', source: 'daily', color: '#99d6ff' },
    hourlyTemp: { label: 'HOURLY TEMP', field: 'temperature_2m', kind: 'temp', source: 'hourly', color: '#99d6ff' },
    hourlyChance: { label: 'HOURLY CHANCE', field: 'precipitation_probability', kind: 'percent', source: 'hourly', color: '#99d6ff' },
    nextRain: { label: 'NEXT RAIN', field: 'precipitation', kind: 'next', source: 'hourly', color: '#99d6ff' },
    euAQI: { label: 'EUROPEAN AQI', field: 'european_aqi', kind: 'aqi', source: 'air', color: '#67e2b4' },
    usAQI: { label: 'US AQI', field: 'us_aqi', kind: 'aqi', source: 'air', color: '#67e2b4' },
    pm2: { label: 'PM2.5', field: 'pm2_5', kind: 'air', source: 'air', color: '#67e2b4' },
    pm10: { label: 'PM10', field: 'pm10', kind: 'air', source: 'air', color: '#67e2b4' },
    co: { label: 'CARBON MONOXIDE', field: 'carbon_monoxide', kind: 'air', source: 'air', color: '#67e2b4' },
    no2: { label: 'NITROGEN DIOXIDE', field: 'nitrogen_dioxide', kind: 'air', source: 'air', color: '#67e2b4' },
    so2: { label: 'SULPHUR DIOXIDE', field: 'sulphur_dioxide', kind: 'air', source: 'air', color: '#67e2b4' },
    ozone: { label: 'OZONE', field: 'ozone', kind: 'air', source: 'air', color: '#67e2b4' },
    grass: { label: 'GRASS POLLEN', field: 'grass_pollen', kind: 'pollen', source: 'air', color: '#67e2b4' },
    feels: { label: 'FEELS LIKE', field: 'apparent_temperature', kind: 'temp', color: '#f6b779' },
    humidity: { label: 'HUMIDITY', field: 'relative_humidity_2m', kind: 'percent', color: '#6cccf5' },
    wind: { label: 'WIND', field: 'wind_speed_10m', kind: 'wind', color: '#a5e0d2' },
    gust: { label: 'GUSTS', field: 'wind_gusts_10m', kind: 'wind', color: '#a5e0d2' },
    pressure: { label: 'PRESSURE', field: 'pressure_msl', kind: 'pressure', color: '#c9b6fa' },
    rain: { label: 'RAIN', field: 'precipitation', kind: 'rain', color: '#67bdf5' },
    cloud: { label: 'CLOUD', field: 'cloud_cover', kind: 'percent', color: '#c4d6e4' },
    visibility: { label: 'VISIBILITY', field: 'visibility', kind: 'visibility', color: '#f5d28e' },
    dew: { label: 'DEW POINT', field: 'dew_point_2m', kind: 'temp', color: '#8ed6e7' },
    uv: { label: 'UV INDEX', field: 'uv_index', kind: 'number', color: '#f6b779' },
    rainChance: { label: 'RAIN CHANCE', field: 'precipitation_probability_max', kind: 'percent', source: 'daily', color: '#67bdf5' }
  };

  function condition(code, isDay = 1) {
    if (code === 0) return { label: isDay ? 'CLEAR' : 'CLEAR NIGHT', type: isDay ? 'sun' : 'moon', color: '#ffd37c' };
    if (code === 65 || code === 82) return { label: 'HEAVY RAIN', type: 'heavy', color: '#529ffa' };
    if ([56,57,66,67].includes(code)) return { label: 'FREEZING RAIN', type: 'frozen', color: '#87cdff' };
    if (code === 75 || code === 86) return { label: 'HEAVY SNOW', type: 'blizzard', color: '#d4f1ff' };
    if (code === 96 || code === 99) return { label: 'HAIL', type: 'hail', color: '#baaaff' };
    if (code === 1 || code === 2) return { label: 'PARTLY CLOUDY', type: isDay ? 'partly' : 'partlyNight', color: '#d3e1ee' };
    if (code === 3) return { label: 'CLOUDY', type: 'cloud', color: '#b6d4e6' };
    if ([45, 48].includes(code)) return { label: 'FOG', type: 'fog', color: '#a3bac8' };
    if ([51, 53, 55, 56, 57].includes(code)) return { label: 'DRIZZLE', type: 'drizzle', color: '#6fc4ec' };
    if ([61, 63, 65, 66, 67].includes(code)) return { label: 'RAIN', type: 'rain', color: '#64baf0' };
    if ([80, 81, 82].includes(code)) return { label: 'SHOWERS', type: 'showers', color: '#64baf0' };
    if ([71, 73, 75, 77, 85, 86].includes(code)) return { label: 'SNOW', type: 'snow', color: '#e3f2ff' };
    if ([95, 96, 99].includes(code)) return { label: 'STORM', type: 'storm', color: '#c4a6ff' };
    return { label: 'WEATHER', type: 'unknown', color: '#9ddceb' };
  }

  function celsius(value, unit) {
    return unit === 'fahrenheit' ? value * 9 / 5 + 32 : value;
  }

  function temperature(value, unit) {
    return Number.isFinite(value) ? `${Math.round(celsius(value, unit))}°` : '—';
  }

  function metric(snapshot, name, settings) {
    const descriptor = METRICS[name] || METRICS.humidity;
    const offset = descriptor.source === 'daily' ? Math.min(settings.dayOffset || 0, 6) : Math.min(settings.hour || 0, 23);
    const data = snapshot[descriptor.source || 'current'];
    const raw = descriptor.source ? data?.[descriptor.field]?.[offset] : data?.[descriptor.field];
    const missing = { ...descriptor, value: '—', unit: '' };
    if (descriptor.kind === 'clock' || descriptor.kind === 'next') {
      const date = descriptor.kind === 'clock' ? raw :
        data?.time?.[data?.precipitation?.findIndex(v => Number.isFinite(v) && v > 0)];
      if (typeof date !== 'string' || !date.includes('T')) return missing;
      const time = date.split('T')[1].slice(0,5);
      const h = Number(time.slice(0,2));
      return { ...descriptor, value: settings.hour12 ? (h % 12 || 12) + time.slice(2) : time,
        unit: settings.hour12 ? (h < 12 ? 'AM' : 'PM') : '' };
    }
    if (!Number.isFinite(raw)) return { ...descriptor, value: '—', unit: '' };
    switch (descriptor.kind) {
      case 'temp': return { ...descriptor, value: temperature(raw, settings.unit), unit: settings.unit === 'fahrenheit' ? '°F' : '°C' };
      case 'percent': return { ...descriptor, value: `${Math.round(raw)}%`, unit: '' };
      case 'condition': return { ...descriptor, value: condition(raw, snapshot.current.is_day).label, unit: '' };
      case 'compass': return { ...descriptor, value: ['N','NE','E','SE','S','SW','W','NW'][Math.round(raw/45)%8], unit: Math.round(raw)+'°' };
      case 'day': return { ...descriptor, value: raw ? 'DAY' : 'NIGHT', unit: '' };
      case 'duration': return { ...descriptor, value: Math.floor(raw/3600)+'h '+Math.floor(raw%3600/60)+'m', unit: '' };
      case 'aqi': {
        const step = name === 'euAQI' ? [20,40,60,80,100] : [50,100,150,200,300];
        const level = step.filter(v=>v<raw).length;
        return { ...descriptor, value: String(Math.round(raw)), unit: (name==='euAQI'?['GOOD','FAIR','MODERATE','POOR','VERY POOR','EXTREME']:['GOOD','MODERATE','SENSITIVE','UNHEALTHY','VERY HIGH','HAZARDOUS'])[level],
          color: ['#56dfb1','#94d775','#ffce64','#ff8e68','#ed5e75','#b594ec'][level] };
      }
      case 'air': return { ...descriptor, value: raw.toFixed(1), unit: 'µg/m³' };
      case 'pollen': return { ...descriptor, value: raw.toFixed(1), unit: 'grains/m³' };
      case 'wind': {
        const unit = settings.wind || 'km/h';
        return { ...descriptor, value: (unit === 'mph' ? raw / 1.609344 : unit === 'm/s' ? raw / 3.6 : raw).toFixed(1), unit };
      }
      case 'pressure': return { ...descriptor, value: String(Math.round(settings.mmHg ? raw*0.750062 : raw)), unit: settings.mmHg?'mmHg':'hPa' };
      case 'rain': case 'snow': {
        const cm = descriptor.kind === 'snow';
        return { ...descriptor, value: settings.inches ? (raw * (cm ? 10 : 1)/25.4).toFixed(2) : raw.toFixed(1), unit: settings.inches?'in':cm?'cm':'mm' };
      }
      case 'visibility': return { ...descriptor, value: (raw / 1000).toFixed(1), unit: 'km' };
      default: return { ...descriptor, value: String(Math.round(raw)), unit: '' };
    }
  }

  function forecast(snapshot, offset, unit) {
    const day = Math.max(0, Math.min(6, offset || 0));
    const daily = snapshot.daily || {};
    const high = daily.temperature_2m_max?.[day];
    const low = daily.temperature_2m_min?.[day];
    const code = daily.weather_code?.[day];
    const chance = daily.precipitation_probability_max?.[day];
    return {
      label: day === 0 ? 'TODAY' : day === 1 ? 'TOMORROW' : (daily.time?.[day] || `DAY ${day + 1}`).slice(5),
      high: temperature(high, unit), low: temperature(low, unit),
      chance: Number.isFinite(chance) ? `${Math.round(chance)}%` : '—',
      condition: condition(code)
    };
  }

  return { METRICS, condition, temperature, metric, forecast };
})();

if (typeof module !== 'undefined') module.exports = WeatherModel;

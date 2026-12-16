'use strict';

const WeatherModel = (() => {
  const METRICS = {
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
    if (code === 1 || code === 2) return { label: 'PARTLY CLOUDY', type: 'partly', color: '#d3e1ee' };
    if (code === 3) return { label: 'CLOUDY', type: 'cloud', color: '#b6d4e6' };
    if ([45, 48].includes(code)) return { label: 'FOG', type: 'fog', color: '#a3bac8' };
    if ([51, 53, 55, 56, 57].includes(code)) return { label: 'DRIZZLE', type: 'drizzle', color: '#6fc4ec' };
    if ([61, 63, 65, 66, 67].includes(code)) return { label: 'RAIN', type: 'rain', color: '#64baf0' };
    if ([80, 81, 82].includes(code)) return { label: 'SHOWERS', type: 'rain', color: '#64baf0' };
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
    const raw = descriptor.source === 'daily'
      ? snapshot.daily?.[descriptor.field]?.[Math.min(settings.dayOffset || 0, 6)]
      : snapshot.current?.[descriptor.field];
    if (!Number.isFinite(raw)) return { ...descriptor, value: '—', unit: '' };
    switch (descriptor.kind) {
      case 'temp': return { ...descriptor, value: temperature(raw, settings.unit), unit: settings.unit === 'fahrenheit' ? '°F' : '°C' };
      case 'percent': return { ...descriptor, value: `${Math.round(raw)}%`, unit: '' };
      case 'wind': return { ...descriptor, value: String(Math.round(raw)), unit: 'km/h' };
      case 'pressure': return { ...descriptor, value: String(Math.round(raw)), unit: 'hPa' };
      case 'rain': return { ...descriptor, value: raw.toFixed(1), unit: 'mm' };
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

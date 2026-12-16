'use strict';

const PREFIX = 'com.theandreyzakharov.fifine.weather.';
const ACTIONS = new Set(['current', 'metric', 'forecast', 'overview', 'carousel']);
const CACHE_MS = 15 * 60 * 1000;
const MIN_REFRESH_MS = 60 * 1000;
const instances = new Map();
const searches = new Map();
const weatherCache = new Map();
const canvas = document.createElement('canvas');
canvas.width = canvas.height = 126;
const ctx = canvas.getContext('2d');
let socket;
let phase = 0;

function send(event, context, payload, action) {
  if (socket?.readyState !== WebSocket.OPEN) return;
  socket.send(JSON.stringify({ event, context, payload, ...(action ? { action } : {}) }));
}

function draw(context) {
  const state = instances.get(context);
  if (!state) return;
  WeatherRenderer.render(ctx, state, phase);
  send('setImage', context, { target: 0, image: canvas.toDataURL('image/png') });
}

function normalize(settings = {}) {
  return {
    city: typeof settings.city === 'string' ? settings.city : '',
    cityId: Number.isSafeInteger(settings.cityId) ? settings.cityId : null,
    latitude: typeof settings.latitude === 'number' && Number.isFinite(settings.latitude) ? settings.latitude : null,
    longitude: typeof settings.longitude === 'number' && Number.isFinite(settings.longitude) ? settings.longitude : null,
    timezone: typeof settings.timezone === 'string' ? settings.timezone : '',
    unit: settings.unit === 'fahrenheit' ? 'fahrenheit' : 'celsius',
    metric: WeatherModel.METRICS[settings.metric] ? settings.metric : 'humidity',
    dayOffset: Number.isSafeInteger(settings.dayOffset) ? Math.max(0, Math.min(6, settings.dayOffset)) : 1,
    carouselInterval: Number.isFinite(settings.carouselInterval)
      ? Math.max(3, Math.min(60, settings.carouselInterval)) : 6
  };
}

function locationKey(settings) {
  if (!Number.isFinite(settings.latitude) || !Number.isFinite(settings.longitude)) return '';
  return `${settings.latitude.toFixed(4)},${settings.longitude.toFixed(4)}`;
}

function save(context) {
  const state = instances.get(context);
  if (state) send('setSettings', context, state.settings);
}

async function fetchJSON(url, signal) {
  const response = await fetch(url, { signal });
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  const value = await response.json();
  if (value.error) throw new Error(value.reason || 'Service error');
  return value;
}

async function search(context, name) {
  const state = instances.get(context);
  if (!state) return;
  searches.get(context)?.abort();
  const controller = new AbortController();
  searches.set(context, controller);
  const timeout = setTimeout(() => controller.abort(), 12000);
  try {
    const query = new URLSearchParams({ name, count: '10', language: 'en', format: 'json' });
    const data = await fetchJSON(`https://geocoding-api.open-meteo.com/v1/search?${query}`, controller.signal);
    state.searchResults = (data.results || []).map(place => ({
      id: place.id, name: place.name, admin1: place.admin1 || '', country: place.country || '',
      latitude: place.latitude, longitude: place.longitude, timezone: place.timezone || ''
    }));
    send('sendToPropertyInspector', context, { query: name, results: state.searchResults, error: '' }, PREFIX + state.action);
  } catch (error) {
    if (error.name !== 'AbortError' || searches.get(context) === controller) {
      send('sendToPropertyInspector', context, { query: name, results: [], error: error.message }, PREFIX + state.action);
    }
  } finally {
    clearTimeout(timeout);
    if (searches.get(context) === controller) searches.delete(context);
  }
}

function forecastUrl(settings) {
  const query = new URLSearchParams({
    latitude: String(settings.latitude), longitude: String(settings.longitude),
    current: [
      'temperature_2m', 'apparent_temperature', 'relative_humidity_2m', 'pressure_msl',
      'wind_speed_10m', 'wind_direction_10m', 'wind_gusts_10m', 'precipitation',
      'cloud_cover', 'visibility', 'dew_point_2m', 'uv_index', 'weather_code', 'is_day'
    ].join(','),
    daily: [
      'temperature_2m_max', 'temperature_2m_min', 'weather_code',
      'precipitation_probability_max', 'sunrise', 'sunset'
    ].join(','),
    hourly: 'temperature_2m,precipitation_probability',
    forecast_days: '7', forecast_hours: '24', timezone: 'auto'
  });
  return `https://api.open-meteo.com/v1/forecast?${query}`;
}

async function snapshotFor(settings, force = false) {
  const key = locationKey(settings);
  if (!key) throw new Error('Choose a city');
  let entry = weatherCache.get(key);
  if (!entry) {
    entry = { snapshot: null, fetchedAt: 0, lastAttempt: 0, retryAt: 0, failures: 0, promise: null };
    weatherCache.set(key, entry);
  }
  const now = Date.now();
  if (entry.promise) return entry.promise;
  if (entry.snapshot && now - entry.fetchedAt < CACHE_MS && !force) return entry.snapshot;
  if (entry.snapshot && now - entry.lastAttempt < MIN_REFRESH_MS) return entry.snapshot;
  if (now < entry.retryAt && entry.snapshot) return entry.snapshot;
  if (now < entry.retryAt) throw new Error('Retry later');
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 12000);
  entry.lastAttempt = now;
  entry.promise = (async () => {
    try {
      const data = await fetchJSON(forecastUrl(settings), controller.signal);
      if (!Number.isFinite(data.current?.temperature_2m) || !Array.isArray(data.daily?.time)) {
        throw new Error('Incomplete weather data');
      }
      entry.snapshot = data;
      entry.fetchedAt = Date.now();
      entry.failures = 0;
      entry.retryAt = 0;
      return data;
    } catch (error) {
      entry.failures += 1;
      entry.retryAt = Date.now() + Math.min(30 * 60 * 1000, 60 * 1000 * (2 ** Math.min(entry.failures - 1, 5)));
      if (entry.snapshot) return entry.snapshot;
      throw error;
    } finally {
      clearTimeout(timeout);
      entry.promise = null;
    }
  })();
  return entry.promise;
}

async function update(context, force = false) {
  const state = instances.get(context);
  if (!state) return;
  const key = locationKey(state.settings);
  if (!key) {
    state.status = 'SET CITY';
    draw(context);
    return;
  }
  const oldSnapshot = state.snapshot;
  state.status = oldSnapshot ? '' : 'LOADING';
  draw(context);
  try {
    const snapshot = await snapshotFor(state.settings, force);
    if (instances.get(context) !== state || locationKey(state.settings) !== key) return;
    state.snapshot = snapshot;
    const cache = weatherCache.get(key);
    state.status = cache && cache.retryAt > Date.now() ? 'STALE' : '';
    draw(context);
  } catch (error) {
    if (instances.get(context) !== state) return;
    state.status = error.name === 'AbortError' ? 'TIMEOUT' : 'OFFLINE';
    send('sendToPropertyInspector', context, { error: error.message }, PREFIX + state.action);
    draw(context);
  }
}

function changeSettings(context, values) {
  const state = instances.get(context);
  if (!state || !values || typeof values !== 'object') return;
  const next = normalize({ ...state.settings, ...values });
  const moved = locationKey(next) !== locationKey(state.settings);
  state.settings = next;
  if (moved) state.snapshot = null;
  save(context);
  if (moved) update(context);
  else draw(context);
}

function handle(message) {
  const action = typeof message.action === 'string' && message.action.startsWith(PREFIX)
    ? message.action.slice(PREFIX.length) : '';
  if (message.action && !ACTIONS.has(action)) return;
  const context = message.context;
  const state = instances.get(context);
  switch (message.event) {
    case 'willAppear': {
      if (!ACTIONS.has(action)) break;
      const settings = normalize(message.payload?.settings);
      instances.set(context, {
        action, settings, snapshot: null, status: 'LOADING', searchResults: [],
        carouselIndex: 0, lastSwitch: Date.now()
      });
      draw(context);
      update(context);
      break;
    }
    case 'keyUp':
      if (!state) break;
      if (state.action === 'forecast') {
        changeSettings(context, { dayOffset: (state.settings.dayOffset + 1) % 7 });
      } else if (state.action === 'carousel') {
        state.carouselIndex = (state.carouselIndex + 1) % 4;
        state.lastSwitch = Date.now();
        draw(context);
      } else {
        update(context, true);
      }
      break;
    case 'sendToPlugin': {
      if (!state) break;
      const name = message.payload?.search;
      if (typeof name === 'string' && name.trim().length >= 2) search(context, name.trim());
      const choice = message.payload?.choose;
      if (Number.isSafeInteger(choice)) {
        const place = state.searchResults.find(result => result.id === choice);
        if (!place) break;
        changeSettings(context, {
          city: place.name, cityId: place.id, latitude: place.latitude,
          longitude: place.longitude, timezone: place.timezone
        });
        send('sendToPropertyInspector', context, { selected: place, error: '' }, PREFIX + state.action);
      }
      if (message.payload?.settings) changeSettings(context, message.payload.settings);
      break;
    }
    case 'didReceiveSettings':
      if (!state) break;
      state.settings = normalize(message.payload?.settings);
      draw(context);
      break;
    case 'willDisappear':
      searches.get(context)?.abort();
      searches.delete(context);
      instances.delete(context);
      break;
  }
}

function connectElgatoStreamDeckSocket(port, uuid, event) {
  socket = new WebSocket(`ws://127.0.0.1:${port}`);
  socket.addEventListener('open', () => socket.send(JSON.stringify({ uuid, event })));
  socket.addEventListener('message', ({ data }) => {
    try { handle(JSON.parse(data)); } catch (error) { console.error('Weather message error', error); }
  });
}

setInterval(() => {
  phase = (phase + 0.28) % (2 * Math.PI);
  const now = Date.now();
  for (const [context, state] of instances) {
    if (state.action === 'carousel' && now - state.lastSwitch >= state.settings.carouselInterval * 1000) {
      state.carouselIndex = (state.carouselIndex + 1) % 4;
      state.lastSwitch = now;
    }
    draw(context);
    const key = locationKey(state.settings);
    const cache = weatherCache.get(key);
    if (key && cache && !cache.promise && now - cache.fetchedAt >= CACHE_MS && now >= cache.retryAt) {
      update(context);
    }
  }
}, 1500);

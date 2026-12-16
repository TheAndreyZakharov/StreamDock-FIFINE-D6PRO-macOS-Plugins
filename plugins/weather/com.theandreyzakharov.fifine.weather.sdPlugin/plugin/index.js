'use strict';

const ACTION = 'com.theandreyzakharov.fifine.weather.current';
const CACHE_MS = 15 * 60 * 1000;
const instances = new Map();
const requests = new Map();
const searches = new Map();
const canvas = document.createElement('canvas');
canvas.width = canvas.height = 126;
const ctx = canvas.getContext('2d');
let socket;
let phase = 0;

function send(event, context, payload, action) {
  if (socket?.readyState !== WebSocket.OPEN) return;
  socket.send(JSON.stringify({ event, context, payload, ...(action ? { action } : {}) }));
}

function condition(code, day) {
  if (code === 0) return { label: day ? 'CLEAR' : 'CLEAR NIGHT', glyph: day ? '☀' : '☾', color: '#ffd479' };
  if ([1, 2, 3].includes(code)) return { label: 'CLOUDY', glyph: '☁', color: '#b7d8e8' };
  if ([45, 48].includes(code)) return { label: 'FOG', glyph: '≋', color: '#a4bccb' };
  if ([51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82].includes(code)) return { label: 'RAIN', glyph: '☂', color: '#64c5f5' };
  if ([71, 73, 75, 77, 85, 86].includes(code)) return { label: 'SNOW', glyph: '✳', color: '#d9ecff' };
  if ([95, 96, 99].includes(code)) return { label: 'STORM', glyph: 'ϟ', color: '#c4a3ff' };
  return { label: 'WEATHER', glyph: '◌', color: '#9ddceb' };
}

function draw(context) {
  const state = instances.get(context);
  if (!state) return;
  const data = state.data;
  const icon = data ? condition(data.weather_code, data.is_day) : null;
  ctx.fillStyle = '#05070b';
  ctx.fillRect(0, 0, 126, 126);
  ctx.strokeStyle = '#1f3340';
  ctx.lineWidth = 2;
  ctx.beginPath();
  ctx.arc(63, 47, 33, 0, 2 * Math.PI);
  ctx.stroke();
  if (icon) {
    ctx.strokeStyle = icon.color;
    ctx.lineWidth = 3;
    ctx.lineCap = 'round';
    ctx.beginPath();
    ctx.arc(63, 47, 33, phase, phase + 0.55);
    ctx.stroke();
    ctx.fillStyle = icon.color;
    ctx.textAlign = 'center';
    ctx.font = '36px sans-serif';
    ctx.fillText(icon.glyph, 63, 60);
    ctx.fillStyle = '#ffffff';
    ctx.font = 'bold 29px sans-serif';
    ctx.fillText(`${Math.round(data.temperature_2m)}°`, 63, 95);
    ctx.fillStyle = state.status ? '#e7ad81' : '#99b9c8';
    ctx.font = 'bold 10px sans-serif';
    ctx.fillText((state.status || state.cityName).slice(0, 15).toUpperCase(), 63, 114);
  } else {
    ctx.fillStyle = '#9ddceb';
    ctx.textAlign = 'center';
    ctx.font = 'bold 13px sans-serif';
    ctx.fillText(state.status || 'SET CITY', 63, 53);
    ctx.fillStyle = '#708b99';
    ctx.font = '11px sans-serif';
    ctx.fillText('WEATHER', 63, 103);
  }
  send('setImage', context, { target: 0, image: canvas.toDataURL('image/png') });
}

async function fetchJSON(url, signal) {
  const response = await fetch(url, { signal });
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  const data = await response.json();
  if (data.error) throw new Error(data.reason || 'Service error');
  return data;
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
    const response = await fetchJSON(`https://geocoding-api.open-meteo.com/v1/search?${query}`, controller.signal);
    state.searchResults = (response.results || []).map(place => ({
      id: place.id,
      name: place.name,
      admin1: place.admin1 || '',
      country: place.country || '',
      latitude: place.latitude,
      longitude: place.longitude,
      timezone: place.timezone || ''
    }));
    send('sendToPropertyInspector', context, { query: name, results: state.searchResults, error: '' }, ACTION);
  } catch (error) {
    if (error.name !== 'AbortError' || searches.get(context) === controller) {
      send('sendToPropertyInspector', context, { query: name, results: [], error: error.message }, ACTION);
    }
  } finally {
    clearTimeout(timeout);
    if (searches.get(context) === controller) searches.delete(context);
  }
}

async function update(context) {
  const state = instances.get(context);
  if (!state) return;
  requests.get(context)?.abort();
  const controller = new AbortController();
  requests.set(context, controller);
  const timeout = setTimeout(() => controller.abort(), 12000);
  state.status = 'LOADING';
  draw(context);
  try {
    if (!Number.isFinite(state.latitude) || !Number.isFinite(state.longitude)) {
      state.status = 'SET CITY';
      draw(context);
      return;
    }
    const query = new URLSearchParams({
      latitude: String(state.latitude), longitude: String(state.longitude),
      current: 'temperature_2m,weather_code,is_day,relative_humidity_2m,wind_speed_10m',
      timezone: 'auto'
    });
    const weather = await fetchJSON(`https://api.open-meteo.com/v1/forecast?${query}`, controller.signal);
    if (!Number.isFinite(weather.current?.temperature_2m)) throw new Error('No current data');
    state.data = weather.current;
    state.updated = Date.now();
    state.status = '';
    draw(context);
  } catch (error) {
    if (error.name === 'AbortError' && requests.get(context) !== controller) return;
    state.status = error.name === 'AbortError' ? 'TIMEOUT' : 'OFFLINE';
    send('sendToPropertyInspector', context, { error: error.message }, ACTION);
    draw(context);
  } finally {
    clearTimeout(timeout);
    if (requests.get(context) === controller) requests.delete(context);
  }
}

function handle(message) {
  if (message.action && message.action !== ACTION) return;
  const context = message.context;
  switch (message.event) {
    case 'willAppear': {
      const settings = message.payload?.settings || {};
      instances.set(context, {
        cityName: typeof settings.city === 'string' ? settings.city : '',
        latitude: Number(settings.latitude), longitude: Number(settings.longitude),
        status: 'SET CITY', data: null, updated: 0, searchResults: []
      });
      if (settings.latitude == null || settings.longitude == null) {
        instances.get(context).latitude = NaN;
      }
      draw(context);
      update(context);
      break;
    }
    case 'keyUp':
      update(context);
      break;
    case 'sendToPlugin': {
      const state = instances.get(context);
      if (!state) break;
      const name = message.payload?.search;
      if (typeof name === 'string' && name.trim().length >= 2) search(context, name.trim());
      const choice = message.payload?.choose;
      if (Number.isSafeInteger(choice)) {
        const place = state.searchResults.find(result => result.id === choice);
        if (!place) break;
        state.cityName = place.name;
        state.latitude = place.latitude;
        state.longitude = place.longitude;
        state.data = null;
        state.updated = 0;
        send('setSettings', context, {
          city: place.name, cityId: place.id, latitude: place.latitude,
          longitude: place.longitude, timezone: place.timezone
        });
        send('sendToPropertyInspector', context, { selected: place, error: '' }, ACTION);
        update(context);
      }
      break;
    }
    case 'didReceiveSettings': {
      const state = instances.get(context);
      if (!state) break;
      const settings = message.payload?.settings || {};
      if (typeof settings.city === 'string') state.cityName = settings.city;
      if (Number.isFinite(settings.latitude)) state.latitude = settings.latitude;
      if (Number.isFinite(settings.longitude)) state.longitude = settings.longitude;
      draw(context);
      break;
    }
    case 'willDisappear':
      requests.get(context)?.abort();
      requests.delete(context);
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
  phase = (phase + 0.3) % (2 * Math.PI);
  for (const [context, state] of instances) {
    if (state.data) draw(context);
    if (!requests.has(context) && Date.now() - state.updated >= CACHE_MS) update(context);
  }
}, 1500);

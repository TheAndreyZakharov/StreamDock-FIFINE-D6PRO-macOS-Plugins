'use strict';

const PREFIX = 'com.theandreyzakharov.fifine.weather.';
const ACTIONS = new Set(['current', 'metric', 'forecast', 'overview', 'carousel']);
const CACHE_MS = 15 * 60 * 1000;
const MIN_REFRESH_MS = 60 * 1000;
const instances = new Map();
const searches = new Map();
const weatherCache = new Map();
// Browser storage is optional (some Control Deck web views reject it).
function read(name, fallback) {
  try {return JSON.parse(localStorage.getItem('fifine.weather.v2.'+name)) ?? fallback;} catch {return fallback;}
}
function write(name, value) {
  try {localStorage.setItem('fifine.weather.v2.'+name,JSON.stringify(value));} catch {}
}
const saved = read('places', []);
const places = new Map((Array.isArray(saved)?saved:[]).filter(p=>p&&locationKey(p)).map(p=>[locationKey(p),p]));
const storedCache = read('cache',{});
const disk = storedCache && typeof storedCache==='object' && !Array.isArray(storedCache) ? storedCache : {};
let defaultPlace = read('default','');
function air(settings) {return WeatherModel.METRICS[settings.metric]?.source==='air';}
function keyFor(settings) {
  const key=locationKey(settings);
  return key ? key+(air(settings)?':air':'') : '';
}
function remember(context, place) {
  const key = locationKey(place);
  if(!key) return;
  places.set(key,place);
  while (places.size > 32) places.delete(places.keys().next().value);
  write('places',[...places.values()]);
  changeSettings(context,place);
  send('sendToPropertyInspector',context,{selected:{name:place.city},error:''},PREFIX+instances.get(context).action);
}
function sendPlaces(context) {
  const state=instances.get(context);
  send('sendToPropertyInspector',context,{
    places:[...places].map(([key,p])=>({key,city:p.city,default:key===defaultPlace})),
    current:locationKey(state.settings)
  },PREFIX+state.action);
}
const canvas = document.createElement('canvas');
canvas.width = canvas.height = 126;
const ctx = canvas.getContext('2d');
let socket;
const reduced = typeof matchMedia === 'function' ? matchMedia('(prefers-reduced-motion: reduce)') : null;
let animation, refreshHz=0, offset=0, phase=0, lastTick=0, nextTick=0;
const elapsed = () => globalThis.performance?.now?.() ?? Date.now();
const rates=new Map([['off',0],['slow',2],['auto',10],['fluid',15],['adaptive30',30],['experimental60',60]]);
const motionRate = mode => rates.get(mode) ?? 10;
function moving(state) {
  return state.settings.appearance?.showDecoration !== false
    && motionRate(state.settings.appearance?.motion)>0 && !reduced?.matches;
}
function clock() {
  const visible=Array.from(instances.entries()).filter(([,s])=>moving(s));
  if(!visible.length) { stopMotion(); return; }
  const now=elapsed(), interval=1000/refreshHz;
  if(!refreshHz || now+1<nextTick) return;
  nextTick=Math.max(now+interval/2,nextTick+interval);
  const delta=Math.max(0,Math.min(200,now-lastTick));
  lastTick=now;
  if(socket?.readyState!==WebSocket.OPEN || socket.bufferedAmount>65536) return;
  const slots=Math.min(3, Math.max(1, Math.floor((refreshHz>=30?60:30)/refreshHz)));
  phase=(phase+delta*Math.PI/2000*Math.min(1,slots/visible.length))%(8*Math.PI);
  let used=0;
  for(let i=0;i<visible.length && used<slots;i++) {
    if(socket.bufferedAmount>65536) break;
    const [id,s]=visible[offset%visible.length];
    offset=(offset+1)%visible.length;
    const period=1000/motionRate(s.settings.appearance.motion), due=s.due??now;
    if(now+1<due) continue;
    s.due=Math.max(now+period/2,due+period);
    draw(id,true); used++;
  }
}
function stopMotion() {
  if(animation!=null) clearInterval(animation);
  animation=null; refreshHz=0; nextTick=0;
}
function animate() {
  const hz=Array.from(instances.values()).reduce((max,s)=>moving(s)?Math.max(max,motionRate(s.settings.appearance.motion)):max,0);
  if(hz!==refreshHz) stopMotion();
  if(!hz || socket?.readyState!==WebSocket.OPEN) return;
  if(animation==null){
    refreshHz=hz; lastTick=elapsed(); nextTick=lastTick+1000/hz;
    animation=setInterval(clock,1000/hz);
  }
}
reduced?.addEventListener?.('change',()=>{ animate(); for(const id of instances.keys()) draw(id); });

function send(event, context, payload, action) {
  if (socket?.readyState !== WebSocket.OPEN) return;
  socket.send(JSON.stringify({ event, context, payload, ...(action ? { action } : {}) }));
}

function framePhase(state) {
  if(!moving(state))return 0;
  return state.settings.appearance.motion==='slow'?phase/4:phase;
}

function draw(context, animated = false) {
  const state = instances.get(context);
  if (!state) return;
  if(!animated) animate();
  WeatherRenderer.render(ctx,state,framePhase(state));
  if(!animated) state.due=elapsed()+1000/Math.max(1,motionRate(state.settings.appearance.motion));
  const image=canvas.toDataURL('image/png');
  if (animated && state.lastImage===image) return;
  state.lastImage=image;
  send('setImage', context, { target: 0, image });
}

function coordinate(value) {
  if (typeof value !== 'number' && (typeof value !== 'string' || !value.trim())) return null;
  const number=Number(value);
  return Number.isFinite(number)?number:null;
}

function normalize(settings = {}) {
  settings = settings || {};
  return {
    appearance: settings.appearance && typeof settings.appearance === 'object' ? settings.appearance : {},
    hour: Number.isInteger(settings.hour) ? Math.max(0, Math.min(23,settings.hour)) : 0,
    wind: ['km/h','m/s','mph'].includes(settings.wind) ? settings.wind : 'km/h',
    inches: !!settings.inches, mmHg: !!settings.mmHg, hour12: !!settings.hour12,
    city: typeof settings.city === 'string' ? settings.city : '',
    cityId: Number.isSafeInteger(settings.cityId) ? settings.cityId : null,
    latitude: coordinate(settings.latitude),
    longitude: coordinate(settings.longitude),
    timezone: typeof settings.timezone === 'string' ? settings.timezone : '',
    unit: settings.unit === 'fahrenheit' ? 'fahrenheit' : 'celsius',
    metric: Object.prototype.hasOwnProperty.call(WeatherModel.METRICS, settings.metric) ? settings.metric : 'humidity',
    dayOffset: Number.isSafeInteger(settings.dayOffset) ? Math.max(0, Math.min(6, settings.dayOffset)) : 1,
    carouselInterval: Number.isFinite(settings.carouselInterval)
      ? Math.max(3, Math.min(60, settings.carouselInterval)) : 6
  };
}

function locationKey(settings) {
  if (!Number.isFinite(settings.latitude) || !Number.isFinite(settings.longitude) || Math.abs(settings.latitude)>90 || Math.abs(settings.longitude)>180) return '';
  return `${settings.latitude.toFixed(4)},${settings.longitude.toFixed(4)}`;
}

function save(context) {
  const state = instances.get(context);
  if (state) send('setSettings', context, state.settings);
}

async function fetchJSON(url, signal) {
  const response = await fetch(url, { signal });
  if (!response.ok) {
    const detail = await response.json().catch(() => null);
    const error = new Error(typeof detail?.reason === 'string' ? detail.reason : `HTTP ${response.status}`);
    error.status = response.status;
    throw error;
  }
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
    if (searches.get(context)!==controller || instances.get(context)!==state) return;
    state.searchResults = (data.results || []).map(place => ({
      id: place.id, name: place.name, admin1: place.admin1 || '', country: place.country || '',
      latitude: place.latitude, longitude: place.longitude, timezone: place.timezone || ''
    }));
    send('sendToPropertyInspector', context, { query: name, results: state.searchResults, error: '' }, PREFIX + state.action);
  } catch (error) {
    if (searches.get(context) === controller && instances.get(context)===state) {
      send('sendToPropertyInspector', context, { query: name, results: [], error: error.message }, PREFIX + state.action);
    }
  } finally {
    clearTimeout(timeout);
    if (searches.get(context) === controller) searches.delete(context);
  }
}

function forecastUrl(settings, basic = false) {
  if (air(settings)) {
    const fields = Object.values(WeatherModel.METRICS).filter(m=>m.source==='air').map(m=>m.field);
    const query = new URLSearchParams({latitude:String(settings.latitude),longitude:String(settings.longitude),
      hourly:fields.join(','),forecast_hours:'24',timezone:'auto'});
    return 'https://air-quality-api.open-meteo.com/v1/air-quality?'+query;
  }
  const query = new URLSearchParams({
    latitude: String(settings.latitude), longitude: String(settings.longitude),
    current: basic ? 'temperature_2m,weather_code,is_day,relative_humidity_2m,wind_speed_10m,precipitation' : [
      'temperature_2m', 'apparent_temperature', 'relative_humidity_2m', 'pressure_msl',
      'wind_speed_10m', 'wind_direction_10m', 'wind_gusts_10m', 'precipitation',
      'cloud_cover', 'visibility', 'dew_point_2m', 'uv_index', 'weather_code', 'is_day'
    ].join(','),
    daily: basic ? 'temperature_2m_max,temperature_2m_min,weather_code,precipitation_probability_max' : [
      'temperature_2m_max', 'temperature_2m_min', 'weather_code',
      'precipitation_probability_max', 'sunrise', 'sunset','daylight_duration','precipitation_sum','snowfall_sum','wind_speed_10m_max'
    ].join(','),
    hourly: 'temperature_2m,precipitation_probability,precipitation',
    forecast_days: '7', timezone: 'auto'
  });
  if (basic) query.delete('hourly');
  return `https://api.open-meteo.com/v1/forecast?${query}`;
}

async function snapshotFor(settings, force = false) {
  const key = keyFor(settings);
  if (!key) throw new Error('Choose a city');
  let entry = weatherCache.get(key);
  if (!entry) {
    entry = { snapshot: null, fetchedAt: 0, lastAttempt: 0, retryAt: 0, failures: 0, promise: null };
    const previous=disk[key];
    if (previous && previous.key===key && Number.isFinite(previous.fetchedAt) && previous.fetchedAt <= Date.now()
        && Date.now()-previous.fetchedAt < 48*3600000 && previous.snapshot?.current && previous.snapshot?.daily) {
      entry.snapshot=previous.snapshot;entry.fetchedAt=previous.fetchedAt;
    }
    weatherCache.set(key, entry);
    for (const [id, item] of weatherCache) {
      if (weatherCache.size <= 32) break;
      if (id!==key && !item.promise && ![...instances.values()].some(state=>keyFor(state.settings)===id)) weatherCache.delete(id);
    }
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
      let data;
      try {
        data = await fetchJSON(forecastUrl(settings), controller.signal);
      } catch (error) {
        // Optional fields must not make basic weather unusable when the
        // upstream model rejects part of the expanded request.
        if (air(settings) || ![400,422].includes(error.status)) throw error;
        data = await fetchJSON(forecastUrl(settings,true), controller.signal);
      }
      if (air(settings)) {
        if (!Array.isArray(data.hourly?.time)) throw new Error('Incomplete air quality data');
        data.air=data.hourly;data.current={};data.daily={};
      } else if (!Number.isFinite(data.current?.temperature_2m) || !Array.isArray(data.daily?.time)) {
        throw new Error('Incomplete weather data');
      }
      if (!air(settings) && Array.isArray(data.hourly?.time) && typeof data.current?.time==='string') {
        const hour=data.current.time.slice(0,13);
        const start=data.hourly.time.findIndex(time=>typeof time==='string' && time.slice(0,13)===hour);
        for (const field of Object.keys(data.hourly)) {
          if (Array.isArray(data.hourly[field])) data.hourly[field]=data.hourly[field].slice(Math.max(0,start),Math.max(0,start)+24);
        }
      }
      entry.snapshot = data;
      entry.fetchedAt = Date.now();
      entry.failures = 0;
      disk[key]={key,snapshot:data,fetchedAt:entry.fetchedAt};
      for(const item of Object.values(disk).filter(item=>item?.key).sort((a,b)=>b.fetchedAt-a.fetchedAt).slice(16)) delete disk[item.key];
      write('cache',disk);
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
  const key = keyFor(state.settings);
  if (!key) { state.snapshot=null;state.status='SET CITY';draw(context);return; }
  const pending=snapshotFor(state.settings,force);
  const cache=weatherCache.get(key);
  if(cache?.snapshot) state.snapshot=cache.snapshot;
  state.status = !state.snapshot?'LOADING':Date.now()-cache.fetchedAt>=CACHE_MS || cache.retryAt>Date.now()?'STALE':'';
  draw(context);
  let snapshot, error;
  try {snapshot=await pending;} catch (failure) {error=failure;}
  // All keys showing this source must advance together, even when only one
  // instance owned the timer tick or another disappeared during the request.
  for (const [id,item] of instances) {
    if(keyFor(item.settings)!==key)continue;
    if (snapshot) {
      item.snapshot=snapshot;item.status=cache.retryAt>Date.now()?'STALE':'';
      send('sendToPropertyInspector',id,{weatherStatus:item.status?'Showing saved weather.':'Weather updated.'},PREFIX+item.action);
    } else {
      item.status=item.snapshot?'STALE':error?.name==='AbortError'?'TIMEOUT':'OFFLINE';
      send('sendToPropertyInspector',id,{error:error?.message || item.status},PREFIX+item.action);
    }
    draw(id);
  }
}

function changeSettings(context, values) {
  const state = instances.get(context);
  if (!state || !values || typeof values !== 'object') return;
  const next = normalize({ ...state.settings, ...values });
  if(state.action!=='metric' && air(next)) next.metric='humidity';
  const moved = keyFor(next) !== keyFor(state.settings);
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
      if(!locationKey(settings)&&places.has(defaultPlace)) Object.assign(settings,places.get(defaultPlace));
      if(action!=='metric' && air(settings)) settings.metric='humidity';
      instances.set(context, {
        action, settings, snapshot: null, status: 'LOADING', searchResults: [],
        carouselIndex: 0, lastSwitch: Date.now()
      });
      draw(context);
      update(context);
      break;
    }
    case 'keyDown':
      if(state)state.down=Date.now();
      break;
    case 'keyUp':
      if (!state) break;
      if (state.down && Date.now()-state.down>=700) {state.down=null;update(context,true);break;}
      state.down=null;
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
      const data=message.payload || {};
      if(data.requestPreview) {
        WeatherRenderer.render(ctx,state,framePhase(state));
        send('sendToPropertyInspector',context,{ keyPreview:canvas.toDataURL('image/png') },PREFIX+state.action);
        break;
      }
      if(data.coords && locationKey(data.coords)) {
        const {city,latitude,longitude}=data.coords;
        remember(context,{city:String(city).slice(0,64),cityId:null,latitude,longitude,timezone:''});
      }
      if(places.has(data.place))remember(context,places.get(data.place));
      if(places.has(data.default)){defaultPlace=data.default;write('default',defaultPlace);}
      if(places.delete(data.forget)) {
        if(data.forget===defaultPlace){defaultPlace='';write('default','');}
        write('places',[...places.values()]);
      }
      if(data.coords||data.places||data.place||data.forget||data.default)sendPlaces(context);
      const name = message.payload?.search;
      if (typeof name === 'string' && name.trim().length >= 2) search(context, name.trim());
      const choice = message.payload?.choose;
      if (Number.isSafeInteger(choice)) {
        const place = state.searchResults.find(result => result.id === choice);
        if (!place) break;
        remember(context, {
          city: place.name, cityId: place.id, latitude: place.latitude,
          longitude: place.longitude, timezone: place.timezone
        });
        sendPlaces(context);
      }
      if (message.payload?.settings) changeSettings(context, message.payload.settings);
      break;
    }
    case 'didReceiveSettings':
      if (!state) break;
      const old = keyFor(state.settings);
      state.settings = normalize({ ...state.settings, ...message.payload?.settings });
      if(!locationKey(state.settings)&&places.has(defaultPlace)) Object.assign(state.settings,places.get(defaultPlace));
      if(state.action!=='metric' && air(state.settings))state.settings.metric='humidity';
      if (old!==keyFor(state.settings)) {state.snapshot=null;update(context);} else draw(context);
      break;
    case 'willDisappear':
      searches.get(context)?.abort();
      searches.delete(context);
      instances.delete(context);
      animate();
      break;
  }
}

function connectElgatoStreamDeckSocket(port, uuid, event) {
  // Replacement can register before the old socket's close event arrives.
  // Discard old keys now and ignore every listener from that previous session.
  stopMotion();
  for(const item of searches.values()) item.abort();
  searches.clear(); instances.clear();
  const previous=socket, current=new WebSocket(`ws://127.0.0.1:${port}`);
  socket=current;
  previous?.close?.();
  current.addEventListener('close', () => {
    if(socket!==current) return;
    stopMotion();
    for(const item of searches.values()) item.abort();
    searches.clear(); instances.clear();
  });
  current.addEventListener('open', () => { if(socket===current) current.send(JSON.stringify({uuid,event})); });
  current.addEventListener('message', ({ data }) => {
    if(socket!==current) return;
    try { handle(JSON.parse(data)); } catch (error) { console.error('Weather message error', error); }
  });
}

setInterval(() => {
  const now = Date.now();
  for (const [context, state] of instances) {
    if (state.action === 'carousel' && now - state.lastSwitch >= state.settings.carouselInterval * 1000) {
      state.carouselIndex = (state.carouselIndex + 1) % 4;
      state.lastSwitch = now;
      draw(context);
    }
    const key = keyFor(state.settings);
    const cache = weatherCache.get(key);
    if (key && cache && !cache.promise && now - cache.fetchedAt >= CACHE_MS && now >= cache.retryAt) {
      update(context);
    }
  }
}, 1500);

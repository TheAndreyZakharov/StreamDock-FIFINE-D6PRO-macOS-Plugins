'use strict';

const city = document.getElementById('city');
const results = document.getElementById('results');
const selectButton = document.getElementById('save');
const searchButton = document.getElementById('search');
const status = document.getElementById('status');
const heading = document.getElementById('heading');
const metric = document.getElementById('metric');
const day = document.getElementById('day');
const unit = document.getElementById('unit');
const interval = document.getElementById('interval');
const hint = document.getElementById('hint');
let socket;
let context;
let action;

function connectElgatoStreamDeckSocket(port, uuid, event, app, info) {
  context = uuid;
  action = JSON.parse(info).action;
  const mode = action.split('.').pop();
  const titles = { current: 'Current Weather', metric: 'Weather Metric', forecast: 'Forecast', overview: 'Weather Overview', carousel: 'Weather Carousel' };
  heading.textContent = titles[mode] || 'Weather';
  document.getElementById('metric-wrap').style.display = mode === 'metric' ? 'block' : 'none';
  document.getElementById('carousel-wrap').style.display = mode === 'carousel' ? 'block' : 'none';
  hint.textContent = mode === 'forecast' ? 'Press the key to view the next day.'
    : mode === 'carousel' ? 'Press the key to switch view immediately.'
      : 'Press the key to refresh.';
  updateDayVisibility();
  socket = new WebSocket(`ws://127.0.0.1:${port}`);
  DeckUI.bind(socket, action, context);
  socket.addEventListener('open', () => {
    socket.send(JSON.stringify({ uuid, event }));
    socket.send(JSON.stringify({ event: 'getSettings', context }));
    send({ places: true });
  });
  socket.addEventListener('message', ({ data }) => {
    try {
      const message = JSON.parse(data);
      if (message.event === 'didReceiveSettings') {
        const settings = message.payload?.settings || {};
        if (typeof settings.city === 'string' && document.activeElement !== city) city.value = settings.city;
        if (typeof settings.metric === 'string') metric.value = settings.metric;
        if (Number.isSafeInteger(settings.dayOffset)) day.value = String(settings.dayOffset);
        if (typeof settings.unit === 'string') unit.value = settings.unit;
        if (Number.isFinite(settings.carouselInterval)) interval.value = String(settings.carouselInterval);
        for(const id of ['wind','hour']) field(id).value = settings[id] ?? (id==='wind'?'km/h':0);
        for(const id of ['mmHg','inches','hour12']) field(id).checked = !!settings[id];
        updateDayVisibility();
      }
      if (message.event === 'sendToPropertyInspector') {
        const payload = message.payload || {};
        if (Array.isArray(payload.results) && payload.query === city.value.trim()) {
          results.replaceChildren();
          for (const place of payload.results) {
            const option = document.createElement('option');
            option.value = String(place.id);
            option.textContent = [place.name, place.admin1, place.country].filter(Boolean).join(', ');
            results.append(option);
          }
          results.disabled = payload.results.length === 0;
          selectButton.disabled = payload.results.length === 0;
          status.textContent = payload.error || (payload.results.length ? 'Choose the correct location.' : 'No matching cities.');
        }
        if (Array.isArray(payload.places)) {
          field('saved').replaceChildren(new Option('Choose a place',''));
          for (const place of payload.places) field('saved').add(new Option(
            (place.default ? '★ ' : '') + place.city + ' (' + place.key + ')',place.key));
          field('saved').value=payload.current||'';
        }
        if (payload.selected) {
          city.value = payload.selected.name;
          status.textContent = `Selected ${[payload.selected.name, payload.selected.admin1, payload.selected.country].filter(Boolean).join(', ')}.`;
        }
        if (payload.weatherStatus && !status.textContent.startsWith('Searching')) status.textContent = payload.weatherStatus;
        if (payload.error && !Array.isArray(payload.results)) status.textContent = payload.error;
      }
    } catch (error) { console.error('Weather inspector message error', error); }
  });
}

function send(payload) {
  if (socket?.readyState !== WebSocket.OPEN) {
    status.textContent = 'Connection unavailable.';
    return;
  }
  socket.send(JSON.stringify({ event: 'sendToPlugin', action, context, payload }));
}

function searchCity() {
  results.replaceChildren();
  results.disabled = true;
  selectButton.disabled = true;
  const name = city.value.trim();
  if (name.length < 2) {
    status.textContent = 'Enter at least two characters.';
    return;
  }
  status.textContent = 'Searching…';
  send({ search: name });
}

city.addEventListener('input', () => {
  results.replaceChildren();
  results.disabled = true;
  selectButton.disabled = true;
  status.textContent = '';
});
city.addEventListener('keydown', event => {
  if (event.key === 'Enter') { event.preventDefault(); searchCity(); }
});
searchButton.addEventListener('click', searchCity);

selectButton.addEventListener('click', () => {
  if (results.disabled || !results.value) return;
  status.textContent = 'Loading weather…';
  send({ choose: Number(results.value) });
});

const field = id => document.getElementById(id);
field('saved').onchange = () => {if(field('saved').value) send({place:field('saved').value});};
for (const id of ['forget','default']) field(id).onclick = () => {
  if(field('saved').value) send({[id]:field('saved').value});
};
field('coords').onclick = () => {
  const latitude=field('lat').valueAsNumber, longitude=field('lon').valueAsNumber;
  if (!(Math.abs(latitude)<=90 && Math.abs(longitude)<=180)) {
    status.textContent='Enter a latitude from −90 to 90 and longitude from −180 to 180.';return;
  }
  send({coords:{latitude, longitude, city:city.value.trim() || latitude.toFixed(2)+', '+longitude.toFixed(2)}});
};
for (const id of ['wind','hour','mmHg','inches','hour12']) field(id).onchange = () => {
  const input=field(id);
  send({settings:{[id]:input.type==='checkbox'?input.checked:id==='hour'?Number(input.value):input.value}});
};

function updateDayVisibility() {
  field('hour-wrap').hidden=!(action?.endsWith('.metric') && metric.value !== 'nextRain' &&
    ['hourly','air'].includes(metric.selectedOptions[0]?.dataset.source));
  const mode = action?.split('.').pop();
  document.getElementById('day-wrap').style.display =
    mode === 'forecast' || (mode === 'metric' && (metric.value === 'rainChance' || metric.selectedOptions[0]?.dataset.source === 'daily')) ? 'block' : 'none';
}

metric.addEventListener('change', () => {
  updateDayVisibility();
  send({ settings: { metric: metric.value } });
});
day.addEventListener('change', () => send({ settings: { dayOffset: Number(day.value) } }));
unit.addEventListener('change', () => send({ settings: { unit: unit.value } }));
interval.addEventListener('change', () => send({ settings: { carouselInterval: Number(interval.value) } }));

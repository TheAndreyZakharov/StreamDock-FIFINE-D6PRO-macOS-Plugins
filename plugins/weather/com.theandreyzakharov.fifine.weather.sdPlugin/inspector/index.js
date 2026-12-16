'use strict';

const city = document.getElementById('city');
const results = document.getElementById('results');
const selectButton = document.getElementById('save');
const status = document.getElementById('status');
let socket;
let context;
let action;
let debounce;

function connectElgatoStreamDeckSocket(port, uuid, event, app, info) {
  context = uuid;
  action = JSON.parse(info).action;
  socket = new WebSocket(`ws://127.0.0.1:${port}`);
  socket.addEventListener('open', () => {
    socket.send(JSON.stringify({ uuid, event }));
    socket.send(JSON.stringify({ event: 'getSettings', context }));
  });
  socket.addEventListener('message', ({ data }) => {
    try {
      const message = JSON.parse(data);
      if (message.event === 'didReceiveSettings' && typeof message.payload?.settings?.city === 'string') {
        city.value = message.payload.settings.city;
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
        if (payload.selected) {
          city.value = payload.selected.name;
          status.textContent = `Selected ${[payload.selected.name, payload.selected.admin1, payload.selected.country].filter(Boolean).join(', ')}.`;
        }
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

city.addEventListener('input', () => {
  clearTimeout(debounce);
  results.replaceChildren();
  results.disabled = true;
  selectButton.disabled = true;
  const name = city.value.trim();
  if (name.length < 2) {
    status.textContent = 'Enter at least two characters.';
    return;
  }
  status.textContent = 'Searching…';
  debounce = setTimeout(() => send({ search: name }), 400);
});

selectButton.addEventListener('click', () => {
  if (results.disabled || !results.value) return;
  status.textContent = 'Loading weather…';
  send({ choose: Number(results.value) });
});

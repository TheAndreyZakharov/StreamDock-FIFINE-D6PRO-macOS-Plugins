'use strict';

const city = document.getElementById('city');
const status = document.getElementById('status');
let socket;
let context;
let action;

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
        if (message.payload?.city) city.value = message.payload.city;
        status.textContent = message.payload?.error || '';
      }
    } catch (error) { console.error('Weather inspector message error', error); }
  });
}

function apply() {
  if (city.value.trim().length < 2) {
    status.textContent = 'Enter at least two characters.';
    return;
  }
  if (socket?.readyState !== WebSocket.OPEN) {
    status.textContent = 'Connection unavailable.';
    return;
  }
  status.textContent = 'Searching…';
  socket.send(JSON.stringify({ event: 'sendToPlugin', action, context, payload: { city: city.value.trim() } }));
}

document.getElementById('save').addEventListener('click', apply);
city.addEventListener('keydown', event => { if (event.key === 'Enter') apply(); });

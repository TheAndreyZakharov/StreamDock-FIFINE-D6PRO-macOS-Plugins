'use strict';

const ACTION = 'com.theandreyzakharov.fifine.poc.test';
const instances = new Map();
const canvas = document.createElement('canvas');
canvas.width = canvas.height = 126;
const ctx = canvas.getContext('2d');
let socket;

function send(event, context, payload) {
  if (socket?.readyState === WebSocket.OPEN) {
    socket.send(JSON.stringify({ event, context, payload }));
  }
}

function render(context) {
  const state = instances.get(context);
  if (!state) return;
  ctx.fillStyle = '#05070b';
  ctx.fillRect(0, 0, 126, 126);
  ctx.strokeStyle = '#38d8f5';
  ctx.lineWidth = 5;
  ctx.beginPath();
  ctx.arc(63, 55, 35, -Math.PI / 2, 1.5 * Math.PI);
  ctx.stroke();
  ctx.fillStyle = '#ffffff';
  ctx.textAlign = 'center';
  ctx.font = 'bold 39px sans-serif';
  ctx.fillText(String(state.count), 63, 69);
  ctx.fillStyle = '#9ed9e7';
  ctx.font = 'bold 13px sans-serif';
  ctx.fillText(state.label.slice(0, 12), 63, 112);
  send('setImage', context, { target: 0, image: canvas.toDataURL('image/png') });
}

function handle(message) {
  if (message.action && message.action !== ACTION) return;
  const context = message.context;
  const settings = message.payload?.settings || {};
  switch (message.event) {
    case 'willAppear':
      instances.set(context, {
        count: Number.isSafeInteger(settings.count) && settings.count >= 0 ? settings.count : 0,
        label: typeof settings.label === 'string' ? settings.label : 'READY'
      });
      render(context);
      break;
    case 'keyUp': {
      const state = instances.get(context);
      if (!state) break;
      state.count += 1;
      send('setSettings', context, { count: state.count, label: state.label });
      render(context);
      break;
    }
    case 'didReceiveSettings': {
      const state = instances.get(context);
      if (!state) break;
      state.count = Number.isSafeInteger(settings.count) && settings.count >= 0 ? settings.count : state.count;
      state.label = typeof settings.label === 'string' ? settings.label : state.label;
      render(context);
      break;
    }
    case 'sendToPlugin': {
      const state = instances.get(context);
      if (!state || typeof message.payload?.label !== 'string') break;
      state.label = message.payload.label.trim() || 'READY';
      send('setSettings', context, { count: state.count, label: state.label });
      render(context);
      break;
    }
    case 'willDisappear':
      instances.delete(context);
      break;
  }
}

function connectElgatoStreamDeckSocket(port, uuid, event) {
  socket = new WebSocket(`ws://127.0.0.1:${port}`);
  socket.addEventListener('open', () => socket.send(JSON.stringify({ uuid, event })));
  socket.addEventListener('message', ({ data }) => {
    try { handle(JSON.parse(data)); } catch (error) { console.error('Invalid plugin message', error); }
  });
}

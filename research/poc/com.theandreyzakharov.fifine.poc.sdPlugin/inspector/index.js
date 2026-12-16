'use strict';

const field = document.getElementById('label');
let socket;
let context;
let action;

function connectElgatoStreamDeckSocket(port, uuid, event, app, info) {
  const properties = JSON.parse(info);
  context = uuid;
  action = properties.action;
  socket = new WebSocket(`ws://127.0.0.1:${port}`);
  socket.addEventListener('open', () => {
    socket.send(JSON.stringify({ uuid, event }));
    socket.send(JSON.stringify({ event: 'getSettings', context }));
  });
  socket.addEventListener('message', ({ data }) => {
    try {
      const message = JSON.parse(data);
      if (message.event === 'didReceiveSettings' && typeof message.payload?.settings?.label === 'string') {
        field.value = message.payload.settings.label;
      }
    } catch (error) { console.error('Invalid inspector message', error); }
  });
}

field.addEventListener('change', () => {
  if (socket?.readyState !== WebSocket.OPEN) return;
  socket.send(JSON.stringify({ event: 'sendToPlugin', action, context, payload: { label: field.value } }));
});

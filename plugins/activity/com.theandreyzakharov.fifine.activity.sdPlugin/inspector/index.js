'use strict';
const title = document.getElementById('title');
const appSection = document.getElementById('app');
const controlSection = document.getElementById('control');
const bundle = document.getElementById('bundle');
const afk = document.getElementById('afk');
let socket, context, action, settings = {}, bundles = [];
function send(payload) {
  if (socket?.readyState === WebSocket.OPEN) socket.send(JSON.stringify({event:'sendToPlugin',action,context,payload}));
}
function render() {
  afk.value = String(settings.afkMinutes || 5);
  bundle.replaceChildren(new Option('Select an application', ''));
  for (const id of bundles) bundle.add(new Option(id, id));
  bundle.value = settings.bundle || '';
}
function connectElgatoStreamDeckSocket(port, uuid, event, app, info) {
  context = uuid;
  action = JSON.parse(info).action;
  const mode = action.split('.').pop();
  title.textContent = {time:'Activity Time',application:'Application Time',control:'Activity Control'}[mode] || 'Activity Tracker';
  appSection.hidden = mode !== 'application';
  controlSection.hidden = mode !== 'control';
  socket = new WebSocket(`ws://127.0.0.1:${port}`);
  socket.addEventListener('open', () => {
    socket.send(JSON.stringify({uuid,event}));
    socket.send(JSON.stringify({event:'getSettings',context}));
    send({request:'bundles'});
  });
  socket.addEventListener('message', ({data}) => {
    try {
      const message = JSON.parse(data);
      if (message.event === 'didReceiveSettings') {settings = message.payload?.settings || {}; render();}
      if (message.event === 'sendToPropertyInspector') {bundles = message.payload?.bundles || []; render();}
    } catch (error) {console.error('Activity inspector error', error);}
  });
  render();
}
bundle.addEventListener('change', () => {settings.bundle = bundle.value; send({settings:{bundle:bundle.value}});});
afk.addEventListener('change', () => {
  const minutes = Math.max(1, Math.min(60, Number(afk.value) || 5));
  settings.afkMinutes = minutes;
  send({settings:{afkMinutes:minutes}});
});

'use strict';

const title = document.getElementById('title');
const single = document.getElementById('single');
const multiple = document.getElementById('multiple');
const rotation = document.getElementById('rotation');
const device = document.getElementById('device');
const devices = document.getElementById('devices');
const auto = document.getElementById('auto');
const interval = document.getElementById('interval');
const status = document.getElementById('status');
let socket;
let context;
let action;
let settings = {};
let known = [];

function send(payload) {
  if (socket?.readyState === WebSocket.OPEN) {
    socket.send(JSON.stringify({ event: 'sendToPlugin', action, context, payload }));
  }
}

function save(values) {
  settings = { ...settings, ...values };
  send({ settings: values });
}

function render() {
  const selected = settings.deviceId || '';
  device.replaceChildren(new Option('Select a device', ''));
  devices.replaceChildren();
  for (const item of known) {
    const suffix = item.connected ? `${item.level ?? '—'}%` : `Offline · last ${item.level ?? '—'}%`;
    device.add(new Option(`${item.name} — ${suffix}`, item.id));
    const row = document.createElement('label');
    row.className = 'device';
    const check = document.createElement('input');
    check.type = 'checkbox';
    check.value = item.id;
    check.checked = (settings.deviceIds || []).includes(item.id);
    check.addEventListener('change', () => {
      const ids = new Set(settings.deviceIds || []);
      if (check.checked) ids.add(item.id); else ids.delete(item.id);
      save({ deviceIds: Array.from(ids) });
    });
    const name = document.createElement('span');
    name.textContent = item.name;
    const detail = document.createElement('small');
    detail.textContent = suffix;
    row.append(check, name, detail);
    if (!item.connected) {
      const forget = document.createElement('button');
      forget.textContent = 'Forget';
      forget.title = `Remove ${item.name} from known devices`;
      forget.addEventListener('click', () => send({ forget: item.id }));
      row.append(forget);
    }
    devices.append(row);
  }
  device.value = selected;
  auto.checked = settings.autoRotate === true;
  interval.value = String(settings.interval || 10);
  status.textContent = known.length ? '' : 'No battery devices with stable identifiers are available.';
}

function connectElgatoStreamDeckSocket(port, uuid, event, app, info) {
  context = uuid;
  action = JSON.parse(info).action;
  const mode = action.split('.').pop();
  title.textContent = { device: 'Battery Device', carousel: 'Battery Carousel', overview: 'Battery Overview' }[mode] || 'Battery Monitor';
  single.hidden = mode !== 'device';
  multiple.hidden = mode === 'device';
  rotation.hidden = mode !== 'carousel';
  socket = new WebSocket(`ws://127.0.0.1:${port}`);
  socket.addEventListener('open', () => {
    socket.send(JSON.stringify({ uuid, event }));
    socket.send(JSON.stringify({ event: 'getSettings', context }));
    send({ request: 'devices' });
  });
  socket.addEventListener('message', ({ data }) => {
    try {
      const message = JSON.parse(data);
      if (message.event === 'didReceiveSettings') {
        settings = message.payload?.settings || {};
        render();
      }
      if (message.event === 'sendToPropertyInspector' && Array.isArray(message.payload?.devices)) {
        known = message.payload.devices;
        render();
      }
    } catch (error) { console.error('Battery inspector error', error); }
  });
}

device.addEventListener('change', () => save({ deviceId: device.value }));
auto.addEventListener('change', () => save({ autoRotate: auto.checked }));
interval.addEventListener('change', () => save({ interval: Math.max(3, Math.min(60, Number(interval.value) || 10)) }));

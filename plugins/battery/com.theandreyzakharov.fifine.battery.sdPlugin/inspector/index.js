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
const overviewLayout = document.getElementById('overviewLayout');
let socket;
let context;
let action;
let settings = {};
let known = [], bindings = {};
let gotSettings = false, gotDevices = false;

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
  const resolve=id=>bindings[id] || id;
  const selected = resolve(settings.deviceId) || '';
  const ready = gotSettings && gotDevices;
  const available = known.filter(item => Number.isInteger(item.level) && item.level >= 0 && item.level <= 100);
  const visible = new Set(available.map(item => item.id));
  const singleMode = action?.endsWith('.device');
  device.disabled = !ready;
  device.replaceChildren(new Option('Select a device', ''));
  devices.replaceChildren();
  const order = settings.deviceIds ? [...new Set(settings.deviceIds.map(resolve))] : [...visible];
  const visibleOrder = order.filter(id => visible.has(id));
  const rank = item => order.includes(item.id) ? order.indexOf(item.id) : 999;
  document.getElementById('skipOffline').checked = !!settings.skipOffline;
  document.getElementById('warning').value = settings.warning ?? 15;
  for (const item of available.sort((a,b)=>rank(a)-rank(b))) {
    const last = ' · last '+item.level+'%';
    const status = !item.connected ? 'Offline'+last : item.stale ? 'No reading'+last : item.level+'%';
    const suffix = status+' · '+item.source;
    device.add(new Option(`${item.name} — ${suffix}`, item.id));
    const row = document.createElement('label');
    row.className = 'device';
    const check = document.createElement('input');
    check.type = 'checkbox';
    check.value = item.id;
    check.checked = order.includes(item.id);
    check.disabled = !ready;
    check.addEventListener('change', () => {
      if (!ready) return;
      const ids = new Set(order);
      if (check.checked) ids.add(item.id); else ids.delete(item.id);
      save({ deviceIds: Array.from(ids) });render();
    });
    const name = document.createElement('span');
    name.textContent = item.name;
    const detail = document.createElement('small');
    detail.textContent = suffix;
    detail.title=new Date(item.lastSeen*1000).toLocaleString();
    row.append(check, name, detail);
    if(check.checked)for(const [mark,delta] of [['↑',-1],['↓',1]]) {
      const move=document.createElement('button');move.textContent=mark;move.style.width='auto';
      move.type='button';const i=visibleOrder.indexOf(item.id), neighbor=visibleOrder[i+delta];
      move.disabled=!ready || !neighbor;
      move.onclick=e=>{
        e.preventDefault();
        if (!ready || !neighbor) return;
        const ids=order.slice(), from=ids.indexOf(item.id), to=ids.indexOf(neighbor);
        [ids[from],ids[to]]=[ids[to],ids[from]];
        save({deviceIds:ids});render();
      };
      row.append(move);
    }
    if (!item.connected) {
      const forget = document.createElement('button');
      forget.textContent = 'Forget';
      forget.disabled = !ready;
      forget.title = `Remove ${item.name} from known devices`;
      forget.addEventListener('click', () => send({ forget: item.id }));
      row.append(forget);
    }
    devices.append(row);
  }
  device.value = visible.has(selected) ? selected : '';
  overviewLayout.value = ['rings','bars','concentric','semicircles'].includes(settings.overviewLayout) ? settings.overviewLayout : 'animated';
  auto.checked = settings.autoRotate === true;
  interval.value = String(settings.interval || 10);
  const hiddenBinding = singleMode ? selected && !visible.has(selected) : order.some(id => !visible.has(id));
  status.textContent = !ready ? '' : hiddenBinding ? 'Saved selection kept while its reading is unavailable.'
    : visible.size ? '' : 'No battery percentages are available.';
}

function connectElgatoStreamDeckSocket(port, uuid, event, app, info) {
  context = uuid;
  action = JSON.parse(info).action;
  const mode = action.split('.').pop();
  title.textContent = { device: 'Battery Device', carousel: 'Battery Carousel', overview: 'Battery Overview' }[mode] || 'Battery Monitor';
  single.hidden = mode !== 'device';
  multiple.hidden = mode === 'device';
  rotation.hidden = mode !== 'carousel';
  document.getElementById('overviewOptions').hidden = mode !== 'overview';
  gotSettings = gotDevices = false;
  settings = {}; known = []; bindings = {};
  render();
  socket = new WebSocket(`ws://127.0.0.1:${port}`);
  DeckUI.bind(socket, action, context);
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
        gotSettings = true;
        render();
      }
      if (message.event === 'sendToPropertyInspector' && Array.isArray(message.payload?.devices)) {
        known = message.payload.devices;
        bindings = message.payload.bindings || {};
        gotDevices = true;
        render();
      }
    } catch (error) { console.error('Battery inspector error', error); }
  });
}

document.getElementById('warning').onchange=e=>save({warning:Math.min(50,Math.max(5,Math.round(Number(e.target.value)||15)))});
document.getElementById('skipOffline').onchange=e=>save({skipOffline:e.target.checked});
device.addEventListener('change', () => { if (gotSettings && gotDevices) save({ deviceId: device.value }); });
overviewLayout.addEventListener('change', () => save({ overviewLayout: overviewLayout.value }));
auto.addEventListener('change', () => save({ autoRotate: auto.checked }));
interval.addEventListener('change', () => save({ interval: Math.max(3, Math.min(60, Number(interval.value) || 10)) }));

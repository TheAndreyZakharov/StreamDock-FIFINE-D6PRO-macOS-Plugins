'use strict';

const title = document.getElementById('title');
const single = document.getElementById('single');
const carousel = document.getElementById('carousel');
const metric = document.getElementById('metric');
const metrics = document.getElementById('metrics');
const network = document.getElementById('interface');
const auto = document.getElementById('auto');
const interval = document.getElementById('interval');
const names = Array.from(metric.options, option => [option.value, option.textContent]);
let socket;
let context;
let action;
let settings = {};
let interfaces = [];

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
  metric.value = settings.metric || 'cpu';
  network.replaceChildren(new Option('Automatic (en0 when available)', ''));
  for (const name of interfaces) network.add(new Option(name, name));
  if(settings.interface&&!interfaces.includes(settings.interface))network.add(new Option(settings.interface+' (offline)',settings.interface));
  document.getElementById('samples').value=String(settings.samples || 60);
  network.value = settings.interface || '';
  auto.checked = settings.autoRotate === true;
  interval.value = String(settings.interval || 6);
  metrics.replaceChildren();
  const selected = settings.metrics || ['cpu', 'ram', 'diskFree', 'download'];
  for (const [id, label] of names) {
    const row = document.createElement('label');
    const check = document.createElement('input');
    check.type = 'checkbox';
    check.value = id;
    check.checked = selected.includes(id);
    check.addEventListener('change', () => {
      const next = new Set(settings.metrics || ['cpu', 'ram', 'diskFree', 'download']);
      if (check.checked) next.add(id); else next.delete(id);
      if (!next.size || (action.endsWith('.overview') && next.size>4)) {check.checked=!check.checked;return;}
      save({ metrics: Array.from(next) });
    });
    row.append(check, document.createTextNode(` ${label}`));
    metrics.append(row);
  }
}

function connectElgatoStreamDeckSocket(port, uuid, event, app, info) {
  context = uuid;
  action = JSON.parse(info).action;
  const mode = action.split('.').pop();
  title.textContent = { metric: 'System Metric', overview: 'System Overview', graph: 'Metric Graph', carousel: 'Metric Carousel' }[mode] || 'System Monitor';
  single.hidden = mode === 'overview' || mode === 'carousel';
  carousel.hidden = !['overview','carousel'].includes(mode);
  document.getElementById('rotation').hidden=mode!=='carousel';
  document.getElementById('history').hidden=mode!=='graph';
  socket = new WebSocket(`ws://127.0.0.1:${port}`);
  DeckUI.bind(socket, action, context);
  socket.addEventListener('open', () => {
    socket.send(JSON.stringify({ uuid, event }));
    socket.send(JSON.stringify({ event: 'getSettings', context }));
    send({ request: 'interfaces' });
  });
  socket.addEventListener('message', ({ data }) => {
    try {
      const message = JSON.parse(data);
      if (message.event === 'didReceiveSettings') {
        settings = message.payload?.settings || {};
        render();
      }
      if (message.event === 'sendToPropertyInspector' && Array.isArray(message.payload?.interfaces)) {
        interfaces = message.payload.interfaces;
        render();
      }
    } catch (error) { console.error('System inspector error', error); }
  });
  render();
}

document.getElementById('samples').onchange=e=>save({samples:Math.max(5,Math.min(60,Math.round(Number(e.target.value)||60)))});
metric.addEventListener('change', () => save({ metric: metric.value }));
network.addEventListener('change', () => save({ interface: network.value }));
auto.addEventListener('change', () => save({ autoRotate: auto.checked }));
interval.addEventListener('change', () => save({ interval: Math.max(3, Math.min(60, Number(interval.value) || 6)) }));

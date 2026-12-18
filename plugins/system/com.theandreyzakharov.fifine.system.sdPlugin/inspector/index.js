'use strict';

const title = document.getElementById('title');
const single = document.getElementById('single');
const carousel = document.getElementById('carousel');
const metric = document.getElementById('metric');
const metrics = document.getElementById('metrics');
const network = document.getElementById('interface');
const auto = document.getElementById('auto');
const interval = document.getElementById('interval');
const names = new Map(Array.from(metric.options, option => [option.value, option.textContent]));
const saved = document.getElementById('saved');
const savedMetrics = document.getElementById('savedMetrics');
const defaultMetrics = ['cpu', 'ram', 'diskFree', 'download'];
let socket;
let context;
let action;
let settings = {};
let interfaces = [];
let available = new Set();
let live = new Set();
let gotSettings = false;
let gotAvailability = false;

function send(payload) {
  if (socket?.readyState === WebSocket.OPEN) {
    socket.send(JSON.stringify({ event: 'sendToPlugin', action, context, payload }));
  }
}

function save(values) {
  if (!gotSettings || socket?.readyState !== WebSocket.OPEN) return;
  settings = { ...settings, ...values };
  send({ settings: values });
}

function render() {
  const ready = gotSettings && gotAvailability;
  const current = names.has(settings.metric) ? settings.metric : 'cpu';
  metric.disabled = !ready;
  metric.replaceChildren();
  if (ready && !available.has(current)) {
    const unavailable = new Option(names.get(current), current);
    unavailable.append(document.createTextNode(' · —'));
    unavailable.disabled = true;
    metric.add(unavailable);
  }
  for (const [id, label] of names) {
    if (!available.has(id)) continue;
    const option = new Option(label, id);
    if (!live.has(id)) option.append(document.createTextNode(' · —'));
    metric.add(option);
  }
  metric.value = current;
  network.disabled = !ready;
  network.replaceChildren(new Option('Automatic (en0 when available)', ''));
  for (const name of interfaces) network.add(new Option(name, name));
  if(settings.interface&&!interfaces.includes(settings.interface))network.add(new Option(settings.interface+' (offline)',settings.interface));
  document.getElementById('samples').value=String(settings.samples || 60);
  network.value = settings.interface || '';
  auto.checked = settings.autoRotate === true;
  interval.value = String(settings.interval || 6);
  metrics.replaceChildren();
  savedMetrics.replaceChildren();
  const selected = [...new Set(Array.isArray(settings.metrics) ? settings.metrics : defaultMetrics)]
    .filter(id => names.has(id));
  const missing = selected.filter(id => !available.has(id));
  saved.hidden = !ready || !missing.length;
  function addRow(parent, id, removable) {
    const row = document.createElement('label');
    const check = document.createElement('input');
    check.type = 'checkbox';
    check.value = id;
    check.checked = selected.includes(id);
    check.disabled = !ready;
    check.addEventListener('change', () => {
      if (!ready) return;
      const next = new Set(selected);
      if (check.checked) next.add(id); else next.delete(id);
      if (check.checked && action.endsWith('.overview') &&
          [...next].filter(item => available.has(item)).length > 4) {
        check.checked = false;
        return;
      }
      save({ metrics: Array.from(next) });
      render();
    });
    row.append(check, document.createTextNode(` ${names.get(id)}`));
    if (removable || !live.has(id)) row.append(document.createTextNode(' · —'));
    parent.append(row);
  }
  for (const id of names.keys()) {
    if (available.has(id)) addRow(metrics, id, false);
  }
  if (ready) for (const id of missing) addRow(savedMetrics, id, true);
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
  const previous = socket;
  const connection = new WebSocket(`ws://127.0.0.1:${port}`);
  socket = connection;
  if (previous?.readyState === WebSocket.OPEN) previous.close();
  settings = {};
  interfaces = [];
  available = new Set();
  live = new Set();
  gotSettings = gotAvailability = false;
  DeckUI.bind(connection, action, context);
  connection.addEventListener('open', () => {
    if (socket !== connection) return;
    connection.send(JSON.stringify({ uuid, event }));
    connection.send(JSON.stringify({ event: 'getSettings', context }));
    send({ request: 'metrics' });
  });
  connection.addEventListener('close', () => {
    if (socket !== connection) return;
    gotAvailability = false;
    render();
  });
  connection.addEventListener('message', ({ data }) => {
    try {
      if (socket !== connection) return;
      const message = JSON.parse(data);
      if (message.event === 'didReceiveSettings') {
        settings = message.payload?.settings || {};
        gotSettings = true;
        render();
      }
      if (message.event === 'sendToPropertyInspector' && Array.isArray(message.payload?.availableMetrics)) {
        interfaces = message.payload.interfaces || [];
        available = new Set(message.payload.availableMetrics);
        live = new Set(message.payload.liveMetrics || []);
        gotAvailability = true;
        render();
      }
    } catch (error) { console.error('System inspector error', error); }
  });
  render();
}

document.getElementById('samples').onchange=e=>save({samples:Math.max(5,Math.min(60,Math.round(Number(e.target.value)||60)))});
metric.addEventListener('change', () => { if (gotAvailability && available.has(metric.value)) save({ metric: metric.value }); });
network.addEventListener('change', () => save({ interface: network.value }));
auto.addEventListener('change', () => save({ autoRotate: auto.checked }));
interval.addEventListener('change', () => save({ interval: Math.max(3, Math.min(60, Number(interval.value) || 6)) }));

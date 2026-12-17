'use strict';
const byId = id => document.getElementById(id);
const actions = {today:'Calendar Today',tomorrow:'Calendar Tomorrow',next:'Next Event',
  reminders:'Reminders Due',overview:'Calendar Overview'};
const defaults = {content:'both',todayMode:'remaining',todayDisplay:'count',showCompleted:false,
  tomorrowDisplay:'count',showFirstTime:true,showFirstTitle:false,nextDisplay:'both',nextDays:14,
  privateTitle:false,showCalendarColor:true,reminderMode:'today',overviewMode:'days',customDate:'',
  allDay:false,includeDeclined:false,includeOngoing:true,includeOverdue:true,cycleOnPress:false};
let socket, context, action, settings = {}, sources = {eventSources:[], reminderSources:[]};
let state = {};
function send(payload) {
  if (socket?.readyState === WebSocket.OPEN) socket.send(JSON.stringify({event:'sendToPlugin',action,context,payload}));
}
function save(key, value) { settings[key] = value; send({settings:{[key]:value}}); }
function keyAction() { return action?.split('.').pop(); }
function sourceList(setting) {
  const element = byId(setting), items = sources[setting];
  element.replaceChildren();
  if (!items.length) { element.textContent = 'No sources available'; return; }
  const selected = new Set(settings[setting] ?? items.map(item => item.id));
  for (const item of items) {
    const row = document.createElement('label'), check = document.createElement('input');
    check.type = 'checkbox'; check.checked = selected.has(item.id);
    check.addEventListener('change', () => {
      const next = new Set(settings[setting] ?? items.map(value => value.id));
      if (check.checked) next.add(item.id); else next.delete(item.id);
      save(setting, [...next]);
    });
    row.append(check);
    if (typeof item.color === 'string' && /^#[0-9a-f]{6}$/i.test(item.color)) {
      const dot = document.createElement('span'); dot.className = 'source-dot';
      dot.style.backgroundColor = item.color; dot.setAttribute('aria-hidden','true'); row.append(dot);
    }
    row.append(document.createTextNode(item.name));
    element.append(row);
  }
}
function status(kind, value, authorized) {
  if (state.error) return 'Calendar helper unavailable';
  if (value === 'timeout') return kind === 'events' ? 'Calendar request timed out' : 'Reminders request timed out';
  if (value === 'failed') return kind === 'events' ? 'Calendar data unavailable' : 'Reminders data unavailable';
  if (value === 'unknown' || !value) return kind === 'events' ? 'Calendar access unknown' : 'Reminders access unknown';
  if (kind === 'events') return authorized ? 'Calendar access granted' : 'Calendar access needed';
  return authorized ? 'Reminders access granted' : 'Reminders access needed';
}
function render() {
  const mode = keyAction();
  document.querySelectorAll('[data-modes]').forEach(row => {row.hidden = !row.dataset.modes.split(' ').includes(mode);});
  byId('customDateRow').hidden = mode !== 'overview' || settings.overviewMode !== 'custom';
  for (const [id, fallback] of Object.entries(defaults)) {
    const input = byId(id);
    let v = settings[id] ?? fallback;
    if (id === 'todayMode' && settings.todayMode == null && settings.includePast === true) v = 'total';
    if (id === 'includeOngoing' && mode === 'next' && settings.includeOngoing == null) v = false;
    if (input.type === 'checkbox') input.checked = v === true;
    else input.value = String(v);
  }
  sourceList('eventSources'); sourceList('reminderSources');
  byId('eventsStatus').textContent = status('events', state.eventsState, state.eventsAuthorized);
  byId('remindersStatus').textContent = status('reminders', state.remindersState, state.remindersAuthorized);
  const hint = {timeout:'Permission request timed out',failed:'Permission request failed',denied:'Permission not granted'}[state.permissionResult];
  byId('permissionStatus').hidden = !hint;
  byId('permissionStatus').textContent = hint ?? '';
}
function connectElgatoStreamDeckSocket(port, uuid, event, app, info) {
  context = uuid;
  action = JSON.parse(info).action;
  byId('title').textContent = actions[keyAction()] ?? 'Calendar';
  socket = new WebSocket('ws://127.0.0.1:' + port);
  DeckUI.bind(socket, action, context);
  socket.addEventListener('open', () => {
    socket.send(JSON.stringify({uuid,event}));
    socket.send(JSON.stringify({event:'getSettings',context}));
    send({refresh:true});
  });
  socket.addEventListener('message', ({data}) => {
    try {
      const message = JSON.parse(data);
      if (message.context && message.context !== context) return;
      if (message.event === 'didReceiveSettings') { settings = message.payload?.settings || {}; render(); }
      if (message.event === 'sendToPropertyInspector' && !message.payload?.keyPreview && message.payload) {
        state = message.payload;
        sources = {eventSources:state.eventSources ?? [],reminderSources:state.reminderSources ?? []};
        render();
      }
    } catch (error) { console.error('Calendar inspector error', error); }
  });
  render();
}
for (const id of Object.keys(defaults)) byId(id).onchange = ({target}) => {
  save(id, target.type === 'checkbox' ? target.checked : (id === 'nextDays' ? Number(target.value) : target.value));
  if (id === 'overviewMode') render();
};
byId('allEventSources').onclick=()=>{save('eventSources',null);render();};
byId('allReminderSources').onclick=()=>{save('reminderSources',null);render();};
byId('allowEvents').onclick=()=>send({requestEvents:true});
byId('allowReminders').onclick=()=>send({requestReminders:true});
byId('refresh').onclick=()=>send({refresh:true});

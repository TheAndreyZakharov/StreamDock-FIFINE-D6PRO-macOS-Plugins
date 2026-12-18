'use strict';
const byId = id => document.getElementById(id);
const actions = {today:'Calendar Today',tomorrow:'Calendar Tomorrow',next:'Next Event',
  reminders:'Reminders Due',overview:'Calendar Overview'};
const defaults = {content:'both',todayMode:'total',todayDisplay:'count',showCompleted:false,
  tomorrowDisplay:'count',showFirstTime:true,showFirstTitle:false,nextDisplay:'both',nextDays:14,
  privateTitle:false,showCalendarColor:true,reminderMode:'today',overviewMode:'days',timelineRange:'twoDays',customDate:'',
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
  const selected = new Set(Array.isArray(settings[setting]) ? settings[setting] : items.map(item => item.id));
  for (const item of items) {
    const row = document.createElement('label'), check = document.createElement('input');
    check.type = 'checkbox'; check.checked = selected.has(item.id);
    check.addEventListener('change', () => {
      const next = new Set(Array.isArray(settings[setting]) ? settings[setting] : items.map(value => value.id));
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
function status(kind) {
  const calendar = kind === 'events';
  const value = calendar ? (state.eventScope ?? state.eventsState) : (state.reminderScope ?? state.remindersState);
  if (value === 'ready' && (calendar ? state.eventsStale : state.remindersStale))
    return calendar ? 'Showing last successful Calendar check' : 'Showing last successful Reminders check';
  if (state.error) return state.helperState === 'timeout' ? 'Calendar helper timed out' : 'Calendar helper unavailable';
  const labels = {
    timeout: ['Calendar request timed out','Reminders request timed out'],
    failed: ['Calendar data unavailable','Reminders data unavailable'],
    unknown: ['Calendar access unknown','Reminders access unknown'],
    notDetermined: ['Calendar access needed','Reminders access needed'],
    denied: ['Calendar access denied','Reminders access denied'],
    restricted: ['Calendar access restricted','Reminders access restricted'],
    writeOnly: ['Calendar read access requires Full Access','Reminders access needed'],
    noSources: ['Full Access granted, but macOS returned no calendars','Access granted, but macOS returned no reminder lists'],
    noneSelected: ['No calendars selected for this key','No reminder lists selected for this key'],
    selectionMissing: ['Saved calendars are unavailable. Select calendars or choose Use all calendars.','Saved reminder lists are unavailable. Select lists or choose Use all reminder lists.'],
    selectionPartial: ['Some saved calendars are unavailable; counts may be partial.','Some saved reminder lists are unavailable; counts may be partial.']
  };
  if (value === 'ready') return calendar ? (state.eventWindowEmpty ? 'Calendar connected; no events in the checked date range' : 'Calendar access granted') : 'Reminders access granted';
  return (labels[value] ?? labels.unknown)[calendar ? 0 : 1];
}
function render() {
  const mode = keyAction();
  document.querySelectorAll('[data-modes]').forEach(row => {row.hidden = !row.dataset.modes.split(' ').includes(mode);});
  const timeline = mode === 'overview' && settings.overviewMode === 'timeline';
  byId('customDateRow').hidden = mode !== 'overview' || settings.overviewMode !== 'custom';
  byId('timelineNote').hidden = !timeline;
  byId('timelineRangeRow').hidden = !timeline;
  if (timeline) {
    byId('contentRow').hidden = true;
    byId('reminderSourcesRow').hidden = true;
  }
  for (const [id, fallback] of Object.entries(defaults)) {
    const input = byId(id);
    let v = settings[id] ?? fallback;
    if (id === 'todayMode' && settings.todayMode == null && settings.includePast === false) v = 'remaining';
    if (id === 'allDay' && settings.allDay == null) v = mode !== 'next';
    if (id === 'includeOngoing' && mode === 'next' && settings.includeOngoing == null) v = false;
    if (input.type === 'checkbox') input.checked = v === true;
    else input.value = String(v);
  }
  sourceList('eventSources'); sourceList('reminderSources');
  byId('eventsStatus').textContent = status('events');
  byId('remindersStatus').textContent = status('reminders');
  byId('allowEvents').hidden = state.eventsAuthorized === true || ['denied','restricted'].includes(state.eventsState);
  byId('allowReminders').hidden = timeline || state.remindersAuthorized === true || ['denied','restricted'].includes(state.remindersState);
  byId('remindersStatus').hidden = timeline;
  for (const kind of ['events', 'reminders']) {
    const checked = byId(kind + 'Checked'), seconds = Number(state[kind + 'ReadAt']);
    checked.hidden = !state[kind + 'Stale'] || !(seconds > 0) || kind === 'reminders' && timeline;
    checked.textContent = checked.hidden ? '' : new Date(seconds * 1000).toLocaleString();
  }
  byId('allowEvents').disabled = state.permissionPending === '--request-events';
  byId('allowReminders').disabled = state.permissionPending === '--request-reminders';
  const calendarSettings = 'In System Settings, choose Privacy & Security, then Calendars. Enable Full Access for FIFINE Calendar Helper.';
  const reminderSettings = 'In System Settings, choose Privacy & Security, then Reminders. Allow FIFINE Calendar Helper.';
  const permissionIssue = ['denied','restricted','writeOnly'];
  const hint = (state.permissionPending ? 'Waiting for macOS permission' :
    {timeout:'Permission request timed out',failed:'Permission request failed',denied:'Permission not granted',
      settings:state.permissionKind === 'reminders' ? reminderSettings : calendarSettings}[state.permissionResult])
    ?? (permissionIssue.includes(state.eventsState) ? calendarSettings :
      !timeline && permissionIssue.includes(state.remindersState) ? reminderSettings : '');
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
    send({requestStatus:true});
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

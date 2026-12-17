'use strict';
const title = document.getElementById('title');
const eventsStatus = document.getElementById('eventsStatus');
const remindersStatus = document.getElementById('remindersStatus');
const eventSources = document.getElementById('eventSources');
const reminderSources = document.getElementById('reminderSources');
const allDay = document.getElementById('allDay');
let socket, context, action, settings = {}, sources = {eventSources:[],reminderSources:[]};
function send(payload) {
  if (socket?.readyState === WebSocket.OPEN) socket.send(JSON.stringify({event:'sendToPlugin',action,context,payload}));
}
function sourceList(element, setting) {
  element.replaceChildren();
  const items = sources[setting];
  if (!items.length) {element.textContent = 'No sources available'; return;}
  const selected = settings[setting] ?? items.map(item => item.id);
  for (const item of items) {
    const row = document.createElement('label');
    const check = document.createElement('input');
    check.type = 'checkbox';
    check.checked = selected.includes(item.id);
    check.addEventListener('change', () => {
      const next = new Set(settings[setting] ?? items.map(value => value.id));
      if (check.checked) next.add(item.id); else next.delete(item.id);
      settings[setting] = [...next];
      send({settings:{[setting]:settings[setting]}});
    });
    row.append(check, document.createTextNode(item.name));
    element.append(row);
  }
}
const options = {includePast:['today','overview'], includeOngoing:['today','overview'],
  includeOverdue:['today','overview','reminders'],privateTitle:['next']};
for (const id of Object.keys(options)) document.getElementById(id).onchange=e=>{
  settings[id]=e.target.checked;send({settings:{[id]:settings[id]}});
};
function render() {
  for (const [id,modes] of Object.entries(options)) {
    const input=document.getElementById(id);
    input.parentElement.hidden=!modes.includes(action?.split('.').pop());
    input.checked=settings[id]??['includeOngoing','includeOverdue'].includes(id);
  }
  allDay.checked = settings.allDay === true;
  sourceList(eventSources,'eventSources');
  sourceList(reminderSources,'reminderSources');
}
function connectElgatoStreamDeckSocket(port, uuid, event, app, info) {
  context = uuid;
  action = JSON.parse(info).action;
  title.textContent = {today:'Calendar Today',tomorrow:'Calendar Tomorrow',next:'Next Event',reminders:'Reminders Due',overview:'Calendar Overview'}[action.split('.').pop()] || 'Calendar';
  socket = new WebSocket(`ws://127.0.0.1:${port}`);
  DeckUI.bind(socket, action, context);
  socket.addEventListener('open', () => {
    socket.send(JSON.stringify({uuid,event}));
    socket.send(JSON.stringify({event:'getSettings',context}));
    send({refresh:true});
  });
  socket.addEventListener('message', ({data}) => {
    try {
      const message = JSON.parse(data);
      if (message.event === 'didReceiveSettings') {settings = message.payload?.settings || {}; render();}
      if (message.event === 'sendToPropertyInspector') {
        if(message.payload?.error){eventsStatus.textContent='Calendar helper unavailable';remindersStatus.textContent='';return;}
        sources.eventSources = message.payload?.eventSources || [];
        sources.reminderSources = message.payload?.reminderSources || [];
        eventsStatus.textContent = message.payload?.eventsAuthorized ? 'Calendar access granted' : 'Calendar access needed';
        remindersStatus.textContent = message.payload?.remindersAuthorized ? 'Reminders access granted' : 'Reminders access needed';
        render();
      }
    } catch (error) {console.error('Calendar inspector error', error);}
  });
  render();
}
allDay.addEventListener('change', () => {settings.allDay = allDay.checked; send({settings:{allDay:allDay.checked}});});
document.getElementById('allowEvents').addEventListener('click', () => send({requestEvents:true}));
document.getElementById('allowReminders').addEventListener('click', () => send({requestReminders:true}));
document.getElementById('refresh').addEventListener('click', () => send({refresh:true}));

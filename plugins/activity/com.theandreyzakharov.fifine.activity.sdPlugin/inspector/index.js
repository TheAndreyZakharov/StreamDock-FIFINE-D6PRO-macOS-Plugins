'use strict';
const title = document.getElementById('title');
const appSection = document.getElementById('app');
const controlSection = document.getElementById('control');
const bundle = document.getElementById('bundle');
const afk = document.getElementById('afk');
const $ = id => document.getElementById(id);
let socket, context, action, settings = {}, bundles = [];
function send(payload) {
  if (socket?.readyState === WebSocket.OPEN) socket.send(JSON.stringify({event:'sendToPlugin',action,context,payload}));
}
function render() {
  afk.value = String(settings.afkMinutes || 5);
  $('period').value = settings.period || 'today';
  $('onPress').value = settings.onPress || 'none';
  $('goalPeriod').value = settings.goalPeriod || 'today';
  $('targetMinutes').value = String(settings.targetMinutes || 480);
  bundle.replaceChildren(new Option('Select an application', ''));
  for (const id of bundles) bundle.add(new Option(id, id));
  bundle.value = settings.bundle || '';
}
function connectElgatoStreamDeckSocket(port, uuid, event, app, info) {
  context = uuid;
  action = JSON.parse(info).action;
  const mode = action.split('.').pop();
  title.textContent = {time:'Activity Time',application:'Application Time',goal:'Activity Goal',graph:'Activity Graph',control:'Activity Control'}[mode] || 'Activity Tracker';
  appSection.hidden = mode !== 'application';
  controlSection.hidden = mode !== 'control';
  $('periodField').hidden = !['time','application'].includes(mode);
  $('timeField').hidden = mode !== 'time';
  $('goalField').hidden = mode !== 'goal';
  socket = new WebSocket(`ws://127.0.0.1:${port}`);
  DeckUI.bind(socket, action, context);
  socket.addEventListener('open', () => {
    socket.send(JSON.stringify({uuid,event}));
    socket.send(JSON.stringify({event:'getSettings',context}));
    send({request:'bundles'});
  });
  socket.addEventListener('message', ({data}) => {
    try {
      const message = JSON.parse(data);
      if (message.event === 'didReceiveSettings') {settings = message.payload?.settings || {}; render();}
      if (message.event === 'sendToPropertyInspector') {
        if(Array.isArray(message.payload?.bundles)){
          bundles=message.payload.bundles; render();
          $('knownApps').replaceChildren(...bundles.map(id=>new Option('',id)));
        }
        if(Number.isInteger(message.payload?.retention)) $('retention').value=String(message.payload.retention);
        if(typeof message.payload?.historyResult==='string') $('historyResult').textContent=message.payload.historyResult;
      }
    } catch (error) {console.error('Activity inspector error', error);}
  });
  render();
}
for(const op of ['json','csv','import','newSession','removeDay','removeApp','clear'])
  $('hist-'+op).onclick=()=>send({historyAction:op,bundle:$('historyApp').value.trim(),day:$('historyDay').value});
$('retention').onchange=()=>send({historyAction:'retention',days:Number($('retention').value)});
bundle.addEventListener('change', () => {settings.bundle = bundle.value; send({settings:{bundle:bundle.value}});});
for (const field of ['period','onPress','goalPeriod']) $(field).addEventListener('change', () => {
  settings[field] = $(field).value; send({settings:{[field]:settings[field]}});
});
$('targetMinutes').addEventListener('change', () => {
  const value = Math.max(15, Math.min(10080, Number($('targetMinutes').value) || 480));
  settings.targetMinutes = value; send({settings:{targetMinutes:value}});
});
afk.addEventListener('change', () => {
  const minutes = Math.max(1, Math.min(60, Number(afk.value) || 5));
  settings.afkMinutes = minutes;
  send({settings:{afkMinutes:minutes}});
});

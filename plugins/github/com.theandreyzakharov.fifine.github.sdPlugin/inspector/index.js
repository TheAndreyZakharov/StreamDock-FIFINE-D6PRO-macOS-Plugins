'use strict';
const title = document.getElementById('title');
const status = document.getElementById('status');
const count = document.getElementById('count');
const period = document.getElementById('period');
let socket, action, settings = {};
function send(payload) { socket?.send(payload); }
function connectElgatoStreamDeckSocket(port, uuid, event, app, info) {
  const connection = DeckUI.connect(port, uuid, event, info);
  if (!connection) return;
  socket = connection;
  action = connection.action;
  settings = {};
  const mode = action.split('.').pop();
  title.textContent = {count:'Contribution Count',graph:'Contribution Graph',streak:'Contribution Streak',overview:'GitHub Overview'}[mode] || 'GitHub Contributions';
  count.hidden = mode !== 'count';
  for (const id of ['graph','streak']) document.getElementById(id).hidden=mode!==id;
  DeckUI.bind(connection);
  socket.addEventListener('open', () => {
    send({refresh:true});
  });
  socket.addEventListener('message', ({data}) => {
    try {
      const message = JSON.parse(data);
      if (message.event === 'didReceiveSettings') {
        settings = message.payload?.settings || {};
        document.getElementById('layout').value=settings.layout||'grid';
        document.getElementById('source').value=settings.source||'all';
        document.getElementById('sunday').checked=settings.sunday!==false;
        document.getElementById('weeks').disabled=settings.source==='commits';
        document.getElementById('weeks').value=settings.source==='commits'?7:settings.weeks||7;
        document.getElementById('longest').checked=!!settings.longest;
        period.value = settings.period || 'last365';
      }
      if (message.event === 'sendToPropertyInspector') {
        const state = message.payload?.status || 'loading';
        const login = message.payload?.login || '';
        status.textContent = message.payload?.error || {needsAuth:'Connect a GitHub account',loading:'Loading contributions',ready:`Connected: ${login}`,partial:`Loading earlier years: ${login}`,offline:`Offline; cached days: ${login}`,error:'GitHub unavailable or token invalid'}[state] || state;
      }
    } catch (error) {console.error('GitHub inspector error', error);}
  });
}
document.getElementById('layout').onchange=e=>send({settings:{layout:e.target.value}});
document.getElementById('sunday').onchange=e=>send({settings:{sunday:e.target.checked}});
document.getElementById('source').onchange=e=>{
  const commits=e.target.value==='commits';
  document.getElementById('weeks').disabled=commits;
  document.getElementById('weeks').value=commits?7:settings.weeks||7;
  send({settings:{source:e.target.value}});
};
document.getElementById('weeks').onchange=e=>send({settings:{weeks:Number(e.target.value)}});
document.getElementById('longest').onchange=e=>send({settings:{longest:e.target.checked}});
document.getElementById('disconnect').onclick=()=>send({disconnect:true});
document.getElementById('connect').addEventListener('click', () => send({connect:true}));
document.getElementById('refresh').addEventListener('click', () => send({refresh:true}));
period.addEventListener('change', () => {settings.period = period.value; send({settings:{period:period.value}});});

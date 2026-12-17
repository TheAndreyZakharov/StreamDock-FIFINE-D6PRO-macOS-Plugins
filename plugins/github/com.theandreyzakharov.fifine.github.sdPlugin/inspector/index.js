'use strict';
const title = document.getElementById('title');
const status = document.getElementById('status');
const count = document.getElementById('count');
const period = document.getElementById('period');
let socket, context, action, settings = {};
function send(payload) {
  if (socket?.readyState === WebSocket.OPEN) socket.send(JSON.stringify({event:'sendToPlugin',action,context,payload}));
}
function connectElgatoStreamDeckSocket(port, uuid, event, app, info) {
  context = uuid;
  action = JSON.parse(info).action;
  const mode = action.split('.').pop();
  title.textContent = {count:'Contribution Count',graph:'Contribution Graph',streak:'Contribution Streak',overview:'GitHub Overview'}[mode] || 'GitHub Contributions';
  count.hidden = mode !== 'count';
  for (const id of ['graph','streak']) document.getElementById(id).hidden=mode!==id;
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
      if (message.event === 'didReceiveSettings') {
        settings = message.payload?.settings || {};
        document.getElementById('weeks').value=settings.weeks||8;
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
document.getElementById('weeks').onchange=e=>send({settings:{weeks:Number(e.target.value)}});
document.getElementById('longest').onchange=e=>send({settings:{longest:e.target.checked}});
document.getElementById('disconnect').onclick=()=>send({disconnect:true});
document.getElementById('connect').addEventListener('click', () => send({connect:true}));
document.getElementById('refresh').addEventListener('click', () => send({refresh:true}));
period.addEventListener('change', () => {settings.period = period.value; send({settings:{period:period.value}});});

'use strict';
const $=id=>document.getElementById(id);
let socket,action,settings={};
function send(payload){socket?.send(payload);}
function render(payload){
  $('status').textContent=payload.status||'Unavailable';
  const format=(duration,remaining)=>`${duration==null?'?':duration+'m'}: ${remaining==null?'N/A':remaining+'% remaining'}`;
  $('values').textContent=`${format(payload.shortDuration,payload.shortRemaining)} · ${format(payload.longDuration,payload.longRemaining)}`;
  $('updated').textContent=payload.updatedAt?`Last update: ${new Date(payload.updatedAt*1000).toLocaleTimeString()}`:'No usage snapshot yet';
  $('executable').textContent=payload.executable||'Codex CLI not found';
  $('layoutRow').hidden=!action.endsWith('.dual');
  const layout=$('layout');
  layout.value=[...layout.options].some(option=>option.value===settings.layout)?settings.layout:'rings';
  $('windowRow').hidden=!(action.endsWith('.single')||action.endsWith('.countdown'));
  $('window').value=settings.window||'short';
}
function connectElgatoStreamDeckSocket(port,uuid,event,app,info){
  const connection=DeckUI.connect(port,uuid,event,info);
  if(!connection)return;
  socket=connection;action=connection.action;settings={};
  DeckUI.bind(connection);
  socket.addEventListener('open',()=>send({refresh:true}));
  socket.addEventListener('message',({data})=>{try{const message=JSON.parse(data);if(message.event==='didReceiveSettings'){settings=message.payload?.settings||{};send({refresh:true});}if(message.event==='sendToPropertyInspector')render(message.payload||{});}catch(error){console.error('AI Usage inspector error',error);}});
}
$('layout').onchange=e=>{settings.layout=e.target.value;send({settings:{layout:settings.layout}});};
$('window').addEventListener('change',()=>{settings.window=$('window').value;send({settings:{window:settings.window}});});
$('refresh').addEventListener('click',()=>send({refresh:true}));
$('chooseExecutable').addEventListener('click',()=>send({chooseExecutable:true}));

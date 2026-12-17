'use strict';
const $=id=>document.getElementById(id);
let socket,context,action,settings={};
function send(payload){if(socket?.readyState===WebSocket.OPEN)socket.send(JSON.stringify({event:'sendToPlugin',action,context,payload}));}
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
  context=uuid;action=JSON.parse(info).action;socket=new WebSocket(`ws://127.0.0.1:${port}`);
  DeckUI.bind(socket, action, context);
  socket.addEventListener('open',()=>{socket.send(JSON.stringify({uuid,event}));socket.send(JSON.stringify({event:'getSettings',context}));send({refresh:true});});
  socket.addEventListener('message',({data})=>{try{const message=JSON.parse(data);if(message.event==='didReceiveSettings'){settings=message.payload?.settings||{};send({refresh:true});}if(message.event==='sendToPropertyInspector')render(message.payload||{});}catch(error){console.error('AI Usage inspector error',error);}});
}
$('layout').onchange=e=>{settings.layout=e.target.value;send({settings:{layout:settings.layout}});};
$('window').addEventListener('change',()=>{settings.window=$('window').value;send({settings:{window:settings.window}});});
$('refresh').addEventListener('click',()=>send({refresh:true}));
$('chooseExecutable').addEventListener('click',()=>send({chooseExecutable:true}));

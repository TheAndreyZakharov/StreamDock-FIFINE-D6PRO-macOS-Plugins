'use strict';
const $ = id => document.getElementById(id);
let context, action, socket, settings={};
function send(payload) {
  if(socket?.readyState===WebSocket.OPEN) socket.send(JSON.stringify({event:'sendToPlugin',context,action,payload}));
}
function display() {
  $('layout').value=settings.layout || 'combined';
  $('hidePaused').checked=!!settings.hidePaused;
  $('animateEqualizer').checked=settings.animateEqualizer!==false;
  $('connect').textContent=settings.enabled?'Disconnect':'Connect Spotify';
  $('retry').hidden=!settings.enabled;
}
function change(values) {
  Object.assign(settings,values);
  display();
  send({settings:values});
}
function connectElgatoStreamDeckSocket(port,uuid,event,app,info) {
  context=uuid;
  action=JSON.parse(info).action;
  socket=new WebSocket('ws://127.0.0.1:'+port);
  DeckUI.bind(socket,action,context);
  socket.addEventListener('open',()=>{
    socket.send(JSON.stringify({uuid,event}));
    socket.send(JSON.stringify({event:'getSettings',context}));
    send({status:true});
  });
  socket.addEventListener('message',({data})=>{
    let message;
    try { message=JSON.parse(data); } catch { return; }
    if(message.event==='didReceiveSettings') { settings=message.payload?.settings||{}; display(); }
    if(message.event==='sendToPropertyInspector' && message.payload?.status) {
      $('status').textContent=message.payload.status;
      $('deniedHelp').hidden=message.payload.statusCode!=='denied';
    }
  });
}
$('connect').onclick=()=>change({enabled:!settings.enabled});
$('retry').onclick=()=>send({retry:true});
$('layout').onchange=e=>change({layout:e.target.value});
$('hidePaused').onchange=e=>change({hidePaused:e.target.checked});
$('animateEqualizer').onchange=e=>change({animateEqualizer:e.target.checked});

'use strict';
const $ = id => document.getElementById(id);
let action, socket, settings={};
function send(payload) { socket?.send(payload); }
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
  const connection=DeckUI.connect(port,uuid,event,info);
  if(!connection)return;
  socket=connection;action=connection.action;settings={};
  DeckUI.bind(connection);
  socket.addEventListener('open',()=>{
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

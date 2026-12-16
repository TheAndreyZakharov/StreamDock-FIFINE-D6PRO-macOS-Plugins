'use strict';
const $=id=>document.getElementById(id);
let socket,context,action,settings={},devices=[];
function send(payload){if(socket?.readyState===WebSocket.OPEN)socket.send(JSON.stringify({event:'sendToPlugin',action,context,payload}));}
function render(payload){
  devices=payload.devices||[];
  const kind=payload.action||action.split('.').pop();
  $('single').hidden=!['selectInput','selectOutput'].includes(kind);
  $('cycles').hidden=kind!=='cycleOutput';
  $('description').textContent={selectInput:'Press the key to restore the selected system microphone.',selectOutput:'Press the key to set the system output.',cycleOutput:'Press the key to switch to the next available output.',status:'Shows the current system input and output.'}[kind]||'';
  const compatible=devices.filter(d=>kind==='selectInput'?d.input:d.output);
  const chosen=settings.uid||'';
  $('device').replaceChildren(new Option('Choose a device',''));
  for(const d of compatible)$('device').add(new Option(d.name,d.uid));
  if(chosen&&!compatible.some(d=>d.uid===chosen))$('device').add(new Option('Saved device (offline)',chosen));
  $('device').value=chosen;
  $('choices').replaceChildren();
  const selected=settings.uids||[];
  for(const d of devices.filter(d=>d.output)){
    const label=document.createElement('label'),input=document.createElement('input');
    input.type='checkbox';input.checked=selected.includes(d.uid);input.dataset.uid=d.uid;
    label.append(input,document.createTextNode(d.name));$('choices').append(label);
  }
  for(const uid of selected.filter(uid=>!devices.some(d=>d.uid===uid))){
    const label=document.createElement('label'),input=document.createElement('input');
    input.type='checkbox';input.checked=true;input.dataset.uid=uid;
    label.append(input,document.createTextNode('Saved output (offline)'));$('choices').append(label);
  }
  $('message').textContent=payload.message||'';
}
function connectElgatoStreamDeckSocket(port,uuid,event,app,info){
  context=uuid;action=JSON.parse(info).action;socket=new WebSocket(`ws://127.0.0.1:${port}`);
  socket.addEventListener('open',()=>{socket.send(JSON.stringify({uuid,event}));socket.send(JSON.stringify({event:'getSettings',context}));send({refresh:true});});
  socket.addEventListener('message',({data})=>{try{const message=JSON.parse(data);if(message.event==='didReceiveSettings'){settings=message.payload?.settings||{};send({refresh:true});}if(message.event==='sendToPropertyInspector')render(message.payload||{});}catch(error){console.error('Audio inspector error',error);}});
}
$('device').addEventListener('change',()=>{settings.uid=$('device').value;send({settings:{uid:settings.uid}});});
$('choices').addEventListener('change',()=>{settings.uids=[...$('choices').querySelectorAll('input:checked')].map(e=>e.dataset.uid);send({settings:{uids:settings.uids}});});
$('refresh').addEventListener('click',()=>send({refresh:true}));

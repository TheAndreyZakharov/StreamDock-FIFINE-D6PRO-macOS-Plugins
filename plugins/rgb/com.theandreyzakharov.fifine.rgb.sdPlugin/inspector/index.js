'use strict';
const $=id=>document.getElementById(id);
let socket,context,action,settings={};
function send(settingsPatch){if(socket?.readyState===WebSocket.OPEN)socket.send(JSON.stringify({event:'sendToPlugin',action,context,payload:settingsPatch?{settings:settingsPatch}:{refresh:true}}));}
function connectElgatoStreamDeckSocket(port,uuid,event,app,info){
  context=uuid;action=JSON.parse(info).action;
  const kind=action.split('.').pop();
  $('colorField').hidden=!['preset','effect'].includes(kind);
  $('effectField').hidden=kind!=='effect';
  $('stepField').hidden=kind!=='brightness';
  socket=new WebSocket(`ws://127.0.0.1:${port}`);
  socket.addEventListener('open',()=>{socket.send(JSON.stringify({uuid,event}));socket.send(JSON.stringify({event:'getSettings',context}));send();});
  socket.addEventListener('message',({data})=>{try{
    const message=JSON.parse(data);
    if(message.event==='didReceiveSettings'){
      settings=message.payload?.settings||{};
      $('color').value=settings.color||'#00b4ff';
      $('effect').value=settings.effect||'rainbow';
      $('step').value=String(settings.step||25);
    }
    if(message.event==='sendToPropertyInspector')$('status').textContent=message.payload?.status||'';
  }catch(error){console.error('RGB inspector',error);}});
}
for(const field of ['color','effect','step'])$(field).addEventListener('change',()=>{settings[field]=field==='step'?Number($(field).value):$(field).value;send({[field]:settings[field]});});

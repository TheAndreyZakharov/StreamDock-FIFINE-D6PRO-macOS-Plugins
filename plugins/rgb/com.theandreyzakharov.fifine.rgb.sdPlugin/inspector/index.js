'use strict';
const $=id=>document.getElementById(id);
let socket,context,action,settings={};
function send(settingsPatch){if(socket?.readyState===WebSocket.OPEN)socket.send(JSON.stringify({event:'sendToPlugin',action,context,payload:settingsPatch?{settings:settingsPatch}:{refresh:true}}));}
function connectElgatoStreamDeckSocket(port,uuid,event,app,info){
  context=uuid;action=JSON.parse(info).action;
  const kind=action.split('.').pop();
  $('toggleField').hidden=kind!=='toggle';
  $('nameField').hidden=kind!=='preset';
  $('colorField').hidden=!['preset','effect'].includes(kind);
  $('effectField').hidden=!['preset','effect'].includes(kind);
  $('presetBrightnessField').hidden=kind!=='preset';
  $('speedField').hidden=!['preset','effect'].includes(kind);
  $('brightnessField').hidden=kind!=='brightness';
  socket=new WebSocket(`ws://127.0.0.1:${port}`);
  DeckUI.bind(socket, action, context);
  socket.addEventListener('open',()=>{socket.send(JSON.stringify({uuid,event}));socket.send(JSON.stringify({event:'getSettings',context}));send();});
  socket.addEventListener('message',({data})=>{try{
    const message=JSON.parse(data);
    if(message.event==='didReceiveSettings'){
      settings=message.payload?.settings||{};
      $('mode').value=settings.mode||'toggle';
      $('restore').checked=settings.restore!==false;
      $('name').value=settings.name||'COLOR';
      $('color').value=settings.color||'#00b4ff';
      $('effect').value=settings.effect||(kind==='preset'?'solid':'rainbow');
      $('brightness').value=String(settings.brightness??50);
      $('speed').value=String(settings.speed??50);
      $('brightnessMode').value=settings.brightnessMode||'cycle';
      $('step').value=String(settings.step||25);
      $('value').value=String(settings.value??50);
    }
    if(message.event==='sendToPropertyInspector')$('status').textContent=message.payload?.status||'';
  }catch(error){console.error('RGB inspector',error);}});
}
for(const field of ['mode','name','color','effect','brightness','speed','brightnessMode','step','value','restore'])$(field).addEventListener('change',()=>{
  settings[field]=field==='restore'?$(field).checked:['brightness','speed','step','value'].includes(field)?Number($(field).value):$(field).value;
  send({[field]:settings[field]});
});

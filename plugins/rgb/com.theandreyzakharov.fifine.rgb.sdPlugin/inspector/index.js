'use strict';
const $=id=>document.getElementById(id);
const sliders=['brightness','speed','value'];
let socket,kind,settings={},currentBrightness=50,note;
const localized=(en,ru)=>document.documentElement.lang==='ru'?ru:en;
function send(settingsPatch){socket?.send(settingsPatch?{settings:settingsPatch}:{refresh:true});}
function updateControls(){
  const ready=socket?.getStatus()==='ready';
  const effect=$('effect').value;
  const animated=effect!=='solid' && effect!=='off';
  const set=$('brightnessMode').value==='set';
  $('speed').disabled=!ready || !animated;
  $('brightness').disabled=!ready || effect==='off';
  $('value').disabled=!ready || !set;
  $('stepField').hidden=set;
  $('valueField').hidden=!set;
  for(const field of sliders)$(field+'Readout').value=$(field).value+'%';
  $('speedHint').textContent=animated?'':localized('Speed is only available for animated effects.','Скорость можно менять только у анимированных эффектов.');
  $('applyHint').textContent=kind==='brightness'?
    localized('Set value updates active lighting immediately. If the lighting is off, the slider only saves the value.','В режиме «Задать значение» ползунок меняет яркость включённой подсветки. Если она выключена, значение только сохраняется.'):
    ['preset','effect'].includes(kind)?
      localized('Sliders update this effect if it is already running. Otherwise, press this key to apply the saved settings.','Ползунки меняют параметры уже запущенного с этой клавиши эффекта. Иначе нажмите клавишу, чтобы применить сохранённые настройки.'):'';
  $('settingsNote').textContent=note==='applied'?
    localized('Applied to the active lighting.','Применено к включённой подсветке.'):
    note==='saved'?localized('Saved. Press this key to apply.','Сохранено. Нажмите клавишу, чтобы применить.'):'';
}
function connectElgatoStreamDeckSocket(port,uuid,event,app,info){
  const connection=DeckUI.connect(port,uuid,event,info);
  if(!connection)return;
  socket=connection;kind=connection.action.split('.').pop();settings={};currentBrightness=50;note=undefined;
  $('toggleField').hidden=kind!=='toggle';
  $('nameField').hidden=kind!=='preset';
  $('colorField').hidden=!['preset','effect'].includes(kind);
  $('effectField').hidden=!['preset','effect'].includes(kind);
  $('presetBrightnessField').hidden=!['preset','effect'].includes(kind);
  $('speedField').hidden=!['preset','effect'].includes(kind);
  $('brightnessField').hidden=kind!=='brightness';
  DeckUI.bind(connection);
  connection.addEventListener('open',()=>{if(socket===connection)send();});
  connection.addEventListener('settingsstate',()=>{if(socket===connection)updateControls();});
  connection.addEventListener('message',({data})=>{try{
    if (socket!==connection) return;
    const message=JSON.parse(data);
    if(message.event==='didReceiveSettings'){
      settings=message.payload?.settings||{};
      $('mode').value=settings.mode||'toggle';
      $('restore').checked=settings.restore!==false;
      $('name').value=settings.name||'COLOR';
      $('color').value=settings.color||'#00b4ff';
      $('effect').value=settings.effect||(kind==='preset'?'solid':'rainbow');
      $('brightness').value=String(settings.brightness??(kind==='effect'?currentBrightness:50));
      $('speed').value=String(settings.speed??50);
      $('brightnessMode').value=settings.brightnessMode||'cycle';
      $('step').value=String(settings.step||25);
      $('value').value=String(settings.value??50);
    }
    if(message.event==='sendToPropertyInspector'){
      const payload=message.payload||{};
      $('status').textContent=payload.status||'';
      if(Number.isFinite(payload.brightness)){
        currentBrightness=payload.brightness;
        if(kind==='effect' && settings.brightness==null && document.activeElement!==$('brightness'))
          $('brightness').value=String(currentBrightness);
      }
      if(typeof payload.settingsNote==='string')note=payload.settingsNote;
    }
    updateControls();
  }catch(error){console.error('RGB inspector',error);}});
  updateControls();
}
let language=document.documentElement.lang;
new MutationObserver(()=>{
  const next=document.documentElement.lang;
  if(next===language)return;
  language=next;
  updateControls();
}).observe(document.documentElement,{attributeFilter:['lang']});
for(const field of sliders)$(field).addEventListener('input',()=>{$(field+'Readout').value=$(field).value+'%';});
for(const field of ['mode','name','color','effect','brightness','speed','brightnessMode','step','value','restore'])$(field).addEventListener('change',()=>{
  if($(field).disabled || socket?.getStatus()!=='ready')return;
  settings[field]=field==='restore'?$(field).checked:['brightness','speed','step','value'].includes(field)?Number($(field).value):$(field).value;
  note=undefined;
  updateControls();
  send({[field]:settings[field]});
});

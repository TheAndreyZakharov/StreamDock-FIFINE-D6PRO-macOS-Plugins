'use strict';

const byId=id=>document.getElementById(id);
const LIMIT=24*1024*1024, CHUNK=32*1024;
byId('formats').textContent='GIF · PNG/APNG · JPG · WebP · HEIC · AVIF · TIFF · BMP';
let connection, job, current, settingsReady=false, photoStatus='', transferStatus='';
let statusTimer, previewTimer, previewRoute, pageActive=true;
const descriptions={
  waiting:['Connecting to this key…','Подключение к кнопке…'],
  unavailable:['Key unavailable. Select it again in Control Deck.','Кнопка недоступна. Выберите её снова в Control Deck.'],
  settings:['Control Deck did not return this key’s settings.','Control Deck не вернул настройки этой кнопки.'],
  empty:['No image is assigned.','Изображение не выбрано.'],
  missing:['The saved image is missing on this Mac. Choose it again.','На этом Mac нет сохранённого изображения. Выберите его снова.'],
  still:['Image set on this key.','Изображение установлено на кнопку.'],
  animated:['Animation is playing on this key.','Анимация воспроизводится на кнопке.'],
  sampled:['Animation is playing with fewer frames.','Анимация воспроизводится с меньшим числом кадров.'],
  paused:['Animation paused by Reduce Motion or high Mac temperature.','Анимация приостановлена из-за «Уменьшения движения» или высокой температуры Mac.'],
  poster:['First frame only. To update a saved GIF, choose it again.','Показан первый кадр. Сохранённый ранее GIF можно выбрать заново.'],
  sending:['Transferring image…','Передача изображения…'],
  loading:['Preparing key image…','Подготовка изображения для кнопки…'],
  loaded:['Image set.','Изображение установлено.'],
  cancelled:['Transfer cancelled.','Передача отменена.'],
  busy:['Another image is being prepared. Try again shortly.','Другое изображение ещё обрабатывается. Попробуйте чуть позже.'],
  size:['Choose one image or GIF up to 24 MiB.','Выберите одно изображение или GIF до 24 МиБ.'],
  motionLimit:['The animation is too large to play. Try a shorter or smaller GIF; the current image is unchanged.','Анимация слишком большая. Попробуйте более короткий GIF или меньший размер. Текущее изображение не изменилось.'],
  decode:['This file is not a supported image, or it is too large to decode.','Формат не поддерживается или изображение слишком большое.'],
  storage:['The local image library is full or inaccessible.','Локальная библиотека изображений заполнена или недоступна.'],
  expired:['The key changed. Choose the image again.','Кнопка изменилась. Выберите изображение снова.'],
  interrupted:['The transfer was interrupted. Try again.','Передача прервана. Попробуйте ещё раз.']
};

function render(){
  const ru=document.documentElement.lang==='ru';
  const text=code=>descriptions[code]?.[ru?1:0]||'';
  const route=connection?.getStatus();
  const ready=settingsReady&&!!current&&connection?.isOpen();
  const status=route==='closed'?'unavailable':!settingsReady&&route==='missing'?'settings':
        !current ? (photoStatus||'waiting') : current.status;
  for(const [id,code] of [['status',status],['uploadStatus',transferStatus]]){
    const element=byId(id), value=text(code);
    if(element.textContent!==value)element.textContent=value;
  }
  byId('imageFile').disabled=!ready||!!job;
  byId('picker').setAttribute('aria-disabled',String(!ready||!!job));
  byId('dropzone').setAttribute('aria-disabled',String(!ready||!!job));
  byId('placement').disabled=!ready||!!job;
  if(current?.placement&&document.activeElement!==byId('placement'))byId('placement').value=current.placement;
  byId('clear').disabled=!ready||!!job||!current?.canClear;
  if(byId('clear').disabled)byId('clearConfirm').hidden=true;
  byId('retryKey').hidden=!(connection?.isOpen() && (route==='missing'||photoStatus==='unavailable'));
  byId('uploadProgress').hidden=!job;
  byId('cancelUpload').hidden=!job||job.finishing;
  syncPreview();
}

function stopPreview(){
  const active=previewRoute;
  previewRoute=null;
  clearInterval(previewTimer);
  if(active?.isOpen())active.send({watchPreview:false});
}
function syncPreview(){
  const shown=document.querySelector('#deck-tabs [data-tab=General]')?.getAttribute('aria-pressed')==='true';
  const watch=pageActive&&document.visibilityState!=='hidden'&&shown&&settingsReady&&connection?.isOpen()&&
     ['animated','sampled','paused'].includes(current?.status);
  if(!watch){if(previewRoute)stopPreview();return;}
  if(previewRoute===connection)return;
  if(previewRoute)stopPreview();
  const active=connection;
  previewRoute=active;
  if(!active.send({watchPreview:true})){stopPreview();return;}
  // The native preview stops even if the host closes silently or suspends us.
  previewTimer=setInterval(()=>{
    if(previewRoute===active&&active.isOpen())active.send({watchPreview:true});
  },3500);
}
document.addEventListener('visibilitychange',syncPreview);
document.addEventListener('click',event=>{
  if(event.target.closest?.('#deck-tabs'))syncPreview();
});
window.addEventListener('pagehide',()=>{pageActive=false;stopPreview();});
window.addEventListener('pageshow',()=>{pageActive=true;syncPreview();});

function query(){
  clearTimeout(statusTimer);
  const active=connection;
  if(!active?.isOpen())return;
  photoStatus='';
  active.send({requestStatus:true,requestPreview:true});
  statusTimer=setTimeout(()=>{
    if(connection===active&&!current){photoStatus='unavailable';render();}
  },3000);
  render();
}

function connectElgatoStreamDeckSocket(port, uuid, event, app, info){
  stopPreview();
  stopTransfer(false);
  clearTimeout(statusTimer);
  current=null; settingsReady=false; photoStatus=''; transferStatus='';
  const img=byId('preview');
  img.hidden=true;img.removeAttribute('src');
  const next=DeckUI.connect(port,uuid,event,info);
  if(!next){connection=null;photoStatus='unavailable';render();return;}
  connection=next;
  DeckUI.bind(next);
  next.addEventListener('open',()=>{if(connection===next)query();});
  next.addEventListener('settingsstate',()=>{if(connection===next)render();});
  next.addEventListener('close',()=>{
    if(connection!==next)return;
    clearTimeout(statusTimer);stopTransfer(false);stopPreview();
    settingsReady=false;current=null;img.hidden=true;img.removeAttribute('src');render();
  });
  next.addEventListener('message',event=>{
    if(connection!==next)return;
    const packet=JSON.parse(event.data);
    if(packet.event==='didReceiveSettings'){settingsReady=true;render();return;}
    const payload=packet.payload;
    if(payload?.imageKey){current=payload.imageKey;clearTimeout(statusTimer);render();}
    if(payload?.imageUploadAck){
      const ack=payload.imageUploadAck;
      if(job?.route===next && ack.id===job.id && ack.request===job.pending?.number)
        job.pending.done(ack,ack.error);
    }
  });
  next.addEventListener('keypreview',event=>{
    if(connection!==next)return;
    const value=JSON.parse(event.data).payload?.keyPreview;
    if(typeof value==='string' && value.startsWith('data:image/png;base64,') && img.getAttribute('src')!==value)img.src=value;
  });
  render();
}
byId('preview').addEventListener('load',()=>{if(connection?.isOpen()&&byId('preview').hasAttribute('src'))byId('preview').hidden=false;});
byId('preview').addEventListener('error',()=>{byId('preview').hidden=true;});
let currentLocale=document.documentElement.lang;
new MutationObserver(()=>{
  if(currentLocale===document.documentElement.lang)return;
  currentLocale=document.documentElement.lang;render();
}).observe(document.documentElement,{attributes:true,attributeFilter:['lang']});

function makeID(){
  const bytes=crypto.getRandomValues(new Uint8Array(16));
  bytes[6]=(bytes[6]&15)|64;bytes[8]=(bytes[8]&63)|128;
  const hex=Array.from(bytes,b=>b.toString(16).padStart(2,'0')).join('');
  return [hex.slice(0,8),hex.slice(8,12),hex.slice(12,16),hex.slice(16,20),hex.slice(20)].join('-');
}
function exchange(owner,type,fields={}){
  return new Promise((resolve,reject)=>{
    if(owner.cancelled||owner.route!==connection)return reject(new Error('expired'));
    const number=++owner.number;
    const timer=setTimeout(()=>owner.pending?.done(null,'interrupted'),type==='finish'?30000:7500);
    owner.pending={number,done:(ack,error)=>{
      clearTimeout(timer);owner.pending=null;
      if(error)reject(new Error(error));else resolve(ack);
    }};
    if(!owner.route.send({imageUpload:{id:owner.id,request:number,type,...fields}}))
      owner.pending?.done(null,'interrupted');
  });
}
function stopTransfer(user){
  const active=job;
  if(!active)return;
  job=null;active.cancelled=true;
  active.pending?.done(null,'cancelled');
  if(active.route.isOpen())active.route.send({imageUpload:{id:active.id,request:++active.number,type:'cancel'}});
  if(user)transferStatus='cancelled';
  render();
}
function encodePart(blob){
  return new Promise((resolve,reject)=>{
    const reader=new FileReader();
    reader.onload=()=>resolve(String(reader.result).split(',',2)[1]);
    reader.onerror=()=>reject(new Error('interrupted'));
    reader.readAsDataURL(blob);
  });
}
async function upload(file){
  if(!settingsReady||!current||!connection?.isOpen()||job)return;
  if(!file||file.size<1||file.size>LIMIT){transferStatus='size';render();return;}
  const owner={id:makeID(),number:0,route:connection,pending:null,finishing:false,cancelled:false};
  job=owner;transferStatus='sending';
  byId('uploadProgress').value=0; render();
  // One acknowledged slice at a time. The inspector never asks for a file
  // path; even the original name is not sent to the plugin.
  try{
    const start=await exchange(owner,'begin',{size:file.size});
    if(start.offset!==0)throw new Error('interrupted');
    for(let offset=0;offset<file.size;){
      const next=Math.min(offset+CHUNK,file.size);
      const data=await encodePart(file.slice(offset,next));
      if(owner.cancelled||job!==owner)return;
      const ack=await exchange(owner,'chunk',{offset,data});
      if(ack.offset!==next)throw new Error('interrupted');
      offset=next;byId('uploadProgress').value=Math.floor(offset/file.size*100);
    }
    owner.finishing=true;transferStatus='loading';render();
    const done=await exchange(owner,'finish');
    if(!done.completed||done.offset!==file.size)throw new Error('interrupted');
    transferStatus='loaded';
  }catch(error){
    if(!owner.cancelled){
      owner.route.send({imageUpload:{id:owner.id,request:++owner.number,type:'cancel'}});
      transferStatus=Object.hasOwnProperty.call(descriptions,error.message)?error.message:'interrupted';
    }
  }finally{if(job===owner){job=null;render();}}
}

byId('retryKey').onclick=()=>{connection?.retrySettings();query();};
// The actual native input receives the click and keyboard activation. Keep
// it in the panel (not hidden followed by a synthetic input.click()) for CEF.
byId('imageFile').onchange=event=>{
  const input=event.target, file=input.files?.length===1?input.files[0]:null;
  input.value='';
  if(file)upload(file);
};
byId('placement').onchange=e=>{
  if(!settingsReady||!current||job)return;
  if(connection?.send({settings:{placement:e.target.value}}))current.placement=e.target.value;
  render();
};
byId('cancelUpload').onclick=()=>stopTransfer(true);
byId('clear').onclick=()=>{byId('clearConfirm').hidden=false;};
byId('cancelClear').onclick=()=>{byId('clearConfirm').hidden=true;};
byId('confirmClear').onclick=()=>{
  byId('clearConfirm').hidden=true;
  if(settingsReady && !job && current?.canClear){
    transferStatus='';connection?.send({clearImage:true});render();
  }
};

const zone=byId('dropzone');
for(const event of ['dragenter','dragover'])zone.addEventListener(event,e=>{
  e.preventDefault();
  if(Array.from(e.dataTransfer?.types||[]).includes('Files')&&zone.getAttribute('aria-disabled')==='false'){
    zone.classList.add('dragging');e.dataTransfer.dropEffect='copy';
  }
});
zone.addEventListener('dragleave',e=>{if(!zone.contains(e.relatedTarget))zone.classList.remove('dragging');});
zone.addEventListener('drop',e=>{
  e.preventDefault();zone.classList.remove('dragging');
  if(e.dataTransfer?.files?.length===1)upload(e.dataTransfer.files[0]);
  else if(zone.getAttribute('aria-disabled')==='false'){transferStatus='size';render();}
});
for(const event of ['dragover','drop'])document.addEventListener(event,e=>e.preventDefault());

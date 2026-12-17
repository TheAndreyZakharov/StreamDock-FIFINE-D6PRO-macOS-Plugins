'use strict';
const $ = id => document.getElementById(id);
let socket, context, action, settings = {};
function send(payload) {
  if (socket?.readyState !== WebSocket.OPEN) return false;
  socket.send(JSON.stringify({event:'sendToPlugin',action,context,payload}));
  return true;
}
function renderGrid(positions, duplicate, ready, unpositioned=0) {
  $('grid').replaceChildren();
  const cells=Array(15).fill(0), missing=[], repeated=[];
  for(const position of positions)
    if(Number.isInteger(position) && position>=0 && position<15) cells[position]++;
  cells.forEach((count,index)=>{
    const cell=document.createElement('span');
    cell.textContent=String(index+1);
    if(count>1) {
      repeated.push(index+1);
      cell.classList.add('duplicate');
      cell.textContent+=' ×'+count;
    } else if(count===1) cell.classList.add('present');
    else missing.push(index+1);
    $('grid').append(cell);
  });
  const details=[(15-missing.length)+' / 15 positions'];
  if(missing.length) details.push('Missing: '+missing.join(', '));
  if(repeated.length) details.push('Duplicate: '+repeated.join(', '));
  else if(duplicate) details.push('Duplicate detected');
  if(unpositioned) details.push('Unpositioned: '+unpositioned);
  if(ready!==false && !unpositioned && !missing.length && !repeated.length && !duplicate) details.push('Ready');
  $('connection').textContent=details.join(' · ');
}
function render(payload) {
  if(payload.error){$('status').textContent=payload.error;return;}
  $('positionText').textContent='Playlist: '+payload.index+' / '+payload.items;
  $('next').disabled=$('previous').disabled=payload.items<2;
  $('remove').disabled=!payload.items;
  playlistFull=payload.items>=32;
  $('append').disabled=!!activeUpload||playlistFull;
  if (Number.isInteger(payload.column) && Number.isInteger(payload.row))
    $('current').textContent=`Tile position: row ${payload.row+1}, column ${payload.column+1}`;
  else $('current').textContent='Tile position unavailable: choose row and column below.';
  renderGrid(payload.positions || [], payload.duplicate, payload.ready, payload.unpositioned);
  $('mediaName').textContent=payload.mediaName ? `${payload.mediaDisplayName || payload.mediaName} · ${payload.width} × ${payload.height}${payload.isVideo ? ` · ${payload.duration.toFixed(1)} s video` : ` · ${payload.frameCount} frame(s)`}` : 'No media selected; test pattern is shown.';
  if (payload.preview) $('preview').src=payload.preview;
  for (const name of ['fit','zoom','offsetX','offsetY','gap','speed','slideshow','fps','press']) {
    if (payload[name] !== undefined && document.activeElement !== $(name)) $(name).value=String(payload[name]);
  }
  if(typeof payload.waitForAll==='boolean') $('waitForAll').checked=payload.waitForAll;
  if(Number.isFinite(payload.sendSpanMs)) $('transport').textContent=
    'Completed batches: '+payload.sentGroups+' · Replaced before send: '+payload.droppedGroups+
    ' · Last host send span: '+payload.sendSpanMs.toFixed(1)+' ms';
  $('status').textContent=!payload.playing?'Paused':payload.motionSuppressed?'Motion disabled by macOS':
    payload.heldForTiles?'Waiting for 15 unique positions':'Playing';
}
function connectElgatoStreamDeckSocket(port, uuid, event, app, info) {
  if(activeUpload)stopUpload(true);
  if(socket?.readyState===WebSocket.OPEN)socket.close();
  context=uuid;
  action=JSON.parse(info).action;
  socket=new WebSocket(`ws://127.0.0.1:${port}`);
  DeckUI.bind(socket, action, context);
  socket.addEventListener('open',()=>{
    socket.send(JSON.stringify({uuid,event}));
    socket.send(JSON.stringify({event:'getSettings',context}));
    send({refresh:true});
  });
  const connectedSocket=socket;
  socket.addEventListener('close',()=>{if(socket===connectedSocket)stopUpload(false);});
  socket.addEventListener('message',({data})=>{
    try {
      if(socket!==connectedSocket)return;
      const message=JSON.parse(data);
      if (message.event==='didReceiveSettings') {
        settings=message.payload?.settings || {};
        $('canvasId').value=settings.canvasId || 'default';
        $('column').value=settings.manualColumn ?? '';
        $('row').value=settings.manualRow ?? '';
        $('showTitle').checked=settings.appearance?.showTitle!==false;
        $('showTitle').disabled=false;
      }
      if (message.event==='sendToPropertyInspector'){
        if(message.payload?.uploadAck) receiveUploadAck(message.payload.uploadAck);
        else render(message.payload || {});
      }
    } catch(error) {console.error('Media Canvas inspector error',error);}
  });
}
$('canvasId').addEventListener('change',()=>{settings.canvasId=$('canvasId').value.trim() || 'default';send({settings:{canvasId:settings.canvasId}});});
for (const name of ['column','row']) $(name).addEventListener('change',()=>{
  const key=name==='column'?'manualColumn':'manualRow';
  settings[key]=$(name).value===''?null:Number($(name).value);
  send({settings:{[key]:settings[key]}});
});
for (const name of ['fit','zoom','offsetX','offsetY','gap','speed','slideshow','fps','press']) $(name).addEventListener('change',()=>{
  send({canvasSettings:{[name]:['fit','press'].includes(name)?$(name).value:Number($(name).value)}});
});
$('showTitle').onchange=()=>{
  const showTitle=$('showTitle').checked;
  settings.appearance={...settings.appearance,showTitle};
  send({settings:{appearance:settings.appearance}});
};
$('waitForAll').onchange=()=>send({canvasSettings:{waitForAll:$('waitForAll').checked}});
$('append').onclick=()=>openLocalFile('append');
$('previous').onclick=()=>send({advance:-1});
$('next').onclick=()=>send({advance:1});
$('choose').addEventListener('click',()=>openLocalFile('replace'));
$('remove').addEventListener('click',()=>{if (confirm('Remove the stored media from this canvas?')) send({remove:true});});
for (const name of ['play','pause','restart']) $(name).addEventListener('click',()=>send({[name]:true}));


// Chromium and WebKit provide an opaque File, not a trusted filesystem path.
const chunkBytes=32*1024;
const imageExtensions=new Set(['png','jpg','jpeg','gif','tif','tiff','heic','heif','webp']);
const videoExtensions=new Set(['mp4','mov','m4v']);
let activeUpload=null, browseMode='replace', playlistFull=false;
const uploadStrings={
  'Drag one file at a time.':'Перетащите один файл.',
  'Unsupported file or size':'Неподдерживаемый формат или размер файла',
  'The playlist is full':'Плейлист заполнен',
  'File transfer interrupted. Try again.':'Передача файла прервана. Попробуйте ещё раз.',
  'Another file is being loaded':'Другой файл уже загружается',
  'This upload is no longer active':'Эта передача файла больше не активна',
  'Could not load this image, GIF, or video':'Не удалось загрузить это изображение, GIF или видео',
  'File loaded':'Файл загружен',
  'Transfer cancelled':'Передача отменена'
};
function uploadMessage(text){
  $('uploadMessage').textContent=document.documentElement.lang==='ru'?(uploadStrings[text]||text):text;
}
function makeID(){
  const bytes=crypto.getRandomValues(new Uint8Array(16));
  const hex=Array.from(bytes, n=>n.toString(16).padStart(2,'0')).join('');
  return [hex.slice(0,8),hex.slice(8,12),hex.slice(12,16),hex.slice(16,20),hex.slice(20)].join('-');
}
function uploadControls(busy){
  $('dropzone').setAttribute('aria-busy',String(busy));
  $('choose').disabled=busy;
  $('append').disabled=busy||playlistFull;
  $('dropMode').disabled=busy;
  $('cancelUpload').hidden=!busy;
  $('uploadProgress').hidden=!busy;
}
function requestUpload(job,type,fields={}){
  return new Promise((resolve,reject)=>{
    if(job.cancelled){ reject(new Error('Transfer cancelled'));return; }
    const request=++job.request;
    const timer=setTimeout(()=>{
      job.pending=null;
      reject(new Error('File transfer interrupted. Try again.'));
    },type==='finish'?120000:20000);
    job.pending={request,done:(value,error)=>{
      clearTimeout(timer);
      job.pending=null;
      if(error) reject(new Error(error)); else resolve(value);
    }};
    try {
      if(!send({mediaUpload:{id:job.id,request,type,...fields}}))
        job.pending.done(null,'File transfer interrupted. Try again.');
    } catch { job.pending.done(null,'File transfer interrupted. Try again.'); }
  });
}
function receiveUploadAck(ack){
  const job=activeUpload;
  if(job && ack.id===job.id && ack.request===job.pending?.request)
    job.pending.done(ack,ack.error);
}
function stopUpload(user){
  const job=activeUpload;
  if(!job)return;
  job.cancelled=true;
  job.pending?.done(null,user?'Transfer cancelled':'File transfer interrupted. Try again.');
  if(user){
    try { send({mediaUpload:{id:job.id,request:++job.request,type:'cancel'}}); } catch {}
    uploadMessage('Transfer cancelled');
  } else uploadMessage('File transfer interrupted. Try again.');
  activeUpload=null;
  uploadControls(false);
}
function encodeSlice(blob){
  return new Promise((resolve,reject)=>{
    const reader=new FileReader();
    reader.onload=()=>{
      const result=String(reader.result), comma=result.indexOf(',');
      if(comma<0){ reject(new Error('File transfer interrupted. Try again.'));return; }
      resolve(result.slice(comma+1));
    };
    reader.onerror=()=>reject(new Error('File transfer interrupted. Try again.'));
    reader.readAsDataURL(blob);
  });
}
async function uploadFile(file,mode){
  if(activeUpload)return;
  const ext=file.name.split('.').pop().toLowerCase(), video=videoExtensions.has(ext);
  if(!file.name.includes('.')||(!video&&!imageExtensions.has(ext))||
     file.size<=0||file.size>(video?500000000:50000000)){
    uploadMessage('Unsupported file or size');return;
  }
  if(mode==='append'&&playlistFull){uploadMessage('The playlist is full');return;}
  const job={id:makeID(),request:0,cancelled:false,pending:null};
  activeUpload=job;
  $('uploadProgress').value=0;
  uploadMessage(file.name);
  uploadControls(true);
  try{
    const first=await requestUpload(job,'begin',{name:file.name,size:file.size,mode});
    if(first.offset!==0)throw new Error('File transfer interrupted. Try again.');
    for(let offset=0; offset<file.size;){
      const next=Math.min(file.size,offset+chunkBytes);
      const data=await encodeSlice(file.slice(offset,next));
      const ack=await requestUpload(job,'chunk',{offset,data});
      if(ack.offset!==next)throw new Error('File transfer interrupted. Try again.');
      offset=next;
      $('uploadProgress').value=Math.floor(offset/file.size*100);
    }
    // Once the exact file is sent, committing the decoded media is atomic from the UI's point of view.
    $('cancelUpload').hidden=true;
    const last=await requestUpload(job,'finish');
    if(!last.completed || last.offset!==file.size)throw new Error('File transfer interrupted. Try again.');
    uploadMessage('File loaded');
  }catch(error){
    if(!job.cancelled){
      try {send({mediaUpload:{id:job.id,request:++job.request,type:'cancel'}});} catch {}
      uploadMessage(error.message);
    }
  }finally{
    if(activeUpload===job){activeUpload=null;uploadControls(false);}
  }
}
function openLocalFile(mode){
  if(activeUpload)return;
  browseMode=mode;
  const input=$('mediaFile');
  input.value='';
  input.click();
}
$('mediaFile').addEventListener('change',()=>{
  const files=$('mediaFile').files;
  if(files?.length===1)uploadFile(files[0],browseMode);
});
$('cancelUpload').addEventListener('click',()=>stopUpload(true));
const dropZone=$('dropzone');
function includesFiles(event){return Array.from(event.dataTransfer?.types||[]).includes('Files');}
for(const name of ['dragenter','dragover'])dropZone.addEventListener(name,event=>{
  event.preventDefault();
  if(includesFiles(event)&&!activeUpload){
    dropZone.classList.add('dragging');
    event.dataTransfer.dropEffect='copy';
  }
});
dropZone.addEventListener('dragleave',event=>{
  if(!dropZone.contains(event.relatedTarget))dropZone.classList.remove('dragging');
});
dropZone.addEventListener('drop',event=>{
  event.preventDefault();
  dropZone.classList.remove('dragging');
  const files=event.dataTransfer?.files;
  if(files?.length!==1){uploadMessage('Drag one file at a time.');return;}
  const file=files[0]; // Read the protected drag data synchronously, before any await.
  uploadFile(file,$('dropMode').value||'replace');
});
// Qt's default drop action may navigate away from the inspector.
for(const type of ['dragover','drop'])document.addEventListener(type,event=>event.preventDefault());

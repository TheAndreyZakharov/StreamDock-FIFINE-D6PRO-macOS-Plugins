'use strict';
const $ = id => document.getElementById(id);
let socket, context, action, settings = {};
function send(payload) {
  if (socket?.readyState === WebSocket.OPEN) socket.send(JSON.stringify({event:'sendToPlugin',action,context,payload}));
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
  $('append').disabled=payload.items>=32;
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
  $('status').textContent=payload.importError || (!payload.playing?'Paused':payload.motionSuppressed?'Motion disabled by macOS':
    payload.heldForTiles?'Waiting for 15 unique positions':'Playing');
}
function connectElgatoStreamDeckSocket(port, uuid, event, app, info) {
  context=uuid;
  action=JSON.parse(info).action;
  socket=new WebSocket(`ws://127.0.0.1:${port}`);
  DeckUI.bind(socket, action, context);
  socket.addEventListener('open',()=>{
    socket.send(JSON.stringify({uuid,event}));
    socket.send(JSON.stringify({event:'getSettings',context}));
    send({refresh:true});
  });
  socket.addEventListener('message',({data})=>{
    try {
      const message=JSON.parse(data);
      if (message.event==='didReceiveSettings') {
        settings=message.payload?.settings || {};
        $('canvasId').value=settings.canvasId || 'default';
        $('column').value=settings.manualColumn ?? '';
        $('row').value=settings.manualRow ?? '';
      }
      if (message.event==='sendToPropertyInspector') render(message.payload || {});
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
$('waitForAll').onchange=()=>send({canvasSettings:{waitForAll:$('waitForAll').checked}});
$('append').onclick=()=>send({append:true});
$('previous').onclick=()=>send({advance:-1});
$('next').onclick=()=>send({advance:1});
$('choose').addEventListener('click',()=>send({choose:true}));
$('remove').addEventListener('click',()=>{if (confirm('Remove the stored media from this canvas?')) send({remove:true});});
for (const name of ['play','pause','restart']) $(name).addEventListener('click',()=>send({[name]:true}));

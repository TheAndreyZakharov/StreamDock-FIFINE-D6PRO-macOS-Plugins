'use strict';
const $=id=>document.getElementById(id);
let socket,action,settings={},ready=false,lastStatus;
const layout=$('layout'), windowChoice=$('window'), keyLanguage=$('countdownLanguage');
for(const [label,value] of [['Auto','auto'],['Русский','ru'],['English','en']])keyLanguage.add(new Option(label,value));
const isCountdown=()=>action?.endsWith('.countdown')===true;
const ru=()=>document.documentElement.lang==='ru';
function send(payload){return socket?.send(payload);}
function controls(){
  const countdown=isCountdown(), row=$('layoutRow'), anchor=countdown?$('status'):$('windowRow');
  if(row.nextElementSibling!==anchor)anchor.before(row);
  row.hidden=!(countdown||action?.endsWith('.dual'));
  $('windowRow').hidden=!action?.endsWith('.single');
  $('countdownLanguageRow').hidden=!countdown;
  layout.disabled=windowChoice.disabled=keyLanguage.disabled=!ready;
  layout.value=[...layout.options].some(option=>option.value===settings.layout)?settings.layout:'rings';
  windowChoice.value=settings.window||'short';
  keyLanguage.value=[...keyLanguage.options].some(o=>o.value===settings.countdownLanguage)?settings.countdownLanguage:'auto';
  $('usagePressHelp').hidden=countdown;
  $('countdownPressHelp').hidden=!countdown;
}
function render(){
  if(isCountdown()){
    $('countdownLanguageLabel').textContent=ru()?'Подписи на кнопке':'Key labels';
    keyLanguage.options[0].text=ru()?'Авто':'Auto';
    const clocks=lastStatus?.resetCountdown;
    const short=ru()?'5ч':'5h', long=ru()?'7д':'7d';
    $('countdownPressHelp').textContent=ru()
      ? 'Оба отсчёта всегда видны. Короткое нажатие выделяет даты сброса, удержание от 0,7 с обновляет данные.'
      : 'Both countdowns stay visible. Tap to emphasize the reset dates; hold for 0.7 seconds to refresh.';
    $('values').textContent=clocks?`${short}: ${clocks.shortReset??'—'} · ${long}: ${clocks.longReset??'—'}`:'';
    if(lastStatus){
      $('status').textContent=clocks?.stale?(ru()?'Устаревшие данные':'Stale snapshot')
        :clocks?.shortReset||clocks?.longReset?(ru()?'Время сброса по часам Mac':'Reset times in Mac local time')
        :(lastStatus.status||'Unavailable');
    }
  }else if(lastStatus){
    const format=(duration,remaining)=>`${duration==null?'?':duration+'m'}: ${remaining==null?'N/A':remaining+'% remaining'}`;
    $('status').textContent=lastStatus.status||'Unavailable';
    $('values').textContent=`${format(lastStatus.shortDuration,lastStatus.shortRemaining)} · ${format(lastStatus.longDuration,lastStatus.longRemaining)}`;
  }
  if(lastStatus){
    $('updated').textContent=lastStatus.updatedAt?`Last update: ${new Date(lastStatus.updatedAt*1000).toLocaleTimeString()}`:'No usage snapshot yet';
    $('executable').textContent=lastStatus.executable||'Codex CLI not found';
  }
}
function connectElgatoStreamDeckSocket(port,uuid,event,app,info){
  const connection=DeckUI.connect(port,uuid,event,info);
  if(!connection)return;
  socket=connection;action=connection.action;settings={};ready=false;lastStatus=null;
  $('status').textContent=ru()?'Подключение…':'Connecting…';
  $('values').textContent='';$('updated').textContent='';
  DeckUI.bind(connection);
  controls();render();
  connection.addEventListener('open',()=>{if(socket===connection)send({refresh:true});});
  connection.addEventListener('close',()=>{
    if(socket!==connection)return;
    ready=false;controls();
    if(isCountdown()){
      lastStatus=null;
      $('status').textContent=ru()?'Кнопка отключена':'Key disconnected';
      $('values').textContent=$('updated').textContent='';
    }
  });
  connection.addEventListener('message',({data})=>{
    if(socket!==connection)return;
    try{
      const message=JSON.parse(data);
      if(message.event==='didReceiveSettings'){
        settings=message.payload?.settings||{};ready=true;controls();send({refresh:true});
      }
      if(message.event==='sendToPropertyInspector'){lastStatus=message.payload||{};render();}
    }catch(error){console.error('AI Usage inspector error',error);}
  });
}
let renderedLocale=document.documentElement.lang;
new MutationObserver(()=>{
  if(renderedLocale===document.documentElement.lang)return;
  renderedLocale=document.documentElement.lang;
  if(isCountdown())render();
}).observe(document.documentElement,{attributes:true,attributeFilter:['lang']});
layout.onchange=()=>{
  if(!ready||layout.disabled||$('layoutRow').hidden||
     ![...layout.options].some(option=>option.value===layout.value))return;
  if(send({settings:{layout:layout.value}}))settings.layout=layout.value;
};
windowChoice.onchange=()=>{
  if(!ready||windowChoice.disabled||$('windowRow').hidden)return;
  if(send({settings:{window:windowChoice.value}}))settings.window=windowChoice.value;
};
keyLanguage.onchange=()=>{
  if(!ready||!isCountdown()||keyLanguage.disabled||!['auto','ru','en'].includes(keyLanguage.value))return;
  if(send({settings:{countdownLanguage:keyLanguage.value}}))settings.countdownLanguage=keyLanguage.value;
};
$('refresh').addEventListener('click',()=>send({refresh:true}));
$('chooseExecutable').addEventListener('click',()=>send({chooseExecutable:true}));

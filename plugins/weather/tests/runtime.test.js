'use strict';
const assert=require('node:assert/strict');
const fs=require('node:fs');
const vm=require('node:vm');
const directory=__dirname+'/../com.theandreyzakharov.fifine.weather.sdPlugin/plugin/';
const model=require(directory+'model.js');
let clock=1_700_000_000_000, requests=[], offline=false, rejectExpanded=false, timer;
const disk=new Map(), frames=[];
function load() {
  const messages=[];
  class Socket {
    static OPEN=1;
    readyState=1;
    bufferedAmount=0;
    listeners={};
    addEventListener(event,fn){this.listeners[event]=fn;}
    send(data){messages.push(JSON.parse(data));}
  }
  let socket;
  const sockets=class extends Socket { constructor(){super();socket=this;} };
  const context=vm.createContext({
    WeatherModel:model,WeatherRenderer:{render:(_,state)=>frames.push(state.snapshot?.current?.temperature_2m)},
    WebSocket:sockets,Date:{now:()=>clock},AbortController,URLSearchParams,setTimeout,clearTimeout,
    setInterval:(callback, delay)=>{if(delay===1500)timer=callback;return Symbol('interval');},
    clearInterval:()=>{},
    localStorage:{getItem:k=>disk.get(k),setItem:(k,v)=>disk.set(k,v)},
    document:{createElement:()=>({getContext:()=>({}),toDataURL:()=>''})},
    fetch:async url=>{
      requests.push(url);
      if(offline)throw new Error('offline');
      const query=new URL(url).searchParams;
      if(rejectExpanded && query.get('current')?.includes('uv_index')) {
        return {ok:false,status:400,json:async()=>({reason:'Optional field unavailable'})};
      }
      const value=requests.length;
      return {ok:true,json:async()=>url.includes('air-quality-api')?
        {hourly:{time:['2026-01-01T01:00'],us_aqi:[49]}}:
        {current:{temperature_2m:value},daily:{time:['2026-01-01']}}};
    }
  });
  vm.runInContext(fs.readFileSync(directory+'index.js','utf8'),context);
  return {handle:context.handle,state:key=>vm.runInContext('instances',context).get(key), messages,
    connect:()=>{
      context.connectElgatoStreamDeckSocket(1234,'weather-test','registerPlugin');
      socket.listeners.open();
      return { event: message=>socket.listeners.message({data:JSON.stringify(message)}) };
    }};

}
const done=()=>new Promise(resolve=>setImmediate(resolve));
const city={city:'Лондон',latitude:51,longitude:0};
function event(context,settings=city,type='willAppear',action='current'){
  return {action:'com.theandreyzakharov.fifine.weather.'+action,event:type,context,payload:{settings}};
}
(async()=>{
  let app=load();
  app.handle(event('a'));app.handle(event('b'));
  await done();
  assert.equal(requests.length,1);
  clock+=16*60*1000;timer();await done();
  for(const id of ['a','b'])assert.equal(app.state(id).snapshot.current.temperature_2m,2);
  app.handle(event('b',{...city,latitude:52},'didReceiveSettings'));
  assert.equal(app.state('b').snapshot,null);
  await done();assert.equal(app.state('b').snapshot.current.temperature_2m,3);
  app.handle(event('b',{...city,metric:'usAQI'},'willAppear','metric'));
  await done();
  assert.equal(requests.filter(u=>u.includes('air-quality-api')).length,1);
  assert.equal(model.metric(app.state('b').snapshot,'usAQI',{}).value,'49');
  offline=true;clock+=16*60*1000;app=load();
  app.handle(event('c'));await done();
  assert.equal(app.state('c').status,'STALE');
  assert.equal(app.state('c').snapshot.current.temperature_2m,2);
  app.handle(event('c',{latitude:null,longitude:null},'didReceiveSettings'));assert.equal(app.state('c').snapshot,null);
  app.handle(event('c',{},'willDisappear'));assert.equal(app.state('c'),undefined);
  offline=false;rejectExpanded=true;
  app=load();
  const host=app.connect();
  assert.deepEqual(app.messages[0],{uuid:'weather-test',event:'registerPlugin'});
  const count=requests.length;
  host.event(event('host',{city:'Berlin',latitude:'52.52',longitude:'13.41'}));
  await done();
  assert.equal(requests.length,count+2);
  assert.equal(new URL(requests.at(-1)).searchParams.get('forecast_days'),'7');
  assert.equal(new URL(requests.at(-1)).searchParams.get('hourly'),null);
  assert.equal(app.state('host').settings.latitude,52.52);
  assert.equal(app.state('host').status,'');
  assert.ok(app.messages.some(m=>m.event==='setImage' && m.context==='host'));
  assert.ok(app.messages.some(m=>m.payload?.weatherStatus==='Weather updated.'));
  host.event(event('host',{unit:'fahrenheit'},'didReceiveSettings'));
  assert.equal(app.state('host').settings.latitude,52.52);
  assert.equal(app.state('host').settings.unit,'fahrenheit');
  assert.equal(app.state('host').snapshot.current.temperature_2m,count+2);
  host.event(event('host',{},'willDisappear'));
  host.event(event('decoration-off',{...city,appearance:{showDecoration:false,motion:'experimental60'},carouselInterval:3},
    'willAppear','carousel'));
  await done();
  const carousel=app.state('decoration-off');
  assert.equal(carousel.carouselIndex,0);
  const refreshed=carousel.snapshot.current.temperature_2m;
  clock+=16*60*1000;timer();await done();
  assert.equal(carousel.carouselIndex,1,'switching decoration off must not stop the carousel timer');
  assert.ok(carousel.snapshot.current.temperature_2m>refreshed,'decoration must not block weather refresh');
  console.log('weather: websocket registration, rendered image, API fallback and partial host settings OK');
  console.log('weather: shared refresh, location change, AQI opt-in, restart/offline cache and removal OK');
  console.log('weather: data refresh and carousel timers continue with decoration disabled');
})().catch(e=>{console.error(e);process.exitCode=1;});

'use strict';
const assert=require('node:assert/strict');
const fs=require('node:fs');
const vm=require('node:vm');
const directory=__dirname+'/../com.theandreyzakharov.fifine.weather.sdPlugin/plugin/';
const model=require(directory+'model.js');
let clock=1_700_000_000_000, requests=[], offline=false, timer;
const disk=new Map(), frames=[];
function load() {
  const sockets={OPEN:1};
  const context=vm.createContext({
    WeatherModel:model,WeatherRenderer:{render:(_,state)=>frames.push(state.snapshot?.current?.temperature_2m)},
    WebSocket:sockets,Date:{now:()=>clock},AbortController,URLSearchParams,setTimeout,clearTimeout,
    setInterval: callback=>{timer=callback;},
    localStorage:{getItem:k=>disk.get(k),setItem:(k,v)=>disk.set(k,v)},
    document:{createElement:()=>({getContext:()=>({}),toDataURL:()=>''})},
    fetch:async url=>{
      requests.push(url);
      if(offline)throw new Error('offline');
      const value=requests.length;
      return {ok:true,json:async()=>url.includes('air-quality-api')?
        {hourly:{time:['2026-01-01T01:00'],us_aqi:[49]}}:
        {current:{temperature_2m:value},daily:{time:['2026-01-01']}}};
    }
  });
  vm.runInContext(fs.readFileSync(directory+'index.js','utf8'),context);
  return {handle:context.handle,state:key=>vm.runInContext('instances',context).get(key)};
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
  app.handle(event('c',{},'didReceiveSettings'));assert.equal(app.state('c').snapshot,null);
  app.handle(event('c',{},'willDisappear'));assert.equal(app.state('c'),undefined);
  console.log('weather: shared refresh, location change, AQI opt-in, restart/offline cache and removal OK');
})().catch(e=>{console.error(e);process.exitCode=1;});

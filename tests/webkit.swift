import AppKit
import Foundation
import WebKit

// Exercise the bundled files in WebKit, replacing only the host transport.
// No network, account or physical device is needed here.
@main struct InspectorTests {
    @MainActor static func main() async throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let fm = FileManager.default
        let root = URL(fileURLWithPath: fm.currentDirectoryPath).appendingPathComponent("plugins")
        var total = 0
        for plugin in try fm.contentsOfDirectory(atPath: root.path).sorted() {
            let dir = root.appendingPathComponent(plugin)
            guard let name = try? fm.contentsOfDirectory(atPath: dir.path).first(where: { $0.hasSuffix(".sdPlugin") }) else { continue }
            let bundle = dir.appendingPathComponent(name)
            let data = try Data(contentsOf: bundle.appendingPathComponent("manifest.json"))
            let manifest = try JSONSerialization.jsonObject(with: data) as! [String: Any]
            for action in manifest["Actions"] as! [[String:Any]] {
                let id = action["UUID"] as! String
                let file = bundle.appendingPathComponent(action["PropertyInspectorPath"] as! String)
                try await check(file, action: id, isPlugin: false)
                if plugin == "weather" {
                    try await check(bundle.appendingPathComponent("plugin/index.html"), action:id, isPlugin:true)
                }
                total += 1
            }
            print("WebKit \(plugin) OK")
        }
        precondition(total == 43)
        print("43 per-key title inspectors (English and Russian) and 5 weather actions OK")
    }

    @MainActor static func check(_ file:URL, action:String, isPlugin:Bool) async throws {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        let transport = """
        window.events=[];window.errors=[];
        window.addEventListener('error',e=>errors.push(e.message));
        window.fetch=()=>Promise.reject(new Error('Unexpected HTTP'));
        window.WebSocket=class extends EventTarget {
          static OPEN=1;
          constructor(){super();window.ws=this;this.readyState=1;}
          send(s){window.events.push(JSON.parse(s));}
        };
        """
        config.userContentController.addUserScript(WKUserScript(source:transport,injectionTime:.atDocumentStart,forMainFrameOnly:true))
        let view = WKWebView(frame:NSRect(x:0,y:0,width:340,height:720),configuration:config)
        view.loadFileURL(file, allowingReadAccessTo:file.deletingLastPathComponent())
        for _ in 0..<250 {
            try await Task.sleep(nanoseconds:20_000_000)
            if !view.isLoading, view.url != nil { break }
        }
        let script = """
        (() => {
          const action='\(action)',context='test',plugin=\(isPlugin ? "true" : "false");
          const inbound=(event,payload)=>ws.dispatchEvent(new MessageEvent('message',{
            data:JSON.stringify({event,context,action,payload})}));
          connectElgatoStreamDeckSocket(1234,context,'register', '{}', JSON.stringify({action}));
          ws.dispatchEvent(new Event('open'));
          if(!events.some(m=>m.event==='register'))return 'registration failed';
          if(plugin){
            inbound('willAppear',{settings:{}});
            inbound('sendToPlugin',{requestPreview:true});
            if(!events.some(m=>m.payload?.keyPreview?.startsWith('data:image/png;base64,')))return 'missing weather preview';
            const images=()=>events.filter(m=>m.event==='setImage').map(m=>m.payload.image);
            const before=images().at(-1);
            const key=instances.get(context);
            key.due=-10000; nextTick=0; lastTick=1000;
            const nativeClock=performance.now.bind(performance);
            Object.defineProperty(performance,'now',{value:()=>1100,configurable:true});
            clock();
            if(!reduced?.matches && before===images().at(-1))return 'weather motion absent';
            const corners=ctx.getImageData(0,0,1,1).data;
            if(corners[0] || corners[1] || corners[2])return 'not black';
            inbound('didReceiveSettings',{settings:{appearance:{motion:'fluid',accent:'#ff0000'}}});
            if(!reduced?.matches && refreshHz!==15)return 'smooth weather mode not active';
            const pixels=ctx.getImageData(0,0,126,70).data;
            let red=0;
            for(let n=0;n<pixels.length;n+=4)if(pixels[n]>150 && pixels[n+1]<30 && pixels[n+2]<30)red++;
            if(red<100)return 'weather glyph ignores accent';
            for(const [mode,hz] of [['adaptive30',30],['experimental60',60]]){
              inbound('didReceiveSettings',{settings:{appearance:{motion:mode}}});
              if(!reduced?.matches && refreshHz!==hz)return 'wrong weather timer '+mode;
            }
            ws.bufferedAmount=1024*1024; key.due=0; nextTick=0;
            const n=images().length; clock();
            if(images().length!==n)return 'ignores backpressure';
            ws.bufferedAmount=0;
            inbound('didReceiveSettings',{settings:{appearance:{motion:'off'}}});
            if(animation!=null)return 'disabled animation still polling';
            inbound('willDisappear',{});
            const count=images().length;
            clock();
            if(images().length!==count || instances.size || animation!=null)return 'animation survived hidden key';
            const old=ws;
            connectElgatoStreamDeckSocket(1234,context,'register','{}',JSON.stringify({action}));
            ws.dispatchEvent(new Event('open'));
            inbound('willAppear',{settings:{appearance:{motion:'off'}}});
            old.dispatchEvent(new Event('close'));
            old.dispatchEvent(new MessageEvent('message',{data:JSON.stringify({event:'willDisappear',context,action})}));
            if(!instances.has(context))return 'stale socket erased new key';
            inbound('willDisappear',{});
            Object.defineProperty(performance,'now',{value:nativeClock,configurable:true});
          } else {
            inbound('didReceiveSettings',{settings:{}});
            if(!events.some(m=>m.event==='getSettings'))return 'no settings request';
            if(action.includes('.battery.')){
              const single=action.endsWith('.device');
              const menu=document.getElementById('device');
              const checks=()=>[...document.querySelectorAll('#devices input[type=checkbox]')];
              const summary=()=>document.getElementById('status').textContent;
              const saved=()=>events.filter(m=>m.payload?.settings?.deviceIds || m.payload?.settings?.deviceId!==undefined);
              const mk=(id,level,connected=true)=>({id,level,connected,lastSeen:0,name:'Identical',source:'Fixture'});
              const samples=[mk('zero',0), mk('live',70), mk('missing',null), mk('out-of-range',101), mk('last',26,false)];
              inbound('didReceiveSettings',{settings:single?{deviceId:'lost'}:{deviceIds:['zero','lost','live']}});
              if(!menu.disabled || summary()!=='')return 'battery cold settings are editable';
              const before=saved().length;
              inbound('sendToPropertyInspector',{devices:samples});
              const options=[...menu.options].slice(1).map(x=>x.value);
              if(options.join(',')!== 'zero,live,last' ||
                 checks().some(x=>x.value==='missing'||x.value==='out-of-range'))
                return 'invalid/missing percentages exposed or zero discarded';
              if(![...menu.options].some(x=>x.text.includes('0%'))||!summary()||saved().length!==before)
                return 'waiting battery assignment was erased';
              if(single){
                if(menu.value!=='')return 'missing device replaced by name';
              } else {
                const selected=()=>checks().filter(x=>x.checked).map(x=>x.value);
                if(selected().join(',')!=='zero,live')return 'saved visible selections lost';
                const down=checks().find(x=>x.value==='zero').closest('label').querySelectorAll('button')[1];
                if(down.disabled)return 'hidden assignment prevents reordering visible entries';
                down.click();
                if(saved().at(-1)?.payload.settings.deviceIds.join(',')!=='live,lost,zero')
                  return 'moving a device lost hidden assignment';
                checks().find(x=>x.value==='live').click();
                if(saved().at(-1)?.payload.settings.deviceIds.join(',')!=='lost,zero')
                  return 'unchecking a device lost hidden assignment';
              }
              const after=saved().length;
              inbound('sendToPropertyInspector',{devices:[...samples,mk('restored',82)],bindings:{lost:'restored'}});
              if(summary()||saved().length!==after)return 'reconnect silently changed saved settings';
              if(single ? menu.value!=='restored' : !checks().some(x=>x.value==='restored'&&x.checked))
                return 'authorized alias failed to restore selection';
              inbound('sendToPropertyInspector',{devices:[mk('missing',null)]});
              if(menu.options.length!==1||checks().length||!summary()||saved().length!==after)
                return 'no readings did not preserve assignment';
              const overview=action.endsWith('.overview');
              const layout=document.getElementById('overviewLayout');
              if(layout.parentElement.hidden===overview)return 'layout control outside Battery Overview';
              if(overview){
                for(const mode of ['animated','rings','bars','concentric','semicircles']){
                  inbound('didReceiveSettings',{settings:{overviewLayout:mode,deviceIds:['lost']}});
                  if(layout.value!==mode)return 'Battery layout restore failed '+mode;
                  layout.dispatchEvent(new Event('change'));
                  if(events.at(-1)?.payload?.settings?.overviewLayout!==mode)return 'Battery layout save failed '+mode;
                }
              }
              const toggle=[...document.querySelectorAll('.deck-panel label')].find(el=>
                ['Show title','Заголовок'].includes(el.textContent.trim()))?.querySelector('input');
              if(!toggle?.checked)return 'Battery title must default on';
              toggle.checked=false;toggle.dispatchEvent(new Event('change'));
              if(!events.some(m=>m.payload?.settings?.appearance?.showTitle===false))
                return 'Battery title preference not saved';
              inbound('didReceiveSettings',{settings:{appearance:{showTitle:false}}});
              if(toggle.checked)return 'Battery title preference not restored';

            }

            if(action.endsWith('.media.tile')){
              const row=document.getElementById('row');
              if(!row.options[1].text.includes('top') || !row.options[3].text.includes('bottom'))return 'ambiguous row choices';
              row.value='0';row.dispatchEvent(new Event('change'));
              if(events.at(-1)?.payload?.settings?.manualRow!==0)return 'manual first row is not zero';
              row.value='';row.dispatchEvent(new Event('change'));
              if(events.at(-1)?.payload?.settings?.manualRow!==null)return 'auto row not restored';
              const slots=Array.from({length:15},(_,i)=>i);
              const summary=()=>document.getElementById('connection').textContent;
              inbound('sendToPropertyInspector',{positions:[...slots.slice(0,14),0],duplicate:true});
              if(!summary().includes('14 / 15') || !summary().includes('Duplicate: 1') ||
                 !summary().includes('Missing: 15') || summary().includes('Ready'))return 'tile collision mismatch';
              inbound('sendToPropertyInspector',{positions:slots});
              if(!summary().includes('Ready'))return 'complete layout not recognized';
              inbound('sendToPropertyInspector',{positions:slots,ready:false,unpositioned:1});
              if(summary().includes('Ready')||!summary().includes('Unpositioned: 1'))return 'invalid extra position ignored';
              const barrier=document.getElementById('waitForAll');
              barrier.checked=false; barrier.dispatchEvent(new Event('change'));
              const cap=document.getElementById('fps');
              for(const hz of [1,2,5,10,15,24,30,60]){
                cap.value=String(hz); cap.dispatchEvent(new Event('change'));
                if(!events.some(m=>m.payload?.canvasSettings?.fps===hz))return 'missing wall rate '+hz;
              }
              if(!events.some(m=>m.payload?.canvasSettings?.waitForAll===false))return 'barrier did not save';
            }
            if(action.endsWith('.activity.control')){
              document.getElementById('historyApp').value='com.example.fixture';
              document.getElementById('historyDay').value='2026-06-15';
              document.getElementById('hist-removeDay').click();
              const command=events.at(-1)?.payload;
              if(command?.historyAction!=='removeDay'||command?.bundle!=='com.example.fixture'||
                 command?.day!=='2026-06-15')return 'wrong history selection';
              const retention=document.getElementById('retention');
              retention.value='30';retention.dispatchEvent(new Event('change'));
              if(events.at(-1)?.payload?.days!==30)return 'history retention change missing';
            }
            if(action.endsWith('.audio.toggleOutput')){
              const devices=[{uid:'h',name:'DAC',output:true,isDefaultOutput:true},
                             {uid:'s',name:'DAC',output:true},
                             {uid:'mic',name:'Microphone',input:true,output:false}];
              const update=()=>inbound('sendToPropertyInspector',{action:'toggleOutput',devices});
              update();
              const h=document.getElementById('headphonesUID'),s=document.getElementById('speakersUID');
              if(document.getElementById('toggle').hidden || !document.getElementById('cycles').hidden)return 'Wrong audio controls';
              if(h.options.length!==3 || s.options.length!==3)return 'Wrong output device list';
              h.value='h';h.dispatchEvent(new Event('change'));update();
              if(!s.querySelector('[value="h"]').disabled)return 'Duplicate output allowed';
              s.value='s';s.dispatchEvent(new Event('change'));
              if(!events.some(m=>m.payload?.settings?.headphonesUID==='h') ||
                 !events.some(m=>m.payload?.settings?.speakersUID==='s'))return 'Output role UID not saved';
              inbound('sendToPropertyInspector',{keyPreview:'data:image/png;base64,placeholder'});
              if(s.value!=='s'||h.options.length!==3)return 'Preview erased audio devices';
            }
            if(action.endsWith('.spotify.track')){
              document.getElementById('connect').click();
              if(!events.some(m=>m.payload?.settings?.enabled===true))return 'Spotify enable missing';
              const menu=document.getElementById('layout');
              menu.value='text';menu.dispatchEvent(new Event('change'));
              if(!events.some(m=>m.payload?.settings?.layout==='text'))return 'Spotify layout missing';
              const eq=document.getElementById('animateEqualizer');
              if(!eq?.checked)return 'Spotify equalizer should default on';
              eq.checked=false;eq.dispatchEvent(new Event('change'));
              if(events.at(-1)?.payload?.settings?.animateEqualizer!==false ||
                 events.at(-1)?.payload?.settings?.layout!==undefined)return 'Spotify equalizer update is not a partial setting';
              inbound('didReceiveSettings',{settings:{animateEqualizer:false}});
              if(eq.checked)return 'Spotify equalizer false did not restore';
              eq.checked=true;eq.dispatchEvent(new Event('change'));
              if(events.at(-1)?.payload?.settings?.animateEqualizer!==true)return 'Spotify equalizer did not re-enable';
            }
            const tabs=document.getElementById('deck-tabs');
            if(!tabs)return 'no tabs';
            {
              const media=action.endsWith('.media.tile');
              tabs.querySelector(media?'[data-tab=General]':'[data-tab=Appearance]').click();
              const language=document.getElementById('deck-language');
              const locale=code=>{language.value=code;language.dispatchEvent(new Event('change'));};
              locale('en');
              const labels=[...document.querySelectorAll('label')].filter(l=>
                l.textContent.trim()==='Show title' && l.querySelector('input[type=checkbox]'));
              const toggle=labels[0]?.querySelector('input[type=checkbox]');
              if(labels.length!==1||!toggle||(media&&toggle.id!=='showTitle'))
                return 'missing or duplicate per-key title checkbox';
              const appearance={motion:'off',accent:'#44aa66',title:'Custom heading',size:110};
              inbound('didReceiveSettings',{settings:{appearance,canvasId:'title-check'}});
              if(!toggle.checked||toggle.disabled||!toggle.getClientRects().length)return 'default-on title checkbox unavailable';
              const toggleAndSave=shown=>{
                const start=events.length;
                toggle.click();
                const changed=events.slice(start);
                const update=changed.find(m=>m.event==='sendToPlugin' && m.action===action && m.context===context &&
                  m.payload?.settings?.appearance?.showTitle===shown);
                if(toggle.checked!==shown||!update||Object.keys(update.payload.settings).join()!=='appearance')return null;
                const saved=update.payload.settings.appearance;
                if(saved.motion!==appearance.motion||saved.accent!==appearance.accent||
                   saved.title!==appearance.title||saved.size!==appearance.size)return null;
                if(!media && !changed.some(m=>m.context===context && m.payload?.requestPreview===true))return null;
                if(changed.some(m=>m.event==='setTitle'||m.event==='setGlobalSettings'))return null;
                return saved;
              };
              const hidden=toggleAndSave(false);
              if(!hidden)return 'title off did not save a scoped appearance/preview';
              inbound('didReceiveSettings',{settings:{appearance:hidden,canvasId:'title-check'}});
              if(toggle.checked)return 'saved title off did not restore';
              locale('ru');
              if(labels[0].textContent.trim()!=='Заголовок')return 'title checkbox missing Russian localization';
              const shown=toggleAndSave(true);
              if(!shown)return 'title did not switch back on';
              inbound('didReceiveSettings',{settings:{appearance:shown}});
              if(!toggle.checked)return 'saved title on did not restore';
              locale('en');
              if(labels[0].textContent.trim()!=='Show title')return 'title checkbox missing English localization';
              inbound('didReceiveSettings',{settings:{appearance}});
              if(!toggle.checked)return 'legacy title value should default on';
            }
            if(!action.endsWith('.media.tile')){
              tabs.querySelector('[data-tab=Appearance]').click();
              const menu=document.querySelector('.deck-panel select');
              menu.value='Nord';menu.dispatchEvent(new Event('change'));
              if(!events.some(m=>m.payload?.settings?.appearance?.theme==='Nord'))return 'theme did not save';
              if(!events.some(m=>m.payload?.requestPreview))return 'no preview request';
            }
            const movement=document.getElementById('deck-motion');
            for(const mode of ['adaptive30','experimental60','off']){
              movement.value=mode;movement.dispatchEvent(new Event('change'));
              if(!events.some(m=>m.payload?.settings?.appearance?.motion===mode))return 'motion did not save: '+mode;
            }
            inbound('didReceiveSettings',{settings:{appearance:{motion:'adaptive30',title:'private text'},
              enabled:true,uid:'local-only',accountID:'private-account',executable:'/private-test/tool',records:['private-activity'],grant:true,token:'never-export',city:'private-place'}});
            const box=document.getElementById('deck-profile');
            document.getElementById('deck-profile-export').click();
            if(/never-export|local-only|private-place|private text|private-test|private-account|private-activity|"grant"|"enabled"/.test(box.value))return 'private profile field leaked';
            const p=JSON.parse(box.value), apply=document.getElementById('deck-profile-apply');
            if(p.action!==action||p.settings.appearance.motion!=='adaptive30')return 'wrong portable profile';
            p.settings.appearance.motion='experimental60';box.value=JSON.stringify(p);apply.click();
            const restored=events.at(-1)?.payload?.settings;
            if(restored?.appearance?.motion!=='experimental60'||restored.appearance.title!=='private text')
              return 'valid profile not applied';
            const n=events.length;p.action='wrong';box.value=JSON.stringify(p);apply.click();
            p.action=action;p.settings.enabled=true;box.value=JSON.stringify(p);apply.click();
            if(n!==events.length)return 'unsafe or wrong-action profile accepted';
            const palette=document.getElementById('deck-palette');
            if(!palette || palette.options.length!==8)return 'palette menu missing';
            for(const name of ['white','blue','lilac','pink','red','green','multicolor']){
              palette.value=name;palette.dispatchEvent(new Event('change'));
              const appearance=events.filter(m=>m.payload?.settings?.appearance).at(-1)?.payload.settings.appearance;
              if(appearance?.palette!==name || appearance?.foreground!=='#ffffff' || appearance?.background!=='#000000')
                return 'palette save failed: '+name;
              if(name==='multicolor' ? appearance.accent!==undefined : !appearance.accent)
                return 'palette accent mismatch';
            }
            tabs.querySelector('[data-tab=Advanced]').click();
            const choice=document.getElementById('deck-language');
            choice.value='ru';choice.dispatchEvent(new Event('change'));
            if(!tabs.textContent.includes('Основное'))return 'Russian toggle failed';
            if(action.endsWith('.media.tile') && !document.querySelector('label:has(#waitForAll)').textContent.includes('Ждать'))
              return 'missing Russian synchronization controls';
            if(action.endsWith('.activity.control') && document.getElementById('hist-csv').textContent!=='Экспорт CSV')
              return 'missing Russian history controls';
            if(action.endsWith('.spotify.track') && !document.getElementById('animateEqualizer').parentElement.textContent.includes('Анимация эквалайзера'))
              return 'missing Russian Spotify equalizer label';
            choice.value='en';choice.dispatchEvent(new Event('change'));
            if(action.endsWith('.spotify.track') && !document.getElementById('animateEqualizer').parentElement.textContent.includes('Equalizer animation'))
              return 'missing English Spotify equalizer label';
            if(!tabs.textContent.includes('General'))return 'English round trip failed';
            tabs.querySelector('[data-tab=General]').click();
          }
          return errors.join(';');
        })()
        """
        do {
            let result = try await view.evaluateJavaScript(script) as? String
            if isPlugin && action.hasSuffix(".current"),
               let directory=ProcessInfo.processInfo.environment["FIFINE_TEST_WEATHER_FRAMES"] {
                let capture = """
                (() => {
                  handle({event:'willAppear',context:'capture',action:'\(action)',payload:{settings:{}}});
                  const shots=[];
                  for(let n=0;n<40;n++){
                    phase=n*2*Math.PI/40;
                    draw('capture');
                    shots.push(events.at(-1).payload.image.split(',')[1]);
                  }
                  handle({event:'willDisappear',context:'capture',action:'\(action)'});
                  return shots;
                })()
                """
                let images = try await view.evaluateJavaScript(capture) as! [String]
                for (i,bytes) in images.enumerated() {
                    let file = URL(fileURLWithPath:directory).appendingPathComponent("\(i).png")
                    try Data(base64Encoded:bytes)!.write(to:file)
                }
            }
            if result != "" { throw NSError(domain: action, code: 1, userInfo:[NSLocalizedDescriptionKey:result ?? "No result"]) }
        } catch {
            fputs("\(action) \(file.lastPathComponent): \((error as NSError).userInfo)\n", stderr)
            exit(1)
        }
    }
}

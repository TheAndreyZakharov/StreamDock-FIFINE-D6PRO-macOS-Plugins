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
        let args = Array(CommandLine.arguments.dropFirst())
        let pluginFilter: String?
        switch args.count {
        case 0: pluginFilter = nil
        case 2 where args[0] == "--plugin": pluginFilter = args[1]
        default: fatalError("Usage: webkit [--plugin folder]")
        }
        var total = 0
        for plugin in try fm.contentsOfDirectory(atPath: root.path).sorted() {
            if let pluginFilter, plugin != pluginFilter { continue }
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
        if pluginFilter == nil {
            precondition(total == 44)
            print("44 inspectors: FIFINE context routing, reconnect, EN/RU visibility and Image Key imports; 5 Weather canvas actions OK")
        } else {
            precondition(total > 0)
            print("\(total) inspectors (English and Russian) OK")
        }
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
          close(){this.readyState=3;this.dispatchEvent(new Event('close'));}
        };
        """
        config.userContentController.addUserScript(WKUserScript(source:transport,injectionTime:.atDocumentStart,forMainFrameOnly:true))
        // Control Deck's docked inspector can be much shorter than a
        // standalone WebView. The first appearance options must fit there.
        let size = isPlugin ? NSSize(width:340,height:720) : NSSize(width:235,height:180)
        let view = WKWebView(frame:NSRect(origin:.zero,size:size),configuration:config)
        view.loadFileURL(file, allowingReadAccessTo:file.deletingLastPathComponent())
        for _ in 0..<250 {
            try await Task.sleep(nanoseconds:20_000_000)
            if !view.isLoading, view.url != nil { break }
        }
        if !isPlugin && action.hasSuffix(".imagekey.image") {
            try await checkImageKey(view,action:action)
            return
        }
        let script = """
        (() => {
          const action='\(action)',context='selected-key',plugin=\(isPlugin ? "true" : "false");
          const inspector=plugin ? context : 'inspector-registration';
          const deliver=(wire,event,payload,address=context,id=action)=>wire.dispatchEvent(new MessageEvent('message',{
            data:JSON.stringify({event,context:address,action:id,payload})}));
          const inbound=(event,payload)=>deliver(ws,event,payload);
          connectElgatoStreamDeckSocket(1234,inspector,'register','{}',JSON.stringify({action,context}));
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
            const animatedImage=images().at(-1), frameCount=images().length;
            inbound('didReceiveSettings',{settings:{appearance:{motion:'experimental60',showTitle:true,showDecoration:false}}});
            if(animation!=null||refreshHz!==0)return 'hidden decoration still animates Weather keys';
            if(images().length<=frameCount||animatedImage===images().at(-1))return 'Weather did not redraw a decoration-free face';
            const still=images().length;
            nextTick=0;key.due=0;clock();
            if(images().length!==still)return 'hidden Weather decoration produced synthetic frames';
            inbound('sendToPlugin',{requestPreview:true});
            if(!events.at(-1)?.payload?.keyPreview?.startsWith('data:image/png;base64,'))return 'hidden Weather preview missing';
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
            const media=action.endsWith('.media.tile');
            const titleToggle=document.getElementById(media?'showTitle':'deck-show-title');
            const decorToggle=document.getElementById(media?'showDecoration':'deck-show-decoration');
            if(!titleToggle?.disabled||!decorToggle?.disabled)return 'appearance editable before key settings arrived';
            const tabBar=document.getElementById('deck-tabs');
            const appearanceMenu=tabBar?.querySelector('[data-tab=Appearance]');
            if(!appearanceMenu)return 'no Appearance tab for '+action;
            appearanceMenu.click();
            const bounds=[titleToggle,decorToggle].map(control=>control.closest('label').getBoundingClientRect());
            if(!bounds.every(r=>r.width>0 && r.height>0 && r.top>=0 && r.left>=0 &&
                r.right<=innerWidth+1 && r.bottom<=innerHeight+1))
              return 'appearance controls below fold in '+innerWidth+'×'+innerHeight+
                ': '+bounds.map(r=>[Math.round(r.top),Math.round(r.bottom)].join('–')).join(', ');
            const appearancePanel=titleToggle.closest('.deck-tab-panel');
            if(!appearancePanel || !appearancePanel.contains(decorToggle) ||
               getComputedStyle(appearancePanel).overflowY!=='auto')return 'Appearance cannot scroll inside the docked pane';
            const picture=appearancePanel.querySelector('img');
            if(!picture || picture.getClientRects().length || picture.hasAttribute('src'))
              return 'empty key preview reserves docked viewport space';
            if(media && (appearancePanel.contains(document.getElementById('mediaFile'))||
                         appearancePanel.contains(document.getElementById('preview'))))
              return 'Media moved its full canvas or file picker out of General';
            const notice=document.getElementById('deck-appearance-wait');
            if(!notice||notice.hidden)return 'missing settings-loading status before host handshake';
            const cold=events.length;
            decorToggle.click();titleToggle.click();
            if(events.length!==cold)return 'editing cold settings produced an SDK write';
            if(events[0]?.event!=='register'||events[0].uuid!==inspector||
               events[1]?.event!=='getSettings'||events[1].context!==inspector)
              return 'registration and settings requests must go through the inspector UUID';
            for(const [address,id,payload] of [
              ['other-key',action,{settings:{appearance:{showDecoration:false}}}],
              [context,action+'.other',{settings:{appearance:{showTitle:false}}}],
              [context,action,{}],
              [null,action,{settings:{}}]
            ])deliver(ws,'didReceiveSettings',payload,address,id);
            if(!titleToggle.disabled||!decorToggle.disabled)return 'foreign or missing settings enabled edits';
            if(!media){
              deliver(ws,'sendToPropertyInspector',{keyPreview:'data:image/png;base64,foreign'},'other-key');
              if(picture.hasAttribute('src'))return 'preview from another key leaked';
              inbound('sendToPropertyInspector',{keyPreview:'data:image/png;base64,placeholder'});
              if(picture.getAttribute('src')!=='data:image/png;base64,placeholder'||
                 !titleToggle.disabled||!decorToggle.disabled)
                return 'current-key preview did not arrive independently of settings';
            }
            inbound('didReceiveSettings',{settings:{}});
            if(!notice.hidden||titleToggle.disabled||decorToggle.disabled)
              return 'empty saved settings left the switches disabled';
            tabBar.querySelector('[data-tab=General]').click();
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
              const guide=document.getElementById('guidePreview'), canvas=document.getElementById('preview');
              const guidePNG='data:image/png;base64,fixture-guide', wallPNG='data:image/png;base64,fixture-wall';
              inbound('sendToPropertyInspector',{positions:slots,guidePreview:guidePNG,preview:wallPNG});
              if(guide.hidden||guide.getAttribute('src')!==guidePNG||canvas.getAttribute('src')!==wallPNG)
                return 'Media guide and whole-canvas previews must remain separate';
              inbound('sendToPropertyInspector',{positions:slots,preview:wallPNG});
              if(!guide.hidden||canvas.getAttribute('src')!==wallPNG)return 'Media loaded canvas lost or still showing guide';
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
              const enterAppearance=()=>tabs.querySelector('[data-tab=Appearance]').click();
              enterAppearance();
              const language=document.getElementById('deck-language');
              const locale=code=>{language.value=code;language.dispatchEvent(new Event('change'));};
              const titleLabel=titleToggle.closest('label'),decorLabel=decorToggle.closest('label');
              const text=(label,value)=>label.textContent.trim()===value;
              locale('en');
              if(!text(titleLabel,'Show title')||!text(decorLabel,'Show decoration'))return 'missing English visibility labels';
              const englishLabels=[...document.querySelectorAll('label')].filter(l=>
                 ['Show title','Show decoration'].includes(l.textContent.trim())&&l.querySelector('input[type=checkbox]'));
              if(englishLabels.length!==2)return 'missing or duplicate visibility controls';
              const appearance={motion:'off',accent:'#44aa66',secondary:'#778899',title:'Custom heading',size:110};
              inbound('didReceiveSettings',{settings:{appearance,canvasId:'visibility-check'}});
              if(![titleToggle,decorToggle].every(x=>x.checked&&!x.disabled&&x.getClientRects().length))
                return 'default-on title or decoration checkbox unavailable';
              let saved=appearance;
              const updateSince=(start,key,value)=>{
                const changed=events.slice(start);
                const updates=changed.filter(m=>m.event==='sendToPlugin'&&m.action===action&&m.context===inspector&&
                  m.payload?.settings?.appearance?.[key]===value);
                if(updates.length!==1||Object.keys(updates[0].payload.settings).join()!=='appearance'||
                   changed.some(m=>m.event==='setTitle'||m.event==='setGlobalSettings'))return null;
                const next=updates[0].payload.settings.appearance;
                if(Object.entries(saved).some(([k,v])=>k!==key&&next[k]!==v))return null;
                return next;
              };
              const set=(control,field,value,titleOn,decorOn)=>{
                const start=events.length;
                control.click();
                const next=updateSince(start,field,value);
                if(!next||titleToggle.checked!==titleOn||decorToggle.checked!==decorOn)return false;
                if(!media&&!events.slice(start).some(m=>m.context===inspector&&m.payload?.requestPreview===true))return false;
                saved=next;
                return next.title==='Custom heading'&&next.accent==='#44aa66'&&next.secondary==='#778899'&&next.size===110;
              };
              if(!set(titleToggle,'showTitle',false,false,true))return 'title OFF changed decoration or existing appearance';
              // Without a host echo, both switches must write one full view;
              // Media uses the same state as its palette/motion on Advanced.
              if(!set(decorToggle,'showDecoration',false,false,false))return 'decoration OFF did not retain hidden title';
              if(saved.showTitle!==false||saved.showDecoration!==false)return 'OFF/OFF did not serialize';
              ws.dispatchEvent(new MessageEvent('message',{data:JSON.stringify({
                event:'didReceiveSettings',action,context:'another-key',payload:{settings:{appearance:{title:'Other key'}}}
              })}));
              if(titleToggle.checked||decorToggle.checked)return 'another key overwrote this appearance';
              inbound('didReceiveSettings',{settings:{appearance:saved,canvasId:'visibility-check'}});
              if(titleToggle.checked||decorToggle.checked)return 'saved OFF/OFF did not restore';
              locale('ru');
              if(!text(titleLabel,'Заголовок')||!text(decorLabel,'Декор'))return 'missing Russian visibility labels';
              const motion=document.getElementById('deck-motion');
              if(media)tabs.querySelector('[data-tab=Advanced]').click();
              const start=events.length;
              motion.value='fluid';motion.dispatchEvent(new Event('change'));
              const mot=updateSince(start,'motion','fluid');
              if(!mot||mot.showTitle!==false||mot.showDecoration!==false)return 'motion changed visibility settings';
              saved=mot;
              enterAppearance();
              if(!set(decorToggle,'showDecoration',true,false,true))return 'decoration ON changed hidden title';
              if(!set(titleToggle,'showTitle',true,true,true))return 'title ON changed visible decoration';
              if(!set(decorToggle,'showDecoration',false,true,false))return 'decoration OFF changed visible title';
              inbound('didReceiveSettings',{settings:{appearance:saved}});
              if(!titleToggle.checked||decorToggle.checked)return 'saved ON/OFF did not restore';
              if(!set(decorToggle,'showDecoration',true,true,true))return 'decoration did not re-enable';
              locale('en');
              if(!text(titleLabel,'Show title')||!text(decorLabel,'Show decoration'))return 'visibility language round trip failed';
              inbound('didReceiveSettings',{settings:{appearance:{...appearance,showTitle:'false',showDecoration:0}}});
              if(!titleToggle.checked||!decorToggle.checked)return 'non-boolean settings overrode the defaults';
              inbound('didReceiveSettings',{settings:{appearance}});
              if(!titleToggle.checked||!decorToggle.checked)return 'legacy visibility must default on';
              if(!media){
                const reset=document.getElementById('deck-style-reset');
                inbound('didReceiveSettings',{settings:{appearance:{showTitle:false,showDecoration:false}}});
                reset.click();
                if(!titleToggle.checked||!decorToggle.checked||
                   Object.keys(events.filter(e=>e.payload?.settings?.appearance).at(-1).payload.settings.appearance).length!==0)
                  return 'reset did not restore independent visibility defaults';
              }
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
            const microCalendar=action.endsWith('.calendar.overview');
            const calendarChoices=microCalendar?{overviewMode:'timeline',timelineRange:'week',customDate:'2001-01-11'}:{};
            inbound('didReceiveSettings',{settings:{...calendarChoices,appearance:{motion:'adaptive30',title:'private text',showTitle:true,showDecoration:false},
              enabled:true,uid:'local-only',accountID:'private-account',executable:'/private-test/tool',records:['private-activity'],grant:true,token:'never-export',city:'private-place'}});
            const box=document.getElementById('deck-profile');
            document.getElementById('deck-profile-export').click();
            if(/never-export|local-only|private-place|private text|private-test|private-account|private-activity|"grant"|"enabled"/.test(box.value))return 'private profile field leaked';
            const p=JSON.parse(box.value), apply=document.getElementById('deck-profile-apply');
            if(p.action!==action||p.settings.appearance.motion!=='adaptive30'||
               p.settings.appearance.showTitle!==true||p.settings.appearance.showDecoration!==false)return 'wrong portable profile';
            if(microCalendar&&(p.settings.overviewMode!=='timeline'||p.settings.timelineRange!=='week'||
               Object.hasOwnProperty.call(p.settings,'customDate')))return 'Micro Calendar profile leaked or dropped a setting';
            p.settings.appearance.motion='experimental60';
            p.settings.appearance.showTitle=false;p.settings.appearance.showDecoration=true;
            if(microCalendar)p.settings.timelineRange='twoDays';
            box.value=JSON.stringify(p);apply.click();
            const restored=events.at(-1)?.payload?.settings;
            if(restored?.appearance?.motion!=='experimental60'||restored.appearance.title!=='private text'||
               restored.appearance.showTitle!==false||restored.appearance.showDecoration!==true)
              return 'valid profile not applied independently';
            if(microCalendar&&(restored.timelineRange!=='twoDays'||restored.overviewMode!=='timeline'||
               Object.hasOwnProperty.call(restored,'customDate')))return 'Micro Calendar profile did not restore modes';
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
            // A disconnect cannot hide either switch or leave it writing to
            // stale SDK state. Both retain their place while disabled.
            tabs.querySelector('[data-tab=Appearance]').click();
            ws.readyState=3;
            ws.dispatchEvent(new Event('close'));
            const closed=events.length;
            titleToggle.click();decorToggle.click();
            if(!notice || notice.hidden || !titleToggle.disabled || !decorToggle.disabled ||
               ![titleToggle,decorToggle].every(c=>{
                 const rect=c.getBoundingClientRect();
                 return rect.height>0 && rect.bottom<=innerHeight;
               }) || events.length!==closed)return 'disconnected Appearance can write, or hid its switches';
            // FIFINE can present another selected key in the same inspector.
            const previous=ws, newKey='new-key', newInspector='new-registration';
            connectElgatoStreamDeckSocket(1234,newInspector,'register','{}',JSON.stringify({
              action,context:newKey,payload:{settings:{appearance:{showTitle:false,showDecoration:true,accent:'#22aa66'}}}
            }));
            ws.dispatchEvent(new Event('open'));
            if(titleToggle.disabled||titleToggle.checked||!decorToggle.checked||notice.hidden!==true)
              return 'selected key bootstrap settings did not restore';
            for(const [wire,address] of [[previous,context],[ws,context]])deliver(wire,'didReceiveSettings',
              {settings:{appearance:{showTitle:true,showDecoration:false}}},address);
            if(titleToggle.checked||!decorToggle.checked)return 'late settings restored the previous key';
            const before=events.length;
            decorToggle.click();
            const newSave=events.slice(before).find(m=>m.payload?.settings?.appearance);
            if(newSave?.context!==newInspector||newSave.payload.settings.appearance.showDecoration!==false||
               newSave.payload.settings.appearance.showTitle!==false||newSave.payload.settings.appearance.accent!=='#22aa66')
              return 'reused inspector did not save the intended key without a preview';
            ws.close();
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
            if !isPlugin && action.hasSuffix(".rgb.preset") {
                try await checkMissingReplies(view, action:action)
            }
        } catch {
            fputs("\(action) \(file.lastPathComponent): \((error as NSError).userInfo)\n", stderr)
            exit(1)
        }
    }

    // Exercise the shipped picker and drop zone with real browser Files in
    // the same selected-key route as Control Deck. The separate native
    // harness decodes this same 48-frame gallery GIF and emits LCD frames.
    @MainActor static func checkImageKey(_ view:WKWebView, action:String) async throws {
        let gallery = "icons/key-art/packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/vpn-off.gif"
        let galleryGIF = try Data(contentsOf: URL(fileURLWithPath:gallery)).base64EncodedString()
        let result = try await view.callAsyncJavaScript("""
        const check=(value,message)=>{if(!value)throw new Error(message);};
        const wait=async(predicate,message)=>{
          for(let i=0;i<160;i++){
            if(predicate())return;
            await new Promise(resolve=>setTimeout(resolve,15));
          }
          throw new Error(message);
        };
        let visible='visible';
        Object.defineProperty(document,'visibilityState',{configurable:true,get:()=>visible});
        const key='photo-key',reg='photo-inspector';
        const deliver=(wire,event,payload,context=key)=>wire.dispatchEvent(new MessageEvent('message',{
          data:JSON.stringify({event,context,action,payload})}));
        const connect=(uuid,context)=> {
          connectElgatoStreamDeckSocket(1234,uuid,'registerPropertyInspector','{}',JSON.stringify({action,context}));
          ws.dispatchEvent(new Event('open'));
          return ws;
        };
        const wire=connect(reg,key);
        check(events[0]?.event==='registerPropertyInspector'&&events[0]?.uuid===reg,'incorrect inspector registration');
        check(events[1]?.event==='getSettings'&&events[1]?.context===reg,'wrong settings request route');
        const input=document.getElementById('imageFile'),dropzone=document.getElementById('dropzone');
        const choose=document.getElementById('choose'),placement=document.getElementById('placement');
        const clear=document.getElementById('clear'),cancel=document.getElementById('cancelUpload');
        const preview=document.getElementById('preview'),language=document.getElementById('deck-language');
        const clearDialog=document.getElementById('clearConfirm'),confirmClear=document.getElementById('confirmClear');
        const cancelClear=document.getElementById('cancelClear'),uploadStatus=document.getElementById('uploadStatus');
        const tabs=document.getElementById('deck-tabs');
        check(input?.type==='file'&&choose?.control===input&&dropzone&&choose&&placement&&clear&&cancel&&preview&&language&&tabs&&clearDialog&&confirmClear&&cancelClear&&uploadStatus,'missing shipped key controls');
        check(!tabs.querySelector('[data-tab=Appearance]')&&!document.getElementById('deck-profile'),
              'image-only key exposes an appearance or portable profile');
        check(input.disabled,'chooser accepted an upload before the selected key was known');
        deliver(wire,'didReceiveSettings',{settings:{placement:'fill'}});
        check(input.disabled,'settings alone did not establish native key readiness');
        deliver(wire,'sendToPropertyInspector',{imageKey:{status:'empty',placement:'fill',canClear:false}});
        check(!input.disabled&&placement.value==='fill','saved fill mode/native readiness were not loaded');
        const inGeneral=tabs.querySelector('[data-tab=General]'),inAdvanced=tabs.querySelector('[data-tab=Advanced]');
        const topVisible=element=>{
          const r=element.getBoundingClientRect();
          return r.width>0&&r.height>0&&r.top>=0&&r.left>=0&&r.right<=innerWidth+1&&r.bottom<=innerHeight;
        };
        inAdvanced.click();language.value='ru';language.dispatchEvent(new Event('change'));inGeneral.click();
        check(document.documentElement.lang==='ru'&&choose.textContent.trim()==='Выбрать изображение или GIF','Russian chooser text missing');
        check(topVisible(choose),'Russian chooser is clipped in the docked inspector');
        inAdvanced.click();language.value='en';language.dispatchEvent(new Event('change'));inGeneral.click();
        check(choose.textContent.trim()==='Choose image or GIF','English chooser text missing');
        check(topVisible(choose)&&topVisible(input),'English chooser is clipped in the docked inspector');
        const bounds=input.getBoundingClientRect();
        check(document.elementFromPoint(bounds.x+bounds.width/2,bounds.y+bounds.height/2)===input,
              'pointer hits a synthetic button rather than the native file input');
        check(['image/gif','.gif','image/webp','.apng'].every(x=>input.accept.split(',').includes(x)),
              'picker lacks explicit animated image filters');
        let inputClicks=0,otherWindows=0;
        window.open=()=>{otherWindows++;return null;};
        input.addEventListener('click',e=>{e.preventDefault();inputClicks++;});
        choose.click();
        check(inputClicks===1&&otherWindows===0,'chooser is not the existing panel file input');

        const rawCanvas=document.createElement('canvas');
        rawCanvas.width=191;rawCanvas.height=147;
        const pixels=rawCanvas.getContext('2d').createImageData(rawCanvas.width,rawCanvas.height);
        let random=48101;
        for(let i=0;i<pixels.data.length;i+=4){
          random=(Math.imul(random,1664525)+1013904223)>>>0;
          pixels.data[i]=random>>>24;pixels.data[i+1]=random>>>16&255;pixels.data[i+2]=random>>>8&255;pixels.data[i+3]=255;
        }
        rawCanvas.getContext('2d').putImageData(pixels,0,0);
        const blob=await new Promise(resolve=>rawCanvas.toBlob(resolve,'image/png'));
        let expected=new Uint8Array(await blob.arrayBuffer());
        const mockImage=document.createElement('canvas');
        mockImage.width=mockImage.height=126;
        mockImage.getContext('2d').drawImage(rawCanvas,0,0,126,126);
        const viewPNG=mockImage.toDataURL('image/png');
        const dispatchFile=(name,type,content=blob)=>{
          const transfer=new DataTransfer();
          transfer.items.add(new File([content],name,{type}));
          dropzone.dispatchEvent(new DragEvent('drop',{dataTransfer:transfer,bubbles:true,cancelable:true}));
        };
        const sent=wire.send.bind(wire), operations=[];
        let expectedOffset=0,currentID,finished=false,stall=false,badBytes=false,rejectFile=false;
        wire.send=raw=>{
          sent(raw);
          const message=JSON.parse(raw),u=message.payload?.imageUpload;
          if(!u)return;
          if(message.context!==reg||message.action!==action||Object.hasOwnProperty.call(u,'name')||raw.includes('sensitive-fixture'))badBytes=true;
          operations.push(u);
          let ack={id:u.id,request:u.request};
          if(u.type==='begin'){
            currentID=u.id;expectedOffset=0;
            if(u.size!==expected.length)badBytes=true;
            ack.offset=0;
          }else if(u.type==='chunk'){
            const bytes=atob(u.data);
            if(u.id!==currentID||u.offset!==expectedOffset||!bytes.length||bytes.length>65536||
              [...bytes].some((x,i)=>x.charCodeAt(0)!==expected[expectedOffset+i]))badBytes=true;
            expectedOffset+=bytes.length;ack.offset=expectedOffset;
          }else if(u.type==='finish'){
            if(u.id!==currentID||expectedOffset!==expected.length)badBytes=true;
            if(rejectFile)ack.error='decode';else {ack.offset=expectedOffset;ack.completed=true;finished=true;}
          }
          if(!stall)queueMicrotask(()=>deliver(wire,'sendToPropertyInspector',{imageUploadAck:ack}));
        };
        dispatchFile('sensitive-fixture.png','image/png');
        await wait(()=>finished,'actual DOM drop did not finish');
        await wait(()=>!input.disabled,'upload controls did not recover after ACK');
        check(!badBytes&&operations[0]?.type==='begin'&&operations.at(-1)?.type==='finish'&&
          operations.filter(u=>u.type==='chunk').length>=2,'file bytes, bounded offsets, privacy or completion incorrect');
        check(!events.some(m=>m.payload?.path||m.payload?.filename),'inspector disclosed a file path');
        deliver(wire,'sendToPropertyInspector',{keyPreview:viewPNG});
        await wait(()=>preview.getAttribute('src')===viewPNG&&preview.naturalWidth===126,'selected key preview did not load');
        const beforeForeign=preview.getAttribute('src');
        deliver(wire,'sendToPropertyInspector',{keyPreview:'data:image/png;base64,bogus'},'other-key');
        check(preview.getAttribute('src')===beforeForeign,'another key changed this preview');
        placement.value='fit';placement.dispatchEvent(new Event('change'));
        check(events.some(m=>m.context===reg&&m.action===action&&m.payload?.settings?.placement==='fit'),'fit did not update selected key only');

        // Choose an actual GIF even if Finder/web export labels it generic.
        const fromPicker=new DataTransfer();
        expected=Uint8Array.from(atob(galleryGIF),c=>c.charCodeAt(0));
        fromPicker.items.add(new File([expected],'sensitive-fixture.GIF',{type:'application/octet-stream'}));
        input.files=fromPicker.files;
        finished=false;
        input.dispatchEvent(new Event('change',{bubbles:true}));
        await wait(()=>finished&&!input.disabled,'GIF selected in the native input did not finish');
        check(!badBytes&&input.value===''&&otherWindows===0,'picker did not transmit the original GIF or reset safely');
        deliver(wire,'sendToPropertyInspector',{imageKey:{status:'animated',placement:'fit',canClear:true}});
        const watches=()=>events.filter(m=>m.context===reg&&typeof m.payload?.watchPreview==='boolean').map(m=>m.payload.watchPreview);
        check(watches().at(-1)===true,'animated selection did not request live preview');
        const nextFrame=document.createElement('canvas');
        nextFrame.width=nextFrame.height=126;
        nextFrame.getContext('2d').fillRect(0,0,126,126);
        const secondFrame=nextFrame.toDataURL('image/png');
        deliver(wire,'sendToPropertyInspector',{keyPreview:secondFrame});
        await wait(()=>preview.getAttribute('src')===secondFrame&&preview.naturalWidth===126,'follow-up motion frame not shown');
        deliver(wire,'sendToPropertyInspector',{keyPreview:viewPNG});
        await wait(()=>preview.getAttribute('src')===viewPNG&&preview.naturalWidth===126,'preview stopped on first frame');
        inAdvanced.click();
        check(watches().at(-1)===false,'hidden General tab kept animation streaming');
        inGeneral.click();
        check(watches().at(-1)===true,'General tab did not resume motion preview');
        visible='hidden';document.dispatchEvent(new Event('visibilitychange'));
        check(watches().at(-1)===false,'hidden inspector kept animation streaming');
        visible='visible';document.dispatchEvent(new Event('visibilitychange'));
        check(watches().at(-1)===true,'visible inspector did not resume motion preview');

        rejectFile=true;
        const bad=new Blob(['not a real image']);
        expected=new Uint8Array(await bad.arrayBuffer());
        dispatchFile('bad-file.mp4','video/mp4',bad);
        await wait(()=>!input.disabled&&uploadStatus.textContent.includes('not a supported image'),
          'native file error was not delivered into the inspector');
        check(!badBytes&&preview.getAttribute('src')===viewPNG,'failed import replaced current picture');

        const count=operations.length;
        stall=true;
        expected=new Uint8Array(await blob.arrayBuffer());
        dispatchFile('disconnect.png','image/png');
        await wait(()=>operations.length>count&&operations.at(-1)?.type==='begin','could not start interrupted upload');
        wire.close();
        await wait(()=>cancel.hidden,'disconnect left upload controls stuck');
        const pending=operations.at(-1);
        deliver(wire,'sendToPropertyInspector',{imageUploadAck:{id:pending.id,request:pending.request,offset:0}});
        const next=connect('second-inspector','second-key');
        check(!preview.hasAttribute('src'),'old picture stayed in the newly selected key');
        deliver(next,'didReceiveSettings',{settings:{placement:'fit'}},'second-key');
        deliver(next,'sendToPropertyInspector',{imageKey:{status:'still',placement:'fit',canClear:true}},'second-key');
        deliver(next,'sendToPropertyInspector',{keyPreview:viewPNG},'second-key');
        await wait(()=>preview.getAttribute('src')===viewPNG,'reopened key failed to preview');
        check(placement.value==='fit'&&!operations.slice(count).some(u=>u.type==='finish')&&otherWindows===0,
          'late upload finished in another inspector, or saved placement was lost');
        clear.click();
        check(!clearDialog.hidden&&!events.some(m=>m.payload?.clearImage),'Clear acted without in-panel confirmation');
        cancelClear.click();
        check(clearDialog.hidden&&!events.some(m=>m.payload?.clearImage),'Cancel cleared the image');
        clear.click();confirmClear.click();
        const removals=events.filter(m=>m.payload?.clearImage);
        check(removals.length===1&&removals[0].context==='second-inspector'&&removals[0].action===action,
          'confirmed Clear did not affect just the selected key');
        document.querySelector('[data-tab=Advanced]').click();
        language.value='auto';language.dispatchEvent(new Event('change'));
        next.close();
        return errors.join(';');
        """, arguments:["action":action,"galleryGIF":galleryGIF], in:nil, contentWorld:.page) as? String
        if result != "" { throw NSError(domain:action,code:1,userInfo:[NSLocalizedDescriptionKey:result ?? "No Image Key result"]) }
    }

    // The mounted CEF-shaped transport stays open but sends nothing. Give
    // actual browser timers time to expire, then simulate a late valid reply.
    @MainActor static func checkMissingReplies(_ view:WKWebView, action:String) async throws {
        try await view.evaluateJavaScript("""
        (() => {
          events.length=0;
          connectElgatoStreamDeckSocket(1234,'quiet-inspector','register','{}',
            JSON.stringify({action:'\(action)',context:'quiet-key'}));
          ws.dispatchEvent(new Event('open'));
          document.querySelector('[data-tab=Appearance]').click();
        })()
        """)
        try await Task.sleep(for:.milliseconds(3900))
        let result = try await view.evaluateJavaScript("""
        (() => {
          const button=document.getElementById('deck-appearance-retry');
          const notice=document.getElementById('deck-appearance-wait');
          const title=document.getElementById('deck-show-title');
          const decoration=document.getElementById('deck-show-decoration');
          const reads=()=>events.filter(m=>m.event==='getSettings' && m.context==='quiet-inspector').length;
          if(reads()!==3||button.hidden||!title.disabled||!decoration.disabled||
             !notice.textContent.includes('did not return'))return 'settings wait did not terminate after bounded retries';
          if(!document.querySelector('.deck-preview-status:not(#deck-appearance-wait)').textContent.includes('unavailable'))
            return 'missing preview left a perpetual loading label';
          button.click();
          if(reads()!==4||!button.hidden)return 'retry did not request the same selected key';
          ws.dispatchEvent(new MessageEvent('message',{data:JSON.stringify({
            event:'didReceiveSettings',context:'quiet-key',action:'\(action)',payload:{settings:{appearance:{showTitle:false}}}
          })}));
          if(title.disabled||title.checked||decoration.disabled||!decoration.checked||!notice.hidden)
            return 'late valid settings did not recover without a preview';
          ws.close();
          return 'ok';
        })()
        """) as? String
        if result != "ok" {throw NSError(domain:action,code:1,userInfo:[NSLocalizedDescriptionKey:result ?? "No timeout result"])}
    }
}

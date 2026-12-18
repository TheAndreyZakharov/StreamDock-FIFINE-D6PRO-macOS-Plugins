import AppKit
import Foundation
import WebKit

// Exercise the packaged inspector in WebKit with a mocked local SDK host.
@main struct TitleInspectorTest {
    enum Failure: Error { case inspector(String, String) }

    @MainActor static func main() async throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let bundle = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        let data = try Data(contentsOf: bundle.appendingPathComponent("manifest.json"))
        let manifest = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        for action in manifest["Actions"] as! [[String: Any]] {
            try await check(bundle.appendingPathComponent(action["PropertyInspectorPath"] as! String),
                            action: action["UUID"] as! String)
        }
        print("Codex: four compact inspectors passed title/decoration plus Countdown layouts and key languages in real EN/RU WebKit.")
    }

    @MainActor static func check(_ file: URL, action: String) async throws {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        let host = """
          window.sent=[];window.errors=[];
          window.addEventListener('error',event=>errors.push(event.message));
          window.fetch=()=>Promise.reject(new Error('Unexpected HTTP'));
          window.WebSocket=class extends EventTarget {
            static OPEN=1;
            constructor(){super();window.ws=this;this.readyState=1;}
            send(message){sent.push(JSON.parse(message));}
            close(){this.readyState=3;this.dispatchEvent(new Event('close'));}
          };
          """
        config.userContentController.addUserScript(WKUserScript(source: host, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        let web = WKWebView(frame: NSRect(x: 0, y: 0, width: 235, height: 180), configuration: config)
        web.loadFileURL(file, allowingReadAccessTo: file.deletingLastPathComponent())
        for _ in 0..<250 {
            try await Task.sleep(nanoseconds: 20_000_000)
            if !web.isLoading, web.url != nil { break }
        }
        let script = """
        (() => {
          const action='\(action)', context='test-codex-key', route='test-codex-inspector';
          const incoming=(event,payload,key=context,wire=ws)=>wire.dispatchEvent(new MessageEvent('message',{
            data:JSON.stringify({event,context:key,action,payload})}));
          connectElgatoStreamDeckSocket(1234,route,'registerPropertyInspector','{}',JSON.stringify({action,context}));
          ws.dispatchEvent(new Event('open'));
          if(!sent.some(m=>m.event==='getSettings'&&m.context===route))return 'host settings not requested';
          const tabs=document.getElementById('deck-tabs');
          const language=document.getElementById('deck-language');
          const appearance=tabs.querySelector('[data-tab=Appearance]');
          function locale(value){language.value=value;language.dispatchEvent(new Event('change'));}
          function option(label){
            return [...document.querySelectorAll('.deck-panel label')].filter(x=>x.textContent.trim()===label);
          }
          const general=tabs.querySelector('[data-tab=General]');
          const layout=document.getElementById('layout'), row=document.getElementById('layoutRow');
          const choice=document.getElementById('countdownLanguage');
          const langRow=document.getElementById('countdownLanguageRow');
          const windowRow=document.getElementById('windowRow');
          const values=document.getElementById('values');
          const countdown=action.endsWith('.countdown'),dual=action.endsWith('.dual'),single=action.endsWith('.single');
          if(row.hidden===(countdown||dual)||windowRow.hidden===single||langRow.hidden===countdown)
            return 'wrong action-specific inspector controls';
          if(!layout.disabled||!choice.disabled||!windowRow.querySelector('select').disabled)return 'editable before bootstrap';
          if(countdown){
            const bounds=layout.getBoundingClientRect();
            if(bounds.top<0||bounds.bottom>innerHeight||bounds.height===0)return 'countdown menu below compact inspector fold';
            const n=sent.length;
            layout.value='concentric';layout.dispatchEvent(new Event('change'));
            choice.value='ru';choice.dispatchEvent(new Event('change'));
            if(sent.length!==n)return 'write before known key';
            incoming('didReceiveSettings',{settings:{window:'long'}});
            if(layout.disabled||layout.value!=='rings'||choice.disabled||choice.value!=='auto'||!windowRow.hidden)
               return 'legacy countdown default/readonly setting failed';
            if(sent.slice(n).some(m=>m.payload?.settings))return 'opening Countdown saved defaults';
            incoming('didReceiveSettings',{settings:{window:'long',layout:'bars',countdownLanguage:'ru'}});
            if(layout.value!=='bars'||choice.value!=='ru')return 'saved countdown layout and language not restored';
            const languages=['auto','ru','en'];
            const modes=['rings','bars','concentric','semicircles'];
            if([...layout.options].map(o=>o.value).join()!==modes.join()||
               [...choice.options].map(o=>o.value).join()!==languages.join())return 'unexpected menu choices';
            for(const value of modes){
              layout.value=value;layout.dispatchEvent(new Event('change'));
              const latest=sent.at(-1);
              if(latest?.context!==route||latest.action!==action||
                 JSON.stringify(latest.payload.settings)!==JSON.stringify({layout:value}))return 'layout not scoped to selected key';
            }
            for(const value of languages){
              choice.value=value;choice.dispatchEvent(new Event('change'));
              const latest=sent.at(-1);
              if(latest?.context!==route||latest.action!==action||
                 JSON.stringify(latest.payload.settings)!==JSON.stringify({countdownLanguage:value}))return 'LCD language save not scoped';
            }
            const resetCountdown={shortReset:'27.12 15:42',longReset:'31.12 01:17',stale:false};
            locale('ru');incoming('sendToPropertyInspector',{resetCountdown});
            if(values.textContent!=='5ч: 27.12 15:42 · 7д: 31.12 01:17'||
               choice.options[0].text!=='Авто'||langRow.querySelector('span').textContent!=='Подписи на кнопке'||
               [...layout.options].map(o=>o.text).join()!=='Два кольца,Полосы,Вложенные кольца,Вложенные полукруги')
               return 'Russian controls/clock legend missing';
            locale('en');incoming('sendToPropertyInspector',{resetCountdown});
            if(values.textContent!=='5h: 27.12 15:42 · 7d: 31.12 01:17')return 'English clock legend missing';
            incoming('sendToPropertyInspector',{resetCountdown:{shortReset:null,longReset:'31.12 01:17',stale:true}});
            if(!values.textContent.startsWith('5h: —')||document.getElementById('status').textContent!=='Stale snapshot')
              return 'unknown reset shown as zero or failed refresh not marked stale';
          }
          locale('en');
          appearance.click();
          if(appearance.textContent!=='Appearance'||document.documentElement.lang!=='en')return 'wrong English locale';
          const english=option('Show title');
          const box=english[0]?.querySelector('input[type=checkbox]');
          if(english.length!==1||!box||!box.checked||!box.getClientRects().length)return 'missing/hidden default-on title control';
          incoming('didReceiveSettings',{settings:{appearance:{motion:'off',title:'SAVED',size:110},layout:'bars',window:'long'}});
          const before=sent.length;
          box.click();
          const newEvents=sent.slice(before);
          const save=newEvents.find(m=>m.payload?.settings);
          if(box.checked||save?.action!==action||save?.context!==route||
             save.payload.settings.appearance?.showTitle!==false||save.payload.settings.appearance?.title!=='SAVED'||
             save.payload.settings.appearance?.size!==110||save.payload.settings.appearance?.motion!=='off'||
             Object.keys(save.payload.settings).join()!=='appearance')return 'toggle did not save just this key appearance';
          if(!newEvents.some(m=>m.payload?.requestPreview===true))return 'preview not refreshed after toggle';
          incoming('didReceiveSettings',{settings:save.payload.settings});
          if(box.checked)return 'persisted false not restored';
          const png='data:image/png;base64,iVBORw0KGgo=';
          incoming('sendToPropertyInspector',{keyPreview:png});
          const preview=document.querySelector('.deck-panel img');
          if(preview.getAttribute('src')!==png||preview.width!==126||preview.height!==126)return 'preview not shown at key size';
          locale('ru');
          if(document.documentElement.lang!=='ru'||appearance.textContent!=='Вид'||
             option('Заголовок').length!==1||option('Заголовок')[0].querySelector('input')!==box)
             return 'Russian title control missing';
          box.click();
          if(!box.checked||!sent.some(m=>m.payload?.settings?.appearance?.showTitle===true))return 'Russian click did not re-enable';
          incoming('didReceiveSettings',{settings:{}});
          if(!box.checked)return 'legacy/missing value not default on';
          const decor=document.getElementById('deck-show-decoration');
          if(!decor?.checked||option('Декор').length!==1)return 'Russian decoration control did not default on';
          incoming('didReceiveSettings',{settings:{appearance:{showTitle:false,accent:'#44aa66',motion:'fluid'}}});
          const since=sent.length;
          decor.click();
          const plain=sent.slice(since).find(m=>m.payload?.settings?.appearance?.showDecoration===false);
          const saved=plain?.payload?.settings?.appearance;
          if(decor.checked||plain?.action!==action||plain?.context!==route||saved?.showTitle!==false||
             saved?.accent!=='#44aa66'||saved?.motion!=='fluid'||
             !sent.slice(since).some(m=>m.payload?.requestPreview))return 'decoration save was not isolated';
          incoming('didReceiveSettings',{settings:plain.payload.settings});
          if(decor.checked||box.checked)return 'saved decoration or title not restored';
          locale('en');
          if(option('Show title').length!==1||option('Show decoration').length!==1||errors.length)
              return 'locale switch failed or script errors: '+errors.join(';');
          decor.click();
          if(!decor.checked||!sent.some(m=>m.payload?.settings?.appearance?.showDecoration===true))
              return 'English decoration did not switch back on';
          const old=ws;
          old.close();
          if(countdown){
            if(values.textContent||!layout.disabled||!choice.disabled)return 'closed inspector retained clocks or writable control';
            const second='another-key';
            connectElgatoStreamDeckSocket(1234,'another-inspector','registerPropertyInspector','{}',JSON.stringify({action,context:second}));
            ws.dispatchEvent(new Event('open'));general.click();
            const snapshot={resetCountdown:{shortReset:'01.01 01:30',longReset:null,stale:false}};
            incoming('sendToPropertyInspector',snapshot,context,old);
            incoming('sendToPropertyInspector',snapshot,context);
            if(values.textContent||!layout.disabled)return 'late foreign reply crossed key boundary';
            incoming('didReceiveSettings',{settings:{layout:'semicircles',countdownLanguage:'ru'}},second);
            if(layout.value!=='semicircles'||choice.value!=='ru'||layout.disabled)return 'second key did not restore its own controls';
            ws.close();
          }
          return 'ok';
        })()
        """
        let result = try await web.evaluateJavaScript(script) as? String
        guard result == "ok" else { throw Failure.inspector(action, result ?? "no result") }
    }
}

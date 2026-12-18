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
        print("Codex title and decoration: four inspectors passed in real WebKit (English and Russian).")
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
          };
          """
        config.userContentController.addUserScript(WKUserScript(source: host, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        let web = WKWebView(frame: NSRect(x: 0, y: 0, width: 340, height: 720), configuration: config)
        web.loadFileURL(file, allowingReadAccessTo: file.deletingLastPathComponent())
        for _ in 0..<250 {
            try await Task.sleep(nanoseconds: 20_000_000)
            if !web.isLoading, web.url != nil { break }
        }
        let script = """
        (() => {
          const action='\(action)', context='test-codex-key';
          const incoming=(event,payload)=>ws.dispatchEvent(new MessageEvent('message',{
            data:JSON.stringify({event,context,action,payload})}));
          connectElgatoStreamDeckSocket(1234,context,'registerPropertyInspector','{}',JSON.stringify({action}));
          ws.dispatchEvent(new Event('open'));
          if(!sent.some(m=>m.event==='getSettings'&&m.context===context))return 'host settings not requested';
          const tabs=document.getElementById('deck-tabs');
          const language=document.getElementById('deck-language');
          const appearance=tabs.querySelector('[data-tab=Appearance]');
          function locale(value){language.value=value;language.dispatchEvent(new Event('change'));}
          function option(label){
            return [...document.querySelectorAll('.deck-panel label')].filter(x=>x.textContent.trim()===label);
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
          if(box.checked||save?.action!==action||save?.context!==context||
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
          if(decor.checked||plain?.action!==action||plain?.context!==context||saved?.showTitle!==false||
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
          ws.dispatchEvent(new Event('close'));
          return 'ok';
        })()
        """
        let result = try await web.evaluateJavaScript(script) as? String
        guard result == "ok" else { throw Failure.inspector(action, result ?? "no result") }
    }
}

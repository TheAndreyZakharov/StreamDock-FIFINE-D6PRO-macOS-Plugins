import AppKit
import Foundation
import WebKit

@main struct TitleInspectorTest {
    @MainActor static func main() async throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("plugins")
        let requested = Array(CommandLine.arguments.dropFirst())
        for plugin in requested.isEmpty ? ["audio","system"] : requested {
            let folder = root.appendingPathComponent(plugin)
            let bundle = try FileManager.default.contentsOfDirectory(at:folder,includingPropertiesForKeys:nil)
                .first { $0.pathExtension == "sdPlugin" }!
            let manifest = try JSONSerialization.jsonObject(with:Data(contentsOf:bundle.appendingPathComponent("manifest.json"))) as! [String:Any]
            let actions = manifest["Actions"] as! [[String:Any]]
            for action in actions {
                try await check(bundle.appendingPathComponent(action["PropertyInspectorPath"] as! String),
                                id:action["UUID"] as! String)
            }
            print("WebKit \(plugin): \(actions.count) per-key title controls passed")
        }
    }

    @MainActor static func check(_ file:URL, id:String) async throws {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        let inject = """
        window.events=[];window.errors=[];
        window.addEventListener('error',e=>errors.push(e.message));
        window.fetch=()=>Promise.reject(new Error('Unexpected HTTP'));
        window.WebSocket=class extends EventTarget {
          static OPEN=1;
          constructor(){super();window.ws=this;this.readyState=1;}
          send(s){events.push(JSON.parse(s));}
        }
        """
        config.userContentController.addUserScript(WKUserScript(source:inject,injectionTime:.atDocumentStart,forMainFrameOnly:true))
        let view = WKWebView(frame:NSRect(x:0,y:0,width:340,height:720),configuration:config)
        view.loadFileURL(file,allowingReadAccessTo:file.deletingLastPathComponent())
        for _ in 0..<250 {
            try await Task.sleep(nanoseconds:20_000_000)
            if !view.isLoading, view.url != nil { break }
        }
        let script = """
        (() => {
          const action='\(id)', context='test-key';
          connectElgatoStreamDeckSocket(1234,context,'register','{}',JSON.stringify({action}));
          ws.dispatchEvent(new Event('open'));
          const inbound=(appearance)=>ws.dispatchEvent(new MessageEvent('message',{data:JSON.stringify(
            {event:'didReceiveSettings',action,context,payload:{settings:{appearance}}})}));
          const tabs=document.getElementById('deck-tabs');
          tabs.querySelector('[data-tab=Advanced]').click();
          const language=document.getElementById('deck-language');
          language.value='en';
          language.dispatchEvent(new Event('change'));
          tabs.querySelector('[data-tab=Appearance]').click();
          const label=[...document.querySelectorAll('.deck-panel label')].find(l=>l.textContent.trim()==='Show title');
          const toggle=label?.querySelector('input');
          inbound({stroke:7,motion:'off'});
          if(!toggle?.checked)return 'default title not on';
          const seen=events.length;
          toggle.checked=false;
          toggle.dispatchEvent(new Event('change'));
          const changes=events.slice(seen);
          const saved=changes.find(m=>m.context===context && m.payload?.settings?.appearance?.showTitle===false);
          if(!saved || saved.payload.settings.appearance.stroke!==7)return 'title save missing or other appearance erased';
          if(!changes.some(m=>m.context===context && m.payload?.requestPreview))return 'title toggle did not request preview';
          inbound({showTitle:false});
          if(toggle.checked)return 'saved false not restored';
          language.value='ru';
          language.dispatchEvent(new Event('change'));
          if(label.textContent.trim()!=='Заголовок')return 'Russian label missing';
          inbound({showTitle:true});
          if(!toggle.checked)return 'saved true not restored';
          return errors.join(';');
        })()
        """
        let result = try await view.evaluateJavaScript(script) as? String
        guard result == "" else {
            throw NSError(domain:id,code:1,userInfo:[NSLocalizedDescriptionKey: result ?? "No JavaScript result"])
        }
    }
}

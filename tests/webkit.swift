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
        precondition(total == 41)
        print("41 inspectors and 5 weather actions OK")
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
            inbound('willDisappear',{});
          } else {
            inbound('didReceiveSettings',{settings:{}});
            if(!events.some(m=>m.event==='getSettings'))return 'no settings request';
            const tabs=document.getElementById('deck-tabs');
            if(!tabs)return 'no tabs';
            if(!action.endsWith('.media.tile')){
              tabs.querySelector('[data-tab=Appearance]').click();
              const menu=document.querySelector('.deck-panel select');
              menu.value='Nord';menu.dispatchEvent(new Event('change'));
              if(!events.some(m=>m.payload?.settings?.appearance?.theme==='Nord'))return 'theme did not save';
              if(!events.some(m=>m.payload?.requestPreview))return 'no preview request';
            }
            tabs.querySelector('[data-tab=Advanced]').click();
            const choice=document.getElementById('deck-language');
            choice.value='ru';choice.dispatchEvent(new Event('change'));
            if(!tabs.textContent.includes('Основное'))return 'Russian toggle failed';
            tabs.querySelector('[data-tab=General]').click();
          }
          return errors.join(';');
        })()
        """
        do {
            let result = try await view.evaluateJavaScript(script) as? String
            if result != "" { throw NSError(domain: action, code: 1, userInfo:[NSLocalizedDescriptionKey:result ?? "No result"]) }
        } catch {
            fputs("\(action) \(file.lastPathComponent): \((error as NSError).userInfo)\n", stderr)
            exit(1)
        }
    }
}

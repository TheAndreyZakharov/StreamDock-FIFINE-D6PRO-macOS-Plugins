import AppKit
import Foundation
import WebKit

@main struct DecorationInspectors {
    @MainActor static func main() async throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let root = URL(fileURLWithPath:CommandLine.arguments[1])
        var checked = 0
        for plugin in ["system", "battery", "audio"] {
            let parent = root.appendingPathComponent("plugins/" + plugin)
            let bundles = try FileManager.default.contentsOfDirectory(at:parent,includingPropertiesForKeys:nil)
            let bundle = bundles.first { $0.pathExtension == "sdPlugin" }!
            let manifest = try JSONSerialization.jsonObject(with:Data(contentsOf:bundle.appendingPathComponent("manifest.json"))) as! [String:Any]
            for entry in manifest["Actions"] as! [[String:Any]] {
                try await check(bundle.appendingPathComponent(entry["PropertyInspectorPath"] as! String),action:entry["UUID"] as! String)
                checked += 1
            }
        }
        precondition(checked == 14)
        print("14 shipped System/Battery/Audio inspectors: EN/RU, two independent toggles, portable appearance, restart snapshot.")
    }

    @MainActor static func check(_ file: URL, action: String) async throws {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        let bus = """
            window.sent=[];
            window.WebSocket=class extends EventTarget {
              static OPEN=1;
              constructor(){super();window.wire=this;this.readyState=1;}
              send(data){sent.push(JSON.parse(data));}
            };
            """
        config.userContentController.addUserScript(WKUserScript(source:bus,injectionTime:.atDocumentStart,forMainFrameOnly:true))
        let view = WKWebView(frame:CGRect(x:0,y:0,width:420,height:740),configuration:config)
        view.loadFileURL(file,allowingReadAccessTo:file.deletingLastPathComponent())
        for _ in 0..<250 {
            try await Task.sleep(for:.milliseconds(20))
            if view.url != nil && !view.isLoading { break }
        }
        let result = try await view.evaluateJavaScript("""
            (() => {
              const action='\(action)';
              const el=id=>document.getElementById(id);
              const field=(label)=>[...document.querySelectorAll('.deck-panel label')]
                .find(l=>l.textContent.trim()===label)?.querySelector('input[type=checkbox]');
              const appearance=()=>sent.filter(m=>m.payload?.settings?.appearance).at(-1)?.payload.settings.appearance;
              const update=(settings)=>wire.dispatchEvent(new MessageEvent('message',
                {data:JSON.stringify({event:'didReceiveSettings',context:'fixture',action,payload:{settings}})}));
              const language=value=>{el('deck-language').value=value;el('deck-language').dispatchEvent(new Event('change'));};
              const toggle=(field,value)=>{field.checked=value;field.dispatchEvent(new Event('change'));};
              connectElgatoStreamDeckSocket(3456,'fixture','register','{}',JSON.stringify({action}));
              wire.dispatchEvent(new Event('open'));
              if(!sent.some(m=>m.event==='register'))return 'registration missing';
              language('en');
              const decor=field('Show decoration'), title=field('Show title');
              if(!decor?.disabled||!title?.disabled)return 'title/decoration editable before settings callback';
              const initial={background:'#172332',size:115,motion:'experimental60',title:'Local Title'};
              update({appearance:initial});
              if(!decor?.checked||!title?.checked)return 'EN defaults missing';
              toggle(decor,false);
              if(!title.checked||appearance()?.showDecoration!==false||appearance()?.showTitle===false||
                 appearance()?.background!==initial.background||appearance()?.motion!==initial.motion)
                return 'decoration toggled title or reverted unrelated style';
              const saved=appearance();
              update({appearance:saved,uid:'fixture-private',interface:'synthetic-interface',deviceId:'fixture-private'});
              el('deck-profile-export').click();
              const profile=JSON.parse(el('deck-profile').value);
              if(profile.settings.appearance.showDecoration!==false || 'title' in profile.settings.appearance ||
                 'uid' in profile.settings || 'deviceId' in profile.settings || 'interface' in profile.settings)
                return 'portable decor lost or private settings leaked';
              language('ru');
              if(field('Декор')!==decor||field('Заголовок')!==title)return 'RU labels missing';
              toggle(title,false);
              if(appearance()?.showTitle!==false||appearance()?.showDecoration!==false) return 'title toggled decoration';
              toggle(decor,true);
              if(title.checked||appearance()?.showTitle!==false||appearance()?.showDecoration!==true)
                return 'independent controls failed while enabling decoration';
              el('deck-profile-apply').click();
              if(appearance()?.showDecoration!==false||appearance()?.title!==initial.title)
                return 'saved decoration not importable';
              update({appearance:{...initial,showTitle:false,showDecoration:false}});
              if(title.checked||decor.checked)return 'saved selections not restored';
              update({appearance:{showTitle: true,showDecoration:0}});
              if(!title.checked||!decor.checked)return 'nonboolean overrides decoration default';
              update({appearance:{}});
              if(!title.checked||!decor.checked)return 'unchanged default failed';
              return 'ok';
            })()
            """)
        precondition(result as? String == "ok", "\(action): \(result ?? "no WebKit result")")
    }
}

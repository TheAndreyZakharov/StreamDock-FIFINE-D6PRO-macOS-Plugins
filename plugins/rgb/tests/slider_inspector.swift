import AppKit
import Foundation
import WebKit

@main struct Inspector {
    @MainActor static func main() async throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let file = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("plugins/rgb/com.theandreyzakharov.fifine.rgb.sdPlugin/inspector/index.html")
        for locale in ["en-US", "ru-RU"] {
            for kind in ["preset", "effect", "brightness", "toggle"] {
                let config = WKWebViewConfiguration()
                config.websiteDataStore = .nonPersistent()
                let injected = "Object.defineProperty(navigator,'language',{value:'\(locale)'});\n" + transport
                config.userContentController.addUserScript(WKUserScript(source: injected,
                    injectionTime: .atDocumentStart, forMainFrameOnly: true))
                let view = WKWebView(frame: CGRect(x: 0, y: 0, width: 340, height: 620), configuration: config)
                view.loadFileURL(file, allowingReadAccessTo: file.deletingLastPathComponent())
                for _ in 0..<200 {
                    try await Task.sleep(nanoseconds: 20_000_000)
                    if !view.isLoading && view.url != nil { break }
                }
                let result = try await view.evaluateJavaScript("(() => {const kind='\(kind)';\n\(checks)})()")
                precondition(result as? String == "ok", "\(kind) \(locale): \(String(describing: result))")
            }
        }
        print("RGB inspector: all four actions in EN/RU, values, static-mode disabling, correct SDK patches")
    }

    static let transport = #"""
    window.outbox = [];
    window.WebSocket = class extends EventTarget {
      static OPEN=1;
      constructor(){super();this.readyState=1;window.ws=this;}
      send(message){outbox.push(JSON.parse(message));}
      close(){}
    };
    """#

    static let checks = #"""
    const id = x => document.getElementById(x);
    const action='com.theandreyzakharov.fifine.rgb.'+kind;
    const inEvent=(event,payload)=>ws.dispatchEvent(new MessageEvent('message',{data:
      JSON.stringify({event,action,context:'selected-key',payload})}));
    const change=(field,value,type='change')=>{
      id(field).value=String(value); id(field).dispatchEvent(new Event(type));
    };
    const edits=()=>outbox.filter(m=>m.payload?.settings);
    const patch=()=>edits().at(-1)?.payload.settings;
    const custom=kind==='preset'||kind==='effect';
    connectElgatoStreamDeckSocket(1234,'registration','register','{}',JSON.stringify({action,context:'selected-key'}));
    ws.dispatchEvent(new Event('open'));
    if(!id('speed').disabled||!id('brightness').disabled||!id('value').disabled) return 'changed unknown settings';
    change('brightness',5);
    if(edits().length) return 'sent settings before handshake';
    inEvent('didReceiveSettings',{settings:{effect:'solid',brightnessMode:'cycle',speed:73}});
    if(id('presetBrightnessField').hidden===custom||id('speedField').hidden===custom) return 'wrong preset/effect fields';
    if(custom){
      if(!id('speed').disabled||id('brightness').disabled||id('speedReadout').textContent!=='73%') return 'solid-state controls';
      if(id('speedHint').textContent!==(document.documentElement.lang==='ru'?
        'Скорость можно менять только у анимированных эффектов.':'Speed is only available for animated effects.')) return 'static speed hint not localized';
      change('effect','wave');
      if(id('speed').disabled||patch()?.effect!=='wave') return 'animated speed not editable';
      change('brightness',0,'input');
      if(id('brightnessReadout').textContent!=='0%'||patch()?.brightness!==undefined) return 'drag feedback or premature write';
      change('brightness',0);
      if(patch()?.brightness!==0||edits().at(-1).context!=='registration') return 'zero brightness lost';
      change('brightness',100);
      if(patch()?.brightness!==100) return 'max brightness lost';
      change('speed',1);
      if(patch()?.speed!==1) return 'slow endpoint lost';
      change('speed',100);
      if(patch()?.speed!==100) return 'fast endpoint lost';
      change('effect','off');
      if(!id('speed').disabled||!id('brightness').disabled) return 'inapplicable Off sliders editable';
      const count=edits().length;
      change('speed',22);
      if(edits().length!==count) return 'disabled slider wrote state';
      inEvent('sendToPropertyInspector',{settingsNote:'saved'});
      if(!/Press this key|Нажмите клавишу/.test(id('settingsNote').textContent)) return 'saved hint missing';
      inEvent('sendToPropertyInspector',{settingsNote:'applied'});
      if(!/Applied|Применено/.test(id('settingsNote').textContent)) return 'live hint missing';
    }
    if(kind==='brightness'){
      if(!id('valueField').hidden||id('stepField').hidden) return 'cycle should expose step only';
      change('brightnessMode','set');
      if(id('valueField').hidden||id('value').disabled||!id('stepField').hidden) return 'set should expose level only';
      change('value',12);
      if(patch()?.value!==12||id('valueReadout').textContent!=='12%') return 'set level not saved';
    }
    return 'ok';
    """#
}

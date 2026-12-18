import AppKit
import Foundation
import WebKit

@main struct CalendarInspectorTest {
    @MainActor static func main() async throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let bundle = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        let file = bundle.appendingPathComponent("inspector/index.html")
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        config.userContentController.addUserScript(WKUserScript(source: """
            window.sent=[]; window.mainErrors=[];
            window.addEventListener('error', e=>mainErrors.push(e.message));
            window.WebSocket=class extends EventTarget {
                static OPEN=1;
                constructor(){ super(); window.mock=this; this.readyState=1; }
                send(text){ sent.push(JSON.parse(text)); }
            };
        """, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        let web = WKWebView(frame: CGRect(x:0,y:0,width:340,height:720), configuration: config)
        web.loadFileURL(file, allowingReadAccessTo:file.deletingLastPathComponent())
        for _ in 0..<250 {
            try await Task.sleep(nanoseconds:20_000_000)
            if !web.isLoading, web.url != nil { break }
        }
        let result = try await web.evaluateJavaScript("""
          (() => {
            const id='com.theandreyzakharov.fifine.calendar.overview', context='calendar-fixture';
            connectElgatoStreamDeckSocket(1234,context,'registerPropertyInspector','{}',JSON.stringify({action:id}));
            mock.dispatchEvent(new Event('open'));
            const inject=(event,payload)=>mock.dispatchEvent(new MessageEvent('message',{
              data:JSON.stringify({event,context,action:id,payload})
            }));
            const by=id=>document.getElementById(id), changed=e=>e.dispatchEvent(new Event('change'));
            by('deck-language').value='en'; changed(by('deck-language'));
            const layout=by('overviewMode'), label=()=>layout.querySelector('[value=timeline]').textContent.trim();
            if(label()!=='Today and tomorrow timeline')return 'missing timeline in English';
            inject('didReceiveSettings',{settings:{todayMode:'remaining',allDay:false,content:'tasks',eventSources:['gone']}});
            if(by('todayMode').value!=='remaining'||by('allDay').checked)return 'explicit legacy filters changed';
            layout.value='timeline';changed(layout);
            if(sent.at(-1)?.payload?.settings?.overviewMode!=='timeline')return 'timeline did not save';
            if(by('timelineNote').hidden||!by('contentRow').hidden||!by('reminderSourcesRow').hidden)return 'wrong timeline controls';
            inject('didReceiveSettings',{settings:{overviewMode:'days',eventSources:['gone']}});
            if(by('todayMode').value!=='total'||!by('allDay').checked)return 'wrong new defaults';
            const fake={eventsAuthorized:true,eventsState:'ready',eventScope:'selectionMissing',
              eventSources:[{id:'new',name:'Fixture source',color:'#009944'}]};
            inject('sendToPropertyInspector',fake);
            if(!by('eventsStatus').textContent.startsWith('Saved calendars are unavailable'))return 'missing stale source warning';
            if(by('eventSources').querySelector('input').checked)return 'a new calendar silently replaced saved selection';
            const before=sent.length;
            by('allEventSources').click();
            if(sent.length!==before+1||sent.at(-1).payload.settings.eventSources!==null)return 'explicit recovery did not clear selection';
            inject('sendToPropertyInspector',{eventsState:'denied',eventScope:'denied'});
            if(!by('allowEvents').hidden||!by('permissionStatus').textContent.includes('Full Access'))return 'wrong settings recovery';
            inject('sendToPropertyInspector',{eventsState:'notDetermined',eventScope:'notDetermined'});
            if(by('allowEvents').hidden)return 'missing explicit grant action';
            by('allowEvents').click();
            if(sent.at(-1)?.payload?.requestEvents!==true)return 'no permission command';
            by('deck-language').value='ru';changed(by('deck-language'));
            if(label()==='Today and tomorrow timeline'||by('eventsStatus').textContent==='Calendar access needed')return 'Russian locale missing';
            if(mainErrors.length)return mainErrors.join('; ');
            mock.dispatchEvent(new Event('close'));
            return 'ok';
          })()
        """) as? String
        if result != "ok" {
            fputs("Calendar inspector: \(result ?? "no result")\n", stderr)
            exit(1)
        }
        print("Calendar inspector: actual WebKit save/restore, truthful statuses, explicit permissions and EN/RU passed.")
    }
}

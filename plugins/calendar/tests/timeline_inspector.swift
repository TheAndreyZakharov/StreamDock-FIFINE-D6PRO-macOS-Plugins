import AppKit
import Foundation
import WebKit

@main struct CalendarInspectorTest {
    @MainActor static func main() async throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let bundle = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        let manifest = try JSONSerialization.jsonObject(with: Data(contentsOf: bundle.appendingPathComponent("manifest.json"))) as! [String: Any]
        for action in manifest["Actions"] as! [[String: Any]] {
            try await check(bundle.appendingPathComponent("inspector/index.html"), action: action["UUID"] as! String)
        }
        print("Calendar inspector: all five EN/RU actions, four grid ranges, independent decoration, and explicit permission checks passed in WebKit.")
    }

    @MainActor static func check(_ file: URL, action: String) async throws {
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
            const id='\(action)', context='calendar-fixture';
            connectElgatoStreamDeckSocket(1234,context,'registerPropertyInspector','{}',JSON.stringify({action:id}));
            mock.dispatchEvent(new Event('open'));
            const inject=(event,payload)=>mock.dispatchEvent(new MessageEvent('message',{
              data:JSON.stringify({event,context,action:id,payload})
            }));
            const by=id=>document.getElementById(id), changed=e=>e.dispatchEvent(new Event('change'));
            if(sent.some(m=>m.payload?.refresh)||!sent.some(m=>m.payload?.requestStatus))
              return 'opening the inspector refreshed EventKit';
            by('refresh').click();
            if(sent.at(-1)?.payload?.refresh!==true)return 'explicit Refresh missing';
            by('deck-language').value='en'; changed(by('deck-language'));
            inject('didReceiveSettings',{settings:{}});
            document.querySelector('#deck-tabs [data-tab=Appearance]').click();
            const title=by('deck-show-title'), decoration=by('deck-show-decoration');
            if(!title?.checked||!decoration?.checked||!title.getClientRects().length||!decoration.getClientRects().length)return 'title or decor is hidden/default off';
            const appearance=()=>sent.filter(m=>m.payload?.settings?.appearance).at(-1)?.payload?.settings?.appearance;
            decoration.click();
            if(decoration.checked||!title.checked||appearance()?.showDecoration!==false||appearance()?.showTitle===false)
              return 'decor undid title';
            title.click();
            if(decoration.checked||title.checked||appearance()?.showDecoration!==false||appearance()?.showTitle!==false)
              return 'title undid decor';
            inject('didReceiveSettings',{settings:{appearance:{showTitle:false,showDecoration:true}}});
            if(title.checked||!decoration.checked)return 'title/decor did not restore';
            by('deck-language').value='ru';changed(by('deck-language'));
            if(decoration.parentElement.textContent.trim()!=='Декор')return 'Russian decoration missing';
            by('deck-language').value='en';changed(by('deck-language'));
            document.querySelector('#deck-tabs [data-tab=General]').click();
            if(!id.endsWith('.overview')) {
              if(!by('timelineRangeRow').hidden)return 'non-overview exposes timeline range';
              if(mainErrors.length)return mainErrors.join('; ');
              mock.dispatchEvent(new Event('close'));
              return 'ok';
            }
            const layout=by('overviewMode'), range=by('timelineRange'), label=()=>layout.querySelector('[value=timeline]').textContent.trim();
            if(label()!=='Micro Calendar'||!by('timelineRangeRow').hidden)return 'missing or mislocated Micro Calendar in English';
            inject('didReceiveSettings',{settings:{todayMode:'remaining',allDay:false,content:'tasks',eventSources:['gone']}});
            if(by('todayMode').value!=='remaining'||by('allDay').checked)return 'explicit legacy filters changed';
            layout.value='timeline';changed(layout);
            if(sent.at(-1)?.payload?.settings?.overviewMode!=='timeline')return 'timeline did not save';
            if(by('timelineNote').hidden||by('timelineRangeRow').hidden||!by('contentRow').hidden||!by('reminderSourcesRow').hidden)return 'wrong timeline controls';
            if(range.value!=='twoDays')return 'legacy range not restored';
            for(const value of ['today','tomorrow','twoDays','week']){
              range.value=value;changed(range);
              if(sent.at(-1)?.payload?.settings?.timelineRange!==value)return 'range did not save: '+value;
            }
            inject('didReceiveSettings',{settings:{overviewMode:'timeline',timelineRange:'tomorrow'}});
            if(range.value!=='tomorrow')return 'saved range did not restore';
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
            inject('sendToPropertyInspector',{eventsState:'ready',eventScope:'ready',eventsStale:true,
              eventsReadAt:1800000000,eventsAuthorized:true,remindersState:'ready',reminderScope:'ready',
              remindersStale:true,remindersReadAt:1799999900});
            if(by('eventsChecked').hidden||!by('eventsChecked').textContent||
              !by('eventsStatus').textContent.startsWith('Showing last successful')||by('remindersChecked').hidden)
              return 'last successful scope checks not visible';
            inject('sendToPropertyInspector',{eventsState:'denied',eventScope:'denied'});
            if(!by('allowEvents').hidden||!by('permissionStatus').textContent.includes('Full Access'))return 'wrong settings recovery';
            inject('sendToPropertyInspector',{eventsState:'notDetermined',eventScope:'notDetermined'});
            if(by('allowEvents').hidden)return 'missing explicit grant action';
            by('allowEvents').click();
            if(sent.at(-1)?.payload?.requestEvents!==true)return 'no permission command';
            by('deck-language').value='ru';changed(by('deck-language'));
            if(label()==='Micro Calendar'||range.querySelector('[value=week]').textContent==='Current calendar week'||
              by('eventsStatus').textContent==='Calendar access needed')return 'Russian locale missing';
            if(mainErrors.length)return mainErrors.join('; ');
            mock.dispatchEvent(new Event('close'));
            return 'ok';
          })()
        """) as? String
        if result != "ok" {
            fputs("Calendar inspector \(action): \(result ?? "no result")\n", stderr)
            exit(1)
        }
    }
}

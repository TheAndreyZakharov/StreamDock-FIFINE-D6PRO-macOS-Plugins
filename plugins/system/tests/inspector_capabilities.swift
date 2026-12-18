import AppKit
import Foundation
import WebKit

// Run the shipped inspector in WebKit with just the SDK transport replaced.
@main struct SystemInspectorCapabilities {
    @MainActor static func main() async throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let file = URL(fileURLWithPath: CommandLine.arguments[1])
        for mode in ["metric", "graph", "overview", "carousel"] {
            try await check(file, mode)
        }
        print("System inspector capabilities: all four shipped pages in WebKit passed.")
    }

    @MainActor static func check(_ file: URL, _ mode: String) async throws {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        config.userContentController.addUserScript(WKUserScript(source: """
            window.sent = [];
            window.WebSocket = class extends EventTarget {
              static OPEN = 1;
              constructor() { super(); window.wire = this; this.readyState = 1; }
              send(data) { sent.push(JSON.parse(data)); }
              close() { this.readyState = 3; this.dispatchEvent(new Event('close')); }
            };
            """, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        let view = WKWebView(frame: CGRect(x:0, y:0, width:370, height:740), configuration:config)
        view.loadFileURL(file, allowingReadAccessTo:file.deletingLastPathComponent())
        for _ in 0..<250 {
            try await Task.sleep(for:.milliseconds(20))
            if view.url != nil && !view.isLoading { break }
        }
        let result = try await view.evaluateJavaScript("""
            (() => {
              const mode = '\(mode)', multiple = mode === 'overview' || mode === 'carousel';
              const action = 'com.theandreyzakharov.fifine.system.' + mode;
              const data = { metric: 'cpuTemp', metrics: ['cpuTemp', 'ram', 'temperature'], interface: 'en99' };
              const ids = ['cpu', 'ram', 'thermal', 'charging', 'load', 'uptime'];
              const savedSets = () => sent.filter(m => m.event === 'sendToPlugin' && m.payload.settings);
              const eq = (a,b) => JSON.stringify(a) === JSON.stringify(b);
              const on = (s,event,payload) => s.dispatchEvent(new MessageEvent('message',
                 {data:JSON.stringify({event,payload})}));
              const connect = () => {
                connectElgatoStreamDeckSocket(1337,'key','register','{}',JSON.stringify({action}));
                wire.dispatchEvent(new Event('open'));
                if (!sent.some(m => m.payload?.request === 'metrics')) throw Error('missing capability request');
                return wire;
              };
              const el = document.getElementById.bind(document);
              const candidates = () => [...el('metric').options].filter(x => !x.disabled).map(x => x.value);
              const checks = box => [...el(box).querySelectorAll('input')];
              const toggle = (box,id,state) => {
                const control = checks(box).find(x => x.value === id);
                control.checked = state;
                control.dispatchEvent(new Event('change'));
              };
              const reply = (available, now = available, s = wire) => on(s,'sendToPropertyInspector',
                 {availableMetrics: available, liveMetrics: now, interfaces:['en0']});
              const ch = connect();
              // The probe and saved preferences may arrive in either order.
              if (mode === 'graph' || mode === 'carousel') reply(ids);
              else on(ch,'didReceiveSettings',{settings:data});
              if (!el('metric').disabled || savedSets().length) return 'edited before SDK handshake';
              if (mode === 'graph' || mode === 'carousel') on(ch,'didReceiveSettings',{settings:data});
              else reply(ids);
              if (savedSets().length || el('interface').value !== 'en99') return 'saved choice rewritten';
              if (candidates().includes('cpuTemp') || candidates().includes('temperature'))
                return 'unsupported newly selectable';
              if (el('metric').value !== 'cpuTemp' || !el('metric').selectedOptions[0].disabled)
                return 'saved standalone binding lost';
              if (multiple) {
                if (!eq(checks('savedMetrics').map(x=>x.value),['cpuTemp','temperature']) ||
                    checks('metrics').some(x=>x.value === 'cpuTemp')) return 'unavailable choices not separated';
                toggle('metrics','thermal',true);
                toggle('metrics','charging',true);
                toggle('metrics','load',true);
                toggle('metrics','uptime',true);
                const last = savedSets().at(-1).payload.settings.metrics;
                const expected = ['cpuTemp','ram','temperature','thermal','charging','load'];
                if (mode === 'carousel') expected.push('uptime');
                if (!eq(last,expected)) return 'available-slot cap dropped saved choice or counted hidden metrics';
                toggle('savedMetrics','temperature',false);
                if (savedSets().at(-1).payload.settings.metrics.includes('temperature'))
                  return 'explicit unavailable removal failed';
              }
              const writes = savedSets().length;
              reply([...ids,'cpuTemp']);
              reply([...ids,'cpuTemp'],ids); // After being seen: currently missing.
              if (!candidates().includes('cpuTemp') || el('metric').value !== 'cpuTemp' ||
                  savedSets().length !== writes) return 'temporary absence removed picker selection';
              const next = connect();
              on(ch,'didReceiveSettings',{settings:{metric:'gpuPeak'}});
              reply(['gpuPeak'],['gpuPeak'],ch);
              if (!el('metric').disabled || candidates().length) return 'stale socket altered settings';
              on(next,'didReceiveSettings',{settings:data});
              reply(ids);
              if (el('metric').value !== 'cpuTemp' || savedSets().length !== writes)
                return 'reconnect changed saved metric';
              return 'ok';
            })()
            """)
        precondition(result as? String == "ok", "\(mode): \(result ?? "no result")")
    }
}

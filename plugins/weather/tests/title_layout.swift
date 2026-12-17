import AppKit
import Foundation
import WebKit

// Run from the checkout root. Exercise both bundled inspectors and the real
// 126px Weather canvas with an in-memory host and synthetic offline readings.
@main struct TitleLayout {
    @MainActor static func main() async throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        for (family, actions) in [
            ("activity", ["time", "application", "goal", "graph", "control"]),
            ("weather", ["current", "metric", "forecast", "overview", "carousel"])
        ] {
            let bundle = root.appendingPathComponent("plugins/\(family)/com.theandreyzakharov.fifine.\(family).sdPlugin")
            for action in actions {
                let uuid = "com.theandreyzakharov.fifine.\(family).\(action)"
                try await run(bundle.appendingPathComponent("inspector/index.html"), uuid, inspector)
                if family == "weather" {
                    try await run(bundle.appendingPathComponent("plugin/index.html"), uuid, canvas)
                }
            }
        }
        print("All ten bundled Appearance checkboxes and all five Weather canvas actions passed")
    }

    @MainActor static func run(_ page: URL, _ uuid: String, _ body: String) async throws {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        config.userContentController.addUserScript(WKUserScript(source: transport,
            injectionTime: .atDocumentStart, forMainFrameOnly: true))
        let view = WKWebView(frame: NSRect(x: 0, y: 0, width: 340, height: 700), configuration: config)
        view.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
        for _ in 0..<200 {
            try await Task.sleep(nanoseconds: 20_000_000)
            if !view.isLoading && view.url != nil { break }
        }
        let result = try await view.evaluateJavaScript("(() => { const action = '\(uuid)'; \(body) })()")
        precondition(result as? String == "ok", "\(uuid): \(String(describing: result))")
    }

    static let transport = #"""
    window.events = [];
    window.fetch = () => { throw new Error('Offline fixture does not fetch'); };
    window.WebSocket = class extends EventTarget {
      static OPEN = 1;
      constructor() { super(); this.readyState = 1; window.ws = this; }
      send(data) { events.push(JSON.parse(data)); }
    };
    window.inbound = (context, action, event, payload = {}) =>
      ws.dispatchEvent(new MessageEvent('message', { data: JSON.stringify({context, action, event, payload}) }));
    """#

    static let inspector = #"""
    connectElgatoStreamDeckSocket(1234, 'a', 'register', '{}', JSON.stringify({action}));
    ws.dispatchEvent(new Event('open'));
    inbound('a', action, 'didReceiveSettings', {settings: {}});
    document.querySelector('[data-tab=Appearance]').click();
    const toggle = [...document.querySelectorAll('.deck-panel label')]
      .find(node => ['Show title', 'Заголовок'].includes(node.textContent.trim()))?.querySelector('input');
    if (!toggle?.checked) return 'missing toggle or not default on';
    toggle.click();
    const change = events.findLast(m => m.event === 'sendToPlugin' && m.payload?.settings?.appearance);
    if (change?.context !== 'a' || change.payload.settings.appearance.showTitle !== false) return 'checkbox did not send false for this key';
    inbound('a', action, 'didReceiveSettings', {settings: change.payload.settings});
    if (toggle.checked) return 'saved setting did not restore';
    inbound('a', action, 'didReceiveSettings', {settings: {}});
    if (!toggle.checked) return 'key with no saved override is not default on';
    return 'ok';
    """#

    static let canvas = #"""
    const mode = action.split('.').at(-1);
    const send = (id, event, payload) => inbound(id, action, event, payload);
    const image = id => events.findLast(m => m.event === 'setImage' && m.context === id)?.payload.image;
    const preview = id => {
      send(id, 'sendToPlugin', {requestPreview: true});
      return events.findLast(m => m.context === id && m.payload?.keyPreview)?.payload.keyPreview;
    };
    const assert = (ok, error) => { if (!ok) throw new Error(error); };
    const trace = [];
    const fill = ctx.fillText.bind(ctx);
    ctx.fillText = (value, x, y, width) => {
      const actual = ctx.measureText(value);
      trace.push({value, x, y, font: parseFloat(ctx.font.split('px')[0].split(' ').at(-1)),
        left: x - Math.min(width/2, actual.actualBoundingBoxLeft),
        right: x + Math.min(width/2, actual.actualBoundingBoxRight),
        top: y - actual.actualBoundingBoxAscent, bottom: y + actual.actualBoundingBoxDescent});
      fill(value, x, y, width);
    };
    const inspect = () => {
      trace.length = 0;
      assert(preview('a') === image('a'), 'preview disagrees with key image');
      for (const [i, line] of trace.entries()) {
        assert(line.left >= 4 && line.right <= 122 && line.top >= 0 && line.bottom < 126, 'text outside face: ' + JSON.stringify(line));
        if (!line.value) continue;
        for (const other of trace.slice(i + 1).filter(item => item.value)) {
          assert(line.right < other.left || line.left > other.right || line.bottom < other.top || line.top > other.bottom,
            'overlapping labels: ' + line.value + ' and ' + other.value);
        }
      }
      return trace.map(item => item.value);
    };
    connectElgatoStreamDeckSocket(1234, 'test', 'register');
    ws.dispatchEvent(new Event('open'));
    assert(canvas.width === 126 && canvas.height === 126, 'not actual key size');
    const settings = {city: 'FIXTURE PLACE', appearance: {motion: 'off'}, metric: 'condition',
      unit: 'fahrenheit', dayOffset: 0};
    for (const id of ['a','b']) send(id,'willAppear',{ settings });
    const emptyTitled = image('a');
    send('a', 'sendToPlugin', {settings: {appearance: {...settings.appearance, title: 'CUSTOM TITLE', showTitle: false}}});
    const saved = events.findLast(m => m.event === 'setSettings' && m.context === 'a')?.payload;
    assert(saved?.appearance.showTitle === false && saved.city === settings.city, 'toggle was not persisted with location');
    assert(image('b') === emptyTitled && image('a') !== emptyTitled, 'empty layout was not isolated per key');
    assert(inspect().join() === 'SET CITY', 'fallback title did not hide');
    const emptyTitleless = image('a');
    send('a', 'willDisappear');
    send('a', 'willAppear', {settings: saved});
    assert(image('a') === emptyTitleless, 'saved layout was not restored');
    const weather = {
      current: {temperature_2m: -27, weather_code: 67, is_day: 1, relative_humidity_2m: 100,
        wind_speed_10m: 104, precipitation: 12.5},
      daily: {time: Array.from({length:7}, (_, i) => '2026-01-0' + (i+1)),
        temperature_2m_max: [-17,-20,-19,-14,-12,-11,-11], temperature_2m_min: [-30,-36,-25,-24,-19,-16,-14],
        precipitation_probability_max: [100,98,97,96,94,98,99], weather_code: [75,95,65,67,3,80,99]}
    };
    for (const id of ['a', 'b']) {
      const state = instances.get(id); state.snapshot = weather; state.status = '';
      draw(id);
    }
    const original = image('b');
    send('b', 'didReceiveSettings', {settings: {appearance: {motion: 'off', showTitle: true}}});
    assert(image('b') === original, 'explicit true must render same as default');
    assert(image('a') !== original && !inspect().includes('CUSTOM TITLE'), 'titled layout still visible');
    const restore = image('a');
    send('a', 'didReceiveSettings', {settings: {appearance: {...saved.appearance, title: 'DIFFERENT TITLE'}}});
    assert(image('a') === restore, 'changing a hidden title alters the image');
    send('a', 'didReceiveSettings', {settings: {appearance: {...saved.appearance, size: 120}}});
    inspect();

    if (mode === 'metric') {
      for (const [code, names] of [[67,['FREEZING','RAIN']],[1,['PARTLY','CLOUDY']],[75,['HEAVY','SNOW']],[99,['HAIL']]]) {
        weather.current.weather_code = code; draw('a');
        assert(names.every(word => inspect().includes(word)), 'severe condition label lost');
      }
      weather.current.weather_code = undefined; draw('a');
      assert(inspect().includes('—'), 'missing metric value lost');
      weather.current.weather_code = 67;
    }
    if (mode === 'forecast') {
      for (let offset = 0; offset < 7; offset++) {
        const expected = [ 'TODAY', 'TOMORROW', ...weather.daily.time.slice(2).map(day => day.slice(5)) ][offset];
        assert(inspect().includes(expected), 'missing forecast date ' + offset);
        send('a', 'keyUp');
      }
      weather.daily.time = [];
      send('a', 'didReceiveSettings', {settings:{dayOffset:6}});
      assert(inspect().includes('DAY 7'), 'missing forecast date placeholder');
    }
    if (mode === 'carousel') {
      for (const label of ['-17°', 'HUMIDITY', 'TOMORROW', 'WIND']) {
        assert(inspect().includes(label), 'carousel view lost: ' + label);
        send('a', 'keyUp');
      }
    }
    for (const status of ['STALE','OFFLINE','TIMEOUT']) {
      const state = instances.get('a');
      state.status = status;
      if (status !== 'STALE') state.snapshot = null;
      state.settings.appearance.size = 120;
      draw('a');
      assert(inspect().includes(status), 'weather status suppressed: ' + status);
    }
    return 'ok';
    """#
}

import AppKit
import Foundation
import WebKit

// Run from the checkout root. Exercise bundled EN/RU inspectors and the real
// 126px Weather canvas with an in-memory host and synthetic offline readings.
@main struct TitleLayout {
    @MainActor static func main() async throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        for (family, actions) in [
            ("activity", ["time", "application", "goal", "graph", "control"]),
            ("weather", ["current", "metric", "forecast", "overview", "carousel"]),
            ("rgb", ["toggle", "preset", "effect", "brightness"])
        ] {
            let bundle = root.appendingPathComponent("plugins/\(family)/com.theandreyzakharov.fifine.\(family).sdPlugin")
            for action in actions {
                let uuid = "com.theandreyzakharov.fifine.\(family).\(action)"
                for locale in ["en-US", "ru-RU"] {
                    try await run(bundle.appendingPathComponent("inspector/index.html"), uuid, inspector, locale)
                }
                if family == "weather" {
                    try await run(bundle.appendingPathComponent("plugin/index.html"), uuid, canvas)
                }
            }
        }
        print("14 bundled EN/RU inspectors and all five Weather canvas actions passed")
    }

    @MainActor static func run(_ page: URL, _ uuid: String, _ body: String, _ locale: String = "en-US") async throws {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        let language = "Object.defineProperty(navigator, 'language', {value:'\(locale)'});"
        config.userContentController.addUserScript(WKUserScript(source: language + "\n" + transport,
            injectionTime: .atDocumentStart, forMainFrameOnly: true))
        let view = WKWebView(frame: NSRect(x: 0, y: 0, width: 340, height: 700), configuration: config)
        view.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
        for _ in 0..<200 {
            try await Task.sleep(nanoseconds: 20_000_000)
            if !view.isLoading && view.url != nil { break }
        }
        let result = try await view.evaluateJavaScript("(() => { const action = '\(uuid)'; \(body) })()")
        precondition(result as? String == "ok", "\(uuid) \(locale): \(String(describing: result))")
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
    const title = document.getElementById('deck-show-title');
    const decoration = document.getElementById('deck-show-decoration');
    const label = input => input?.closest('label')?.textContent.trim();
    const ru = navigator.language === 'ru-RU';
    if (label(title) !== (ru ? 'Заголовок' : 'Show title')) return 'incorrect title localization';
    if (label(decoration) !== (ru ? 'Декор' : 'Show decoration')) return 'incorrect decoration localization';
    const saved = () => events.findLast(m => m.event === 'sendToPlugin' && m.payload?.settings?.appearance);
    if (!title.checked || !decoration.checked) return 'missing defaults';
    decoration.click();
    if (saved()?.context !== 'a' || saved()?.payload.settings.appearance.showDecoration !== false ||
        saved()?.payload.settings.appearance.showTitle === false || !title.checked) return 'decoration changed title';
    title.click();
    if (saved()?.payload.settings.appearance.showTitle !== false ||
        saved()?.payload.settings.appearance.showDecoration !== false) return 'title changed decoration';
    inbound('a', action, 'didReceiveSettings', {settings: saved().payload.settings});
    if (title.checked || decoration.checked) return 'saved settings did not restore';
    decoration.click();
    if (saved()?.payload.settings.appearance.showDecoration !== true ||
        saved()?.payload.settings.appearance.showTitle !== false) return 'decoration cannot re-enable independently';
    inbound('a', action, 'didReceiveSettings', {settings: {}});
    if (!title.checked || !decoration.checked) return 'key with no saved override is not default on';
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

    send('b', 'willDisappear');
    const state = instances.get('a');
    state.status = 'STALE';
    state.snapshot = weather;
    weather.daily.time = Array.from({length:7}, (_, i) => '2026-01-0' + (i+1));
    weather.current.pressure_msl = 1040;
    send('a', 'didReceiveSettings', {settings:{dayOffset:1, metric:'condition', appearance:
      {showTitle:true, showDecoration:true, title:'CUSTOM TITLE', motion:'experimental60'}}});
    assert(reduced?.matches || animation !== null, 'decorated Weather did not animate');
    let artwork = 0;
    for (const op of ['arc','stroke']) {
      const original = ctx[op].bind(ctx);
      ctx[op] = (...args) => { artwork++; original(...args); };
    }
    const faces = [];
    for (const title of [true, false]) {
      for (const decoration of [true, false]) {
        artwork = 0;
        send('a', 'sendToPlugin', {settings: {appearance:
          {showTitle:title, showDecoration:decoration, title:'CUSTOM TITLE', size:120,
           motion:decoration ? 'off' : 'experimental60'}}});
        const saved = events.findLast(m => m.event === 'setSettings' && m.context === 'a').payload;
        faces.push(image('a'));
        assert(saved.appearance.showTitle === title && saved.appearance.showDecoration === decoration,
          'combinations were not persisted');
        assert((artwork > 0) === decoration, 'decoration toggle did not remove artwork');
        if (!decoration) {
          assert(animation === null && refreshHz === 0, 'cosmetic animation is still running');
          const labels = inspect();
          assert(labels.includes('CUSTOM TITLE') === title && labels.includes('STALE'), 'title and weather status not independent');
          if (mode === 'metric') {
            send('a', 'didReceiveSettings', {settings:{metric:'pressure'}});
            const readings = inspect();
            assert(readings.includes('1040') && readings.includes('hPa'), 'measurement or units lost');
            send('a', 'didReceiveSettings', {settings:{metric:'condition'}});
          }
          if (mode === 'current' || mode === 'forecast' || mode === 'carousel') {
            assert(labels.some(l => ['FREEZING RAIN', 'STORM'].includes(l)), 'written condition lost with icon');
          }
        }
      }
    }
    assert(new Set(faces).size === 4, 'title/decoration settings do not yield four distinct layouts');
    if (mode === 'carousel') {
      const labels = [];
      for (let index = 0; index < 4; index++) {
        labels.push(...inspect());
        send('a', 'keyUp');
      }
      for (const name of ['FREEZING RAIN','HUMIDITY','TOMORROW','WIND'])
        assert(labels.includes(name), 'carousel no longer rotates: '+name);
    }
    const bare = events.findLast(m => m.event === 'setSettings' && m.context === 'a').payload;
    send('a', 'willDisappear');
    send('a','willAppear',{settings:bare});
    assert(!moving(instances.get('a')) && inspect().join() === 'SET CITY', 'persisted bare mode lost on reopen');
    return 'ok';
    """#
}

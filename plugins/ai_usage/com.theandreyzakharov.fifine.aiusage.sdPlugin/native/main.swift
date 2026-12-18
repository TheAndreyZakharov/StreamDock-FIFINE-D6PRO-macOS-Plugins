import AppKit
import CoreText
import Foundation

private let prefix = "com.theandreyzakharov.fifine.aiusage."
private let actions: Set<String> = ["dual", "single", "countdown", "overview"]

struct UsageKey {
    var action: String
    var settings: [String: Any]
    var exactTime = false
    var pressedAt: Date?
}

final class UsagePlugin: NSObject, URLSessionWebSocketDelegate {
    private let uuid: String
    private let registerEvent: String
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private let frames = FrameQueue()
    private lazy var motion = KeyMotion(frames, socket)
    private var style = KeyStyle()
    private var contexts: [String: UsageKey] = [:]
    private var inspectorContexts: Set<String> = []
    private var client: CodexUsageClient!

    #if FIFINE_CODEX_LAYOUT_TEST
    private let startedAt = Date()
    private let fixture: [String: Any]? = {
        guard DeckRuntime.isolated != nil,
              let raw = ProcessInfo.processInfo.environment["FIFINE_CODEX_LAYOUT_FIXTURE"],
              raw.utf8.count <= 8_192 else { return nil }
        return try? JSONSerialization.jsonObject(with: Data(raw.utf8)) as? [String: Any]
    }()
    private let fixtureExecutable: String? = {
        guard DeckRuntime.isolated != nil else { return nil }
        let path = DeckRuntime.home.appendingPathComponent("fixture-codex").path
        return FileManager.default.isExecutableFile(atPath:path) ? path : nil
    }()
    private var fixtureClock: Date {
        (fixture?["_fixtureNow"] as? Double).map(Date.init(timeIntervalSince1970:)) ?? startedAt
    }
    private var fixtureUpdatedAt: Date {
        fixtureClock.addingTimeInterval(-(fixture?["_fixtureAgeSeconds"] as? Double ?? 0))
    }
    private lazy var fixtureUsage = fixture.flatMap { UsageSnapshot(result:$0,now:fixtureUpdatedAt) }
    private lazy var fixtureReset = fixture.flatMap { ResetCountdownSnapshot(result:$0,now:fixtureUpdatedAt) }
    #endif

    private var snapshot: UsageSnapshot? {
        #if FIFINE_CODEX_LAYOUT_TEST
        if DeckRuntime.isolated != nil && fixtureExecutable == nil { return fixtureUsage }
        #endif
        return client.snapshot
    }

    private var now: Date {
        #if FIFINE_CODEX_LAYOUT_TEST
        if DeckRuntime.isolated != nil && fixtureExecutable == nil { return fixtureClock }
        #endif
        return Date()
    }

    private func countdown(now: Date, settings: [String: Any]) -> ResetCountdown {
        #if FIFINE_CODEX_LAYOUT_TEST
        if DeckRuntime.isolated != nil && fixtureExecutable == nil {
            let fallback: ResetCountdown.Language = fixture?["_fixtureLanguage"] as? String == "ru" ? .ru : .en
            let language = ResetCountdown.Language.setting(settings["countdownLanguage"],fallback:fallback)
            return ResetCountdown(snapshot:fixtureReset,now:now,language:language)
        }
        #endif
        return ResetCountdown(snapshot:client.resetCountdown,now:now,
                              language:.setting(settings["countdownLanguage"]),failedRead:client.resetCountdownStale)
    }

    init(port: String, uuid: String, registerEvent: String) {
        self.uuid = uuid
        self.registerEvent = registerEvent
        super.init()
        var enabled = DeckRuntime.isolated == nil
        var executable = enabled ? UserDefaults.standard.string(forKey:"codexExecutable") : nil
        #if FIFINE_CODEX_LAYOUT_TEST
        if let fixtureExecutable { executable=fixtureExecutable; enabled=true }
        #endif
        client = CodexUsageClient(executablePath:executable,enabled:enabled)
        client.onUpdate = { [weak self] in self?.drawAll(); self?.sendAllStatus() }
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        socket = session.webSocketTask(with: URL(string: "ws://127.0.0.1:\(port)")!)
        socket.resume()
        receive()
        Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in
            self?.drawAll()
            self?.sendAllStatus()
        }
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didOpenWithProtocol protocol: String?) {
        send(["event": registerEvent, "uuid": uuid])
    }

    private func send(_ object: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: object),
              let text = String(data: data, encoding: .utf8) else { return }
        socket.send(.string(text)) { error in
            if let error { fputs("AI Usage send: \(error)\n", stderr) }
        }
    }

    private func receive() {
        socket.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let message):
                if case .string(let text) = message, let data = text.data(using: .utf8),
                   let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    DispatchQueue.main.async { self.handle(object) }
                }
                self.receive()
            case .failure:
                // The host owns our lifetime; do not leave timers or HID writes running.
                DispatchQueue.main.async { self.client.stop(); exit(0) }
            }
        }
    }

    private func handle(_ message: [String: Any]) {
        guard let event = message["event"] as? String,
              let context = message["context"] as? String else { return }
        let action = (message["action"] as? String)?.replacingOccurrences(of: prefix, with: "") ?? ""
        let payload = message["payload"] as? [String: Any] ?? [:]
        if event == "willDisappear" { motion.forget(context) }
        if event == "sendToPlugin", payload["requestPreview"] as? Bool == true {
            guard let key = contexts[context], let image = render(key)?.png(0) else { return }
            send(["event": "sendToPropertyInspector", "context": context, "action": prefix + key.action,
                  "payload": ["keyPreview": "data:image/png;base64,\(image.base64EncodedString())"]])
            return
        }
        switch event {
        case "willAppear":
            guard actions.contains(action) else { return }
            contexts[context] = UsageKey(action: action, settings: payload["settings"] as? [String: Any] ?? [:])
            draw(context)
        case "willDisappear": contexts.removeValue(forKey: context); inspectorContexts.remove(context)
        case "didReceiveSettings":
            guard var key = contexts[context] else { return }
            key.settings = payload["settings"] as? [String: Any] ?? [:]
            contexts[context] = key
            draw(context)
            sendStatus(context)
        case "keyDown":
            guard var key = contexts[context] else { return }
            key.pressedAt = Date(); contexts[context] = key
        case "keyUp":
            guard var key = contexts[context], key.action != "countdown" || key.pressedAt != nil else { return }
            if let since = key.pressedAt, Date().timeIntervalSince(since) >= 0.7 { client.refresh() }
            else { key.exactTime.toggle() }
            key.pressedAt = nil
            contexts[context] = key
            draw(context)
        case "propertyInspectorDidAppear": inspectorContexts.insert(context); sendStatus(context)
        case "propertyInspectorDidDisappear": inspectorContexts.remove(context)
        case "sendToPlugin":
            guard var key = contexts[context] else { return }
            inspectorContexts.insert(context)
            if let settings = payload["settings"] as? [String: Any] {
                key.settings.merge(settings) { _, new in new }
                contexts[context] = key
                send(["event": "setSettings", "context": context, "payload": key.settings])
                draw(context)
            }
            if payload["refresh"] as? Bool == true { client.refresh() }
            if payload["chooseExecutable"] as? Bool == true { chooseExecutable() }
            sendStatus(context)
        default: break
        }
    }

    private func chooseExecutable() {
        guard DeckRuntime.isolated == nil else { return }
        let panel = NSOpenPanel()
        panel.message = "Choose the Codex CLI executable"
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        NSApplication.shared.setActivationPolicy(.accessory)
        NSApplication.shared.activate(ignoringOtherApps: true)
        panel.begin { [weak self] response in
            guard let self, response == .OK, let path = panel.url?.path else { return }
            UserDefaults.standard.set(path, forKey: "codexExecutable")
            self.client.useExecutable(path)
            self.sendAllStatus()
        }
    }

    private func sendAllStatus() { for context in inspectorContexts { sendStatus(context) } }
    private func drawAll() { for context in contexts.keys { draw(context) } }

    private func sendStatus(_ context: String) {
        guard let key = contexts[context] else { return }
        let snapshot = self.snapshot
        var payload: [String:Any] = ["status": client.status, "accountPresent": client.accountPresent,
                          "executable": client.executable ?? "", "limitId": snapshot?.limitId ?? "",
                          "shortRemaining": snapshot?.short?.remainingPercent as Any? ?? NSNull(),
                          "longRemaining": snapshot?.long?.remainingPercent as Any? ?? NSNull(),
                          "shortDuration": snapshot?.short?.durationMinutes as Any? ?? NSNull(),
                          "longDuration": snapshot?.long?.durationMinutes as Any? ?? NSNull(),
                          "resetCreditsAvailable": snapshot?.availableResetCredits(now: now) as Any? ?? NSNull(),
                          "updatedAt": snapshot?.updatedAt.timeIntervalSince1970 as Any? ?? NSNull()]
        if key.action == "countdown" {
            let clock = countdown(now:now,settings:key.settings)
            payload["resetCountdown"] = clock.inspector
            payload["updatedAt"] = clock.updatedAt?.timeIntervalSince1970 as Any? ?? NSNull()
        }
        send(["event": "sendToPropertyInspector", "context": context, "action": prefix + key.action,
              "payload":payload])
    }

    private func draw(_ context: String) {
        guard let key = contexts[context], let face = render(key) else { return }
        motion.show(face, on: context)
    }

    private func window(_ key: UsageKey) -> UsageWindow? {
        let choice = key.settings["window"] as? String ?? "short"
        return choice == "long" ? snapshot?.long : snapshot?.short
    }

    private func durationLabel(_ window: UsageWindow?) -> String {
        guard let mins = window?.durationMinutes else { return "WINDOW" }
        if mins == 10080 { return "7D" }
        if mins % 10080 == 0 { return "\(mins / 10080)W" }
        if mins % 1440 == 0 { return "\(mins / 1440)D" }
        if mins % 60 == 0 { return "\(mins / 60)H" }
        return "\(mins)M"
    }

    private func color(_ window: UsageWindow?) -> NSColor {
        guard let value = window?.remainingPercent else { return .gray }
        if let accent = style.accent, value >= 15 { return accent }
        if value >= 75 { return .systemGreen }
        if value >= 40 { return .systemYellow }
        if value >= 15 { return .systemOrange }
        return .systemRed
    }

    private func meterColor(_ window: UsageWindow?) -> NSColor {
        guard let remaining = window?.remainingPercent else { return .gray }
        return UsageMeterPalette.ink(remaining, light: UsageMeterPalette.isLight(style.background))
    }

    private func timeText(_ window: UsageWindow?, exact: Bool) -> String {
        guard let window else { return "N/A" }
        guard exact, let date = window.resetsAt else { return window.countdown(now: now) }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }

    private func ring(_ canvas: CGContext, center: CGPoint, radius: CGFloat,
                      percent: CGFloat?, tint: NSColor, width: CGFloat = 3) {
        canvas.setLineWidth(style.stroke + width - 3)
        canvas.setStrokeColor(NSColor(white: 0.18, alpha: 1).cgColor)
        canvas.strokeEllipse(in: CGRect(x: center.x-radius, y: center.y-radius,
                                      width: radius*2, height: radius*2))
        guard let percent, percent > 0 else { return }
        canvas.setStrokeColor(tint.cgColor)
        canvas.setLineCap(.round)
        canvas.addArc(center: center, radius: radius, startAngle: .pi/2,
                      endAngle: .pi/2 + 2 * .pi * min(1, percent / 100), clockwise: false)
        canvas.strokePath()
    }

    private func drawResetBadge(_ count: Int64, on canvas: CGContext, showTitle: Bool) {
        let light = UsageMeterPalette.isLight(style.background)
        // In the expanded layouts the left meter can reach the previous badge row.
        let y: CGFloat = showTitle ? 109 : 115
        let green = light ? NSColor(srgbRed:0.03,green:0.47,blue:0.22,alpha:1)
                          : NSColor(srgbRed:0.26,green:0.92,blue:0.53,alpha:1)
        let red = light ? NSColor(srgbRed:0.70,green:0.10,blue:0.25,alpha:1)
                        : NSColor(srgbRed:1,green:0.32,blue:0.43,alpha:1)
        let dot = CGRect(x:8.5, y:y, width:7, height:7)
        canvas.saveGState()
        defer { canvas.restoreGState() }
        if count == 0 {
            canvas.setStrokeColor(red.cgColor)
            canvas.setLineWidth(1.7)
            canvas.strokeEllipse(in: dot.insetBy(dx:0.5,dy:0.5))
        } else if count <= 2 {
            canvas.setFillColor(green.cgColor)
            canvas.fillEllipse(in: dot)
            if count == 2 { canvas.fillEllipse(in: dot.offsetBy(dx:10,dy:0)) }
        } else {
            let label = count > 99 ? "99+" : String(count)
            let line = CTLineCreateWithAttributedString(NSAttributedString(string:label,
                attributes:[.font:NSFont.monospacedDigitSystemFont(ofSize:10,weight:.semibold),
                            .foregroundColor:green]))
            canvas.textPosition = CGPoint(x:8.5,y:y)
            CTLineDraw(line,canvas)
        }
    }

    private func render(_ key: UsageKey) -> KeyFace? {
        style = KeyStyle(key.settings)
        guard let canvas = CGContext(data: nil, width: 126, height: 126, bitsPerComponent: 8,
                                     bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        canvas.setFillColor(style.background.cgColor)
        canvas.fill(CGRect(x: 0, y: 0, width: 126, height: 126))
        let snapshot = self.snapshot
        let short = snapshot?.short, long = snapshot?.long
        let now = self.now
        let stale = snapshot.map { now.timeIntervalSince($0.updatedAt) > 300 } ?? false
        let resetCredits = snapshot?.availableResetCredits(now:now)
        let semicircles = key.action == "dual" && key.settings["layout"] as? String == "semicircles"
        let showTitle = style.showTitle
        let title = key.action == "countdown" ? "CODEX RESET" : "CODEX"
        if let resetCredits { drawResetBadge(resetCredits, on: canvas, showTitle: showTitle) }
        if showTitle {
            style.label(canvas, title, y: 108, size: 11, color: .white, maxWidth: resetCredits == nil ? 126 : 70)
        }
        if key.action == "countdown" {
            let layout = (key.settings["layout"] as? String).flatMap(ResetCountdown.Layout.init) ?? .rings
            countdown(now:now,settings:key.settings).draw(canvas,layout:layout,style:style,emphasizeDate:key.exactTime)
            guard let image = canvas.makeImage() else { return nil }
            return KeyFace(base:image,family:.ai,action:key.action,style:style,drawsGlyph:false)
        }
        if semicircles {
            func row(_ window: UsageWindow?, fallback: String) -> SemicircleLayout.Row {
                let reset = window?.resetsAt == nil ? "—" : timeText(window, exact: key.exactTime)
                return .init(period: window?.durationMinutes == nil ? fallback : durationLabel(window),
                             remaining: window?.remainingPercent, reset: reset == "RESET DUE" ? "DUE" : reset)
            }
            SemicircleLayout.draw(canvas, short: row(short, fallback: "SHORT"),
                                  long: row(long, fallback: "LONG"), style: style)
            if snapshot == nil {
                style.label(canvas, String(client.status.prefix(22)).uppercased(), y: 3, size: 7, color: .white)
            }
        } else if snapshot == nil {
            let showEmblem = showTitle && style.showDecoration
            style.label(canvas, "N/A", y: showEmblem ? 36 : showTitle ? 50 : 58,
                        size: showEmblem ? 25 : 34, color: .gray)
            style.label(canvas, String(client.status.prefix(19)).uppercased(),
                        y: showEmblem ? 17 : showTitle ? 25 : 31,
                        size: showEmblem ? 9 : 11, color: .gray)
        } else if key.action == "dual", key.settings["layout"] as? String == "bars" {
            for (i, window) in [short,long].enumerated() {
                let y = CGFloat(showTitle ? 69 - i * 44 : 78 - i * 50)
                let value = window.map { "\($0.remainingPercent)%" } ?? "N/A"
                style.label(canvas, "\(durationLabel(window))  \(value)  \(timeText(window, exact:key.exactTime))",
                            y: y + (showTitle ? 13 : 19), size: showTitle ? 10 : 12, color: .white)
                let track = CGRect(x: showTitle ? 13 : 10, y: y, width: showTitle ? 100 : 106, height: showTitle ? 7 : 9)
                canvas.setFillColor(NSColor(white:0.25,alpha:1).cgColor)
                canvas.fill(track)
                if let window {
                    canvas.setFillColor(meterColor(window).cgColor)
                    canvas.fill(CGRect(x: track.minX, y: track.minY,
                                       width: track.width * CGFloat(window.remainingPercent) / 100, height: track.height))
                }
            }
        } else if key.action == "dual", key.settings["layout"] as? String == "concentric" {
            for (i, window) in [short,long].enumerated() {
                let radius = CGFloat(showTitle ? 40 - i * 8 : 46 - i * 11)
                ring(canvas, center: CGPoint(x: 63, y: showTitle ? 61 : 67), radius: radius,
                     percent: window.map { CGFloat($0.remainingPercent) }, tint: meterColor(window))
                let text = key.exactTime ? timeText(window, exact: true) : window.map { "\($0.remainingPercent)%" } ?? "N/A"
                let period = !showTitle && window?.durationMinutes == nil ? (i == 0 ? "SHORT" : "LONG") : durationLabel(window)
                let reading = !showTitle && text == "RESET DUE" ? "DUE" : !showTitle && text == "TIME N/A" ? "N/A" : text
                style.label(canvas, "\(period) \(reading)", y: CGFloat(showTitle ? 65-i*18 : 72-i*21),
                            size: showTitle ? 10 : 13, color: color(window), maxWidth: showTitle ? 126 : 54)
            }
        } else if key.action == "dual" {
            for (index, window) in [short, long].enumerated() {
                let x = CGFloat(index == 0 ? (showTitle ? 34 : 32) : (showTitle ? 92 : 94))
                ring(canvas, center: CGPoint(x: x, y: showTitle ? 72 : 83), radius: showTitle ? 23 : 26,
                     percent: window.map { CGFloat($0.remainingPercent) }, tint: meterColor(window))
                style.label(canvas, window.map { "\($0.remainingPercent)%" } ?? "N/A", x: x,
                            y: showTitle ? 67 : 77, size: showTitle ? 13 : 16, color: .white)
                style.label(canvas, durationLabel(window), x: x, y: showTitle ? 39 : 42,
                            size: showTitle ? 9 : 10, color: color(window))
                style.label(canvas, timeText(window, exact: key.exactTime), x: x, y: showTitle ? 22 : 23,
                            size: showTitle ? 9 : 10, color: .white)
            }
        } else if key.action == "single" {
            let selected = window(key)
            ring(canvas, center: CGPoint(x: 63, y: showTitle ? 70 : 77), radius: showTitle ? 29 : 37,
                 percent: selected.map { CGFloat($0.remainingPercent) }, tint: meterColor(selected), width: 4)
            style.label(canvas, selected.map { "\($0.remainingPercent)%" } ?? "N/A", y: showTitle ? 62 : 68,
                        size: showTitle ? 23 : 30, color: .white, maxWidth: showTitle ? 126 : 64)
            style.label(canvas, "\(durationLabel(selected)) · \(timeText(selected, exact: key.exactTime))",
                        y: showTitle ? 18 : 22, size: showTitle ? 10 : 12, color: color(selected))
        } else {
            style.label(canvas, "\(durationLabel(short))   \(short.map { "\($0.remainingPercent)%" } ?? "N/A")",
                        y: showTitle ? 76 : 89, size: showTitle ? 16 : 22, color: color(short))
            style.label(canvas, "\(durationLabel(long))   \(long.map { "\($0.remainingPercent)%" } ?? "N/A")",
                        y: showTitle ? 48 : 55, size: showTitle ? 16 : 22, color: color(long))
            style.label(canvas, "RESET \(timeText(short, exact: key.exactTime)) / \(timeText(long, exact: key.exactTime))",
                        y: showTitle ? 19 : 20, size: showTitle ? 8 : 10, color: .white)
        }
        if stale { style.label(canvas, "STALE", y: 4, size: 6, color: .systemOrange) }
        guard let image = canvas.makeImage() else { return nil }
        // The headed no-data face retains its emblem. In the expanded view
        // the enlarged unavailable/status lines use that space instead.
        return KeyFace(base: image, family: .ai, action: key.action, style: style,
                       drawsGlyph: snapshot == nil && !semicircles && showTitle && style.showDecoration)
    }


}

let arguments = ProcessInfo.processInfo.arguments
func argument(_ name: String) -> String? {
    guard let index = arguments.firstIndex(of: name), arguments.indices.contains(index + 1) else { return nil }
    return arguments[index + 1]
}
guard let port = argument("-port"), let number = UInt16(port), number > 0, let uuid = argument("-pluginUUID"),
      let event = argument("-registerEvent") else { exit(1) }
let plugin = UsagePlugin(port: port, uuid: uuid, registerEvent: event)
withExtendedLifetime(plugin) { RunLoop.main.run() }

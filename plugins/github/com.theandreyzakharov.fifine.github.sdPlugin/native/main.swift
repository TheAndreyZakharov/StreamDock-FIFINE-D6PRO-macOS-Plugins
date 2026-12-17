import AppKit
import CoreText
import Foundation

private let prefix = "com.theandreyzakharov.fifine.github."
private let actions: Set<String> = ["count", "graph", "streak", "overview"]
private let periods = ["today", "week", "month", "year", "last365", "lifetime", "yesterday", "last7", "last30"]

struct GitHubKey {
    var action: String
    var settings: [String: Any]
    var index = 0
}

final class GitHubPlugin: NSObject, URLSessionWebSocketDelegate {
    private let uuid: String
    private let registerEvent: String
    private let helper: URL
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private let frames = FrameQueue()
    private var style = KeyStyle()
    private var contexts: [String: GitHubKey] = [:]
    private var snapshot: [String: Any] = [:]
    private var refreshing = false
    private var pending: String?
    private var cachedDays: [String: Int] = [:]
    private var cachedLongest: Int?
    private let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = .autoupdatingCurrent
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    private var phase: CGFloat = 0

    init(port: String, uuid: String, registerEvent: String) {
        self.uuid = uuid
        self.registerEvent = registerEvent
        helper = URL(fileURLWithPath: ProcessInfo.processInfo.arguments[0]).deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("helper/FIFINE GitHub Helper.app/Contents/MacOS/GitHubHelper")
        super.init()
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        socket = session.webSocketTask(with: URL(string: "ws://127.0.0.1:\(port)")!)
        socket.resume()
        receive()
        Timer.scheduledTimer(withTimeInterval: 600, repeats: true) { [weak self] _ in if self?.contexts.isEmpty == false { self?.refresh() } }
        Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.phase += 0.2
            self.drawAll()
        }
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didOpenWithProtocol protocol: String?) { send(["event": registerEvent, "uuid": uuid]) }
    private func send(_ object: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: object),
              let value = String(data: data, encoding: .utf8) else { return }
        if object["event"] as? String == "setImage", let context = object["context"] as? String {
            frames.submit(value, context: context, socket: socket)
            return
        }
        socket.send(.string(value)) { error in
            if let error { fputs("GitHub send: \(error)\n", stderr) }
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
                DispatchQueue.main.async { exit(0) }
            }
        }
    }
    private func handle(_ message: [String: Any]) {
        guard let event = message["event"] as? String,
              let context = message["context"] as? String else { return }
        let action = (message["action"] as? String)?.replacingOccurrences(of: prefix, with: "") ?? ""
        let payload = message["payload"] as? [String: Any] ?? [:]
        if event == "willDisappear" { frames.forget(context) }
        if event == "sendToPlugin", payload["requestPreview"] as? Bool == true {
            guard let key = contexts[context], let image = render(key) else { return }
            send(["event": "sendToPropertyInspector", "context": context, "action": prefix + key.action,
                  "payload": ["keyPreview": "data:image/png;base64,\(image.base64EncodedString())"]])
            return
        }
        switch event {
        case "willAppear":
            guard actions.contains(action) else { return }
            if contexts.isEmpty { refresh() }
            contexts[context] = GitHubKey(action: action, settings: payload["settings"] as? [String: Any] ?? [:])
            draw(context)
        case "willDisappear": contexts.removeValue(forKey: context)
        case "didReceiveSettings":
            guard var key = contexts[context] else { return }
            key.settings = payload["settings"] as? [String: Any] ?? [:]
            contexts[context] = key
            draw(context)
        case "keyUp":
            guard var key = contexts[context] else { return }
            if key.action == "count" || key.action == "streak" {
                key.index += 1
                contexts[context] = key
                draw(context)
            } else { refresh() }
        case "sendToPlugin":
            guard var key = contexts[context] else { return }
            if let settings = payload["settings"] as? [String: Any] {
                key.settings.merge(settings) { _, new in new }
                contexts[context] = key
                send(["event": "setSettings", "context": context, "payload": key.settings])
                draw(context)
            }
            if payload["connect"] as? Bool == true { refresh(argument: "--setup") }
            else if payload["disconnect"] as? Bool == true { refresh(argument: "--disconnect") }
            else if payload["refresh"] as? Bool == true { refresh() }
            sendStatus(context)
        default: break
        }
    }

    private func runHelper(_ argument: String) -> [String: Any]? {
        guard DeckRuntime.isolated == nil else { return nil }
        let process = Process()
        process.executableURL = helper
        process.arguments = [argument]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        do {
            try process.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            guard process.terminationStatus == 0 else { return nil }
            return try JSONSerialization.jsonObject(with: data) as? [String: Any]
        } catch { return nil }
    }

    private func refresh(argument: String = "--snapshot") {
        guard !refreshing else {
            if argument != "--snapshot" { pending = argument }
            return
        }
        refreshing = true
        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self else { return }
            let operation = argument == "--snapshot" ? nil : self.runHelper(argument)
            let state = operation?["status"] as? String ?? ""
            let result: [String: Any]? = ["keychainError", "cacheError"].contains(state)
                ? ["status": "error", "error": "Could not update local GitHub credentials or cache"]
                : self.runHelper("--snapshot")
            DispatchQueue.main.async {
                self.snapshot = result ?? ["status": "error", "error": "GitHub helper unavailable"]
                self.cachedDays = self.days()
                self.cachedLongest = nil
                self.refreshing = false
                self.drawAll()
                for context in self.contexts.keys { self.sendStatus(context) }
                if let next = self.pending { self.pending = nil; self.refresh(argument: next) }
            }
        }
    }
    private func sendStatus(_ context: String) {
        guard let key = contexts[context] else { return }
        send(["event": "sendToPropertyInspector", "context": context, "action": prefix + key.action,
              "payload": ["status": snapshot["status"] ?? "loading",
                          "login": snapshot["login"] ?? "",
                          "complete": snapshot["complete"] ?? false,
                          "error": snapshot["error"] ?? ""]])
    }
    private func drawAll() { for context in contexts.keys { draw(context) } }
    private func draw(_ context: String) {
        guard let key = contexts[context], let image = render(key) else { return }
        send(["event": "setImage", "context": context,
              "payload": ["target": 0, "image": "data:image/png;base64,\(image.base64EncodedString())"]])
    }

    private func days() -> [String: Int] {
        var result: [String: Int] = [:]
        for item in snapshot["days"] as? [[String: Any]] ?? [] {
            if let day = item["date"] as? String, let count = item["count"] as? Int { result[day] = count }
        }
        return result
    }
    private func day(_ date: Date) -> String { formatter.string(from: date) }

    private func count(_ period: String, days: [String: Int]) -> Int? {
        if period == "lifetime" { return snapshot["lifetimeTotal"] as? Int }
        let local = Calendar.current
        let today = local.startOfDay(for: Date())
        let end = day(today)
        let start: Date?
        switch period {
        case "today": return days[end]
        case "yesterday": return local.date(byAdding: .day, value: -1, to: today).flatMap { days[day($0)] }
        case "week": start = local.dateInterval(of: .weekOfYear, for: today)?.start
        case "month": start = local.dateInterval(of: .month, for: today)?.start
        case "year": start = local.dateInterval(of: .year, for: today)?.start
        case "last7", "last30", "last365":
            start = local.date(byAdding: .day, value: period == "last7" ? -6 : period == "last30" ? -29 : -364, to: today)
        default: return nil
        }
        guard let start, days[end] != nil else { return nil }
        let first = day(start)
        // Never present a truncated period as a complete count.
        if snapshot["complete"] as? Bool != true && days[first] == nil { return nil }
        return days.reduce(0) { ($1.key >= first && $1.key <= end) ? $0 + $1.value : $0 }
    }
    private func streak(_ days: [String: Int], longest: Bool) -> Int {
        let local = Calendar.current
        let today = local.startOfDay(for: Date())
        if longest {
            if let cachedLongest { return cachedLongest }
            let dates = days.filter { $0.value > 0 }.keys.compactMap(formatter.date(from:)).sorted()
            var best = 0, run = 0
            var previous: Date?
            for date in dates {
                run = previous.map { local.dateComponents([.day], from: $0, to: date).day == 1 } == true ? run + 1 : 1
                best = max(best, run)
                previous = date
            }
            cachedLongest = best
            return best
        }
        var date = today
        if days[day(date), default: 0] == 0 { date = local.date(byAdding: .day, value: -1, to: date)! }
        var run = 0
        while days[day(date), default: 0] > 0 {
            run += 1
            date = local.date(byAdding: .day, value: -1, to: date)!
        }
        return run
    }

    private func render(_ key: GitHubKey) -> Data? {
        style = KeyStyle(key.settings)
        guard let bitmap = CGContext(data: nil, width: 126, height: 126, bitsPerComponent: 8,
                                     bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        bitmap.setFillColor(style.background.cgColor)
        bitmap.fill(CGRect(x: 0, y: 0, width: 126, height: 126))
        let tint = style.accent ?? NSColor(calibratedRed: 0.38, green: 0.82, blue: 0.52, alpha: 1)
        let state = snapshot["status"] as? String ?? "loading"
        style.label(bitmap, state == "offline" ? "OFFLINE" : state == "partial" ? "PARTIAL" : "GITHUB",
              y: 106, size: 11, color: tint)
        if state == "needsAuth" || state == "loading" || state == "error" {
            style.label(bitmap, state == "needsAuth" ? "CONNECT" : state == "loading" ? "LOADING" : "ERROR",
                  y: 54, size: 19, color: .white)
            style.label(bitmap, state == "needsAuth" ? "OPEN SETTINGS" : state.uppercased(), y: 9, size: 9, color: tint)
        } else {
            let values = cachedDays
            if key.action == "graph" {
                let local = Calendar.current
                let now = local.startOfDay(for: Date())
                let requested = key.settings["weeks"] as? Int ?? 8
                let weeks = [4, 8, 12].contains(requested) ? requested : 8
                let step = 104 / weeks
                for offset in 0..<(weeks * 7) {
                    let date = local.date(byAdding: .day, value: offset - weeks * 7 + 1, to: now)!
                    guard let value = values[day(date)] else { continue }
                    let column = offset / 7, row = offset % 7
                    let color = value == 0 ? NSColor(white: 0.18, alpha: 1)
                        : tint.withAlphaComponent(min(1, 0.38 + CGFloat(value) / 15))
                    bitmap.setFillColor(color.cgColor)
                    bitmap.fill(CGRect(x: 12 + column * step, y: 87 - row * 11, width: step - 2, height: 8))
                }
                style.label(bitmap, "\(weeks) WEEKS", y: 9, size: 9, color: tint)
            } else if key.action == "streak" {
                let longest = (key.settings["longest"] as? Bool == true) != (key.index % 2 == 1)
                let available = longest ? snapshot["complete"] as? Bool == true : values[day(Date())] != nil
                style.label(bitmap, available ? "\(streak(values, longest: longest))" : "—", y: 54, size: 32, color: .white)
                style.label(bitmap, longest ? "LONGEST DAYS" : "CURRENT DAYS", y: 9, size: 9, color: tint)
            } else if key.action == "overview" {
                for (index, period) in ["today", "week", "year"].enumerated() {
                    style.label(bitmap, "\(period.uppercased())  \(count(period, days: values).map(String.init) ?? "—")",
                          y: CGFloat(78 - index * 26), size: 13, color: .white)
                }
            } else {
                let configured = key.settings["period"] as? String ?? "last365"
                let initial = periods.firstIndex(of: configured) ?? 4
                let period = periods[(initial + key.index) % periods.count]
                let value = count(period, days: values)
                style.label(bitmap, value.map(String.init) ?? "—", y: 54, size: 28, color: .white)
                style.label(bitmap, period == "lifetime" && value == nil ? "LIFETIME PARTIAL" : period.uppercased(),
                      y: 9, size: 9, color: tint)
            }
        }
        if key.action != "graph" && state != "needsAuth" && state != "loading" && state != "error" {
            bitmap.setStrokeColor(NSColor(white: 0.18, alpha: 1).cgColor)
            bitmap.setLineWidth(style.stroke)
            bitmap.strokeEllipse(in: CGRect(x: 24, y: 25, width: 78, height: 78))
            bitmap.setStrokeColor(tint.cgColor)
            bitmap.setLineCap(.round)
            bitmap.addArc(center: CGPoint(x: 63, y: 64), radius: 39,
                          startAngle: phase, endAngle: phase + 0.40, clockwise: false)
            bitmap.strokePath()
        }
        guard let image = bitmap.makeImage() else { return nil }
        return NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
    }

}

let arguments = ProcessInfo.processInfo.arguments
func argument(_ name: String) -> String? {
    guard let index = arguments.firstIndex(of: name), arguments.indices.contains(index + 1) else { return nil }
    return arguments[index + 1]
}
guard let port = argument("-port"), let number = UInt16(port), number > 0, let uuid = argument("-pluginUUID"),
      let event = argument("-registerEvent") else { exit(2) }
let plugin = GitHubPlugin(port: port, uuid: uuid, registerEvent: event)
RunLoop.main.run()
withExtendedLifetime(plugin) {}

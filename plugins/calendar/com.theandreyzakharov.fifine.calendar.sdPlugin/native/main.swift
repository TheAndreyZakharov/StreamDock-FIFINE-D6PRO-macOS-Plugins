import AppKit
import CoreText
import Foundation

private let prefix = "com.theandreyzakharov.fifine.calendar."
private let actions: Set<String> = ["today", "tomorrow", "next", "reminders", "overview"]

struct CalendarKey {
    var action: String
    var settings: [String: Any]
}

final class CalendarPlugin: NSObject, URLSessionWebSocketDelegate {
    private let uuid: String
    private let registerEvent: String
    private let helper: URL
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private let frames = FrameQueue()
    private var style = KeyStyle()
    private var contexts: [String: CalendarKey] = [:]
    private var snapshot: [String: Any] = [:]
    private var phase: CGFloat = 0
    private var refreshing = false
    private var pendingPermissions: [String] = []
    private let iso = ISO8601DateFormatter()

    init(port: String, uuid: String, registerEvent: String) {
        self.uuid = uuid
        self.registerEvent = registerEvent
        helper = URL(fileURLWithPath: ProcessInfo.processInfo.arguments[0]).deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("helper/FIFINE Calendar Helper.app/Contents/MacOS/CalendarHelper")
        super.init()
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        socket = session.webSocketTask(with: URL(string: "ws://127.0.0.1:\(port)")!)
        socket.resume()
        receive()
        Timer.scheduledTimer(withTimeInterval: 120, repeats: true) { [weak self] _ in if self?.contexts.isEmpty == false { self?.refresh() } }
        Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.phase += 0.22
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
            if let error { fputs("Calendar send: \(error)\n", stderr) }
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
            contexts[context] = CalendarKey(action: action, settings: payload["settings"] as? [String: Any] ?? [:])
            draw(context)
        case "willDisappear": contexts.removeValue(forKey: context)
        case "didReceiveSettings":
            guard var key = contexts[context] else { return }
            key.settings = payload["settings"] as? [String: Any] ?? [:]
            contexts[context] = key
            draw(context)
        case "keyUp": refresh()
        case "sendToPlugin":
            guard var key = contexts[context] else { return }
            if let settings = payload["settings"] as? [String: Any] {
                key.settings.merge(settings) { _, new in new }
                contexts[context] = key
                send(["event": "setSettings", "context": context, "payload": key.settings])
                draw(context)
            }
            if payload["requestEvents"] as? Bool == true { refresh(request: "--request-events") }
            else if payload["requestReminders"] as? Bool == true { refresh(request: "--request-reminders") }
            else if payload["refresh"] as? Bool == true { refresh() }
            sendSources(context)
        default: break
        }
    }

    private func runHelper(_ argument: String?) -> [String: Any]? {
        guard DeckRuntime.isolated == nil else { return nil }
        let process = Process()
        process.executableURL = helper
        process.arguments = argument.map { [$0] } ?? []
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

    private func refresh(request: String? = nil) {
        if refreshing {
            if let request, !pendingPermissions.contains(request) { pendingPermissions.append(request) }
            return
        }
        refreshing = true
        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self else { return }
            let result = self.runHelper(request)
            DispatchQueue.main.async {
                self.snapshot = result ?? ["error": true]
                self.refreshing = false
                self.drawAll()
                for context in self.contexts.keys { self.sendSources(context) }
                if !self.pendingPermissions.isEmpty { self.refresh(request: self.pendingPermissions.removeFirst()) }
            }
        }
    }

    private func sendSources(_ context: String) {
        guard let key = contexts[context] else { return }
        send(["event": "sendToPropertyInspector", "context": context,
              "action": prefix + key.action,
              "payload": ["error": snapshot["error"] ?? false, "eventsAuthorized": snapshot["eventsAuthorized"] ?? false,
                          "remindersAuthorized": snapshot["remindersAuthorized"] ?? false,
                          "eventSources": snapshot["eventSources"] ?? [],
                          "reminderSources": snapshot["reminderSources"] ?? []]])
    }

    private func filtered(_ collection: String, sourceSetting: String, key: CalendarKey) -> [[String: Any]] {
        let all = snapshot[collection] as? [[String: Any]] ?? []
        guard let ids = key.settings[sourceSetting] as? [String] else { return all }
        return all.filter { ids.contains($0["source"] as? String ?? "") }
    }

    private func date(_ item: [String: Any], field: String) -> Date? {
        guard let text = item[field] as? String else { return nil }
        return iso.date(from: text)
    }

    private func drawAll() { for context in contexts.keys { draw(context) } }
    private func draw(_ context: String) {
        guard let key = contexts[context], let image = render(key) else { return }
        send(["event": "setImage", "context": context,
              "payload": ["target": 0, "image": "data:image/png;base64,\(image.base64EncodedString())"]])
    }

    private func render(_ key: CalendarKey) -> Data? {
        style = KeyStyle(key.settings)
        guard let bitmap = CGContext(data: nil, width: 126, height: 126, bitsPerComponent: 8,
                                     bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        bitmap.setFillColor(style.background.cgColor)
        bitmap.fill(CGRect(x: 0, y: 0, width: 126, height: 126))
        let eventAccess = snapshot["eventsAuthorized"] as? Bool == true
        let reminderAccess = snapshot["remindersAuthorized"] as? Bool == true
        let events = filtered("events", sourceSetting: "eventSources", key: key).filter {
            key.settings["allDay"] as? Bool == true || $0["allDay"] as? Bool != true
        }
        let reminders = filtered("reminders", sourceSetting: "reminderSources", key: key)
        let now = Date()
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now)!
        let tomorrowStart = calendar.startOfDay(for: tomorrow)
        let todayStart = calendar.startOfDay(for: now)
        let includePast = key.settings["includePast"] as? Bool == true
        let includeOngoing = key.settings["includeOngoing"] as? Bool != false
        let includeOverdue = key.settings["includeOverdue"] as? Bool != false
        let todayEvents = events.filter { item in
            guard let start = date(item, field: "start"), let end = date(item, field: "end") else { return false }
            guard start < tomorrowStart, end > todayStart else { return false }
            if end <= now { return includePast }
            return start >= now || includeOngoing || item["allDay"] as? Bool == true
        }
        let tomorrowEvents = events.filter { item in
            guard let start = date(item, field: "start") else { return false }
            return calendar.isDate(start, inSameDayAs: tomorrow) && (key.settings["allDay"] as? Bool == true || item["allDay"] as? Bool != true)
        }
        let todayTasks = reminders.filter { item in
            guard let due = date(item, field: "due") else { return false }
            return due < tomorrowStart && (includeOverdue || due >= todayStart)
        }
        let tomorrowTasks = reminders.filter { item in
            guard let due = date(item, field: "due") else { return false }
            return calendar.isDate(due, inSameDayAs: tomorrow)
        }
        let tint = style.accent ?? NSColor.systemCyan
        style.label(bitmap, key.action.uppercased(), y: 106, size: 11, color: tint)
        bitmap.setStrokeColor(NSColor(white: 0.20, alpha: 1).cgColor)
        bitmap.setLineWidth(style.stroke)
        bitmap.strokeEllipse(in: CGRect(x: 25, y: 24, width: 76, height: 76))
        bitmap.setStrokeColor(tint.cgColor)
        bitmap.setLineCap(.round)
        bitmap.addArc(center: CGPoint(x: 63, y: 62), radius: 38,
                      startAngle: phase, endAngle: phase + 0.40, clockwise: false)
        bitmap.strokePath()
        if snapshot["error"] as? Bool == true || snapshot.isEmpty {
            style.label(bitmap, snapshot.isEmpty ? "LOADING" : "HELPER ERROR", y: 54, size: 16, color: .white)
        } else if !eventAccess && !reminderAccess {
            style.label(bitmap, "ALLOW", y: 53, size: 22, color: .white)
            style.label(bitmap, "OPEN SETTINGS", y: 9, size: 9, color: tint)
        } else if key.action == "today" || key.action == "tomorrow" {
            let isToday = key.action == "today"
            let count = (eventAccess ? (isToday ? todayEvents.count : tomorrowEvents.count) : 0)
                + (reminderAccess ? (isToday ? todayTasks.count : tomorrowTasks.count) : 0)
            style.label(bitmap, "\(count)", y: 52, size: 34, color: .white)
            var footer = isToday ? (includePast ? "TODAY" : "LEFT TODAY") : "TOMORROW"
            if eventAccess != reminderAccess { footer = eventAccess ? "EVENTS ONLY" : "TASKS ONLY" }
            if !isToday, eventAccess,
               let first = tomorrowEvents.filter({ $0["allDay"] as? Bool != true })
                   .compactMap({ date($0, field: "start") }).min() {
                let formatter = DateFormatter()
                formatter.dateFormat = "HH:mm"
                footer = "FIRST \(formatter.string(from: first))"
            }
            style.label(bitmap, footer, y: 9, size: 9, color: tint)
        } else if key.action == "reminders" {
            style.label(bitmap, reminderAccess ? "\(todayTasks.count)" : "ALLOW", y: 52, size: 30, color: .white)
            style.label(bitmap, reminderAccess ? "TASKS DUE" : "REMINDERS", y: 9, size: 9, color: tint)
        } else if key.action == "next" {
            let next = events.filter { item in
                date(item, field: "start").map { $0 > now } ?? false
            }.min { (date($0, field: "start") ?? .distantFuture) < (date($1, field: "start") ?? .distantFuture) }
            if let next, let start = date(next, field: "start") {
                let formatter = DateFormatter()
                formatter.timeStyle = .short
                style.label(bitmap, formatter.string(from: start), y: 56, size: 20, color: .white)
                if key.settings["privateTitle"] as? Bool != true {
                    style.label(bitmap, String((next["title"] as? String ?? "EVENT").prefix(16)), y: 34, size: 9, color: tint)
                }
                let minutes = max(0, Int(start.timeIntervalSince(now) / 60))
                style.label(bitmap, minutes < 60 ? "IN \(minutes) MIN" : "IN \(minutes / 60)H \(minutes % 60)M",
                      y: 9, size: 9, color: tint)
            } else {
                style.label(bitmap, eventAccess ? "—" : "ALLOW", y: 53, size: 24, color: .white)
                style.label(bitmap, eventAccess ? "NONE NEXT 2 DAYS" : "CALENDAR", y: 9, size: 9, color: tint)
            }
        } else {
            style.label(bitmap, "\(todayEvents.count + todayTasks.count)", y: 61, size: 28, color: .white)
            style.label(bitmap, "TODAY", y: 38, size: 9, color: tint)
            let footer = eventAccess != reminderAccess ? "PARTIAL DATA" : "\(tomorrowEvents.count + tomorrowTasks.count) TOMORROW"
            style.label(bitmap, footer, y: 9, size: 9, color: tint)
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
      let event = argument("-registerEvent") else {
    fputs("Missing StreamDock launch arguments\n", stderr)
    exit(2)
}
let plugin = CalendarPlugin(port: port, uuid: uuid, registerEvent: event)
RunLoop.main.run()
withExtendedLifetime(plugin) {}

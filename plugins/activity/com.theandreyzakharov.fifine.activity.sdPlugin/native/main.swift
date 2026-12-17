import AppKit
import CoreText
import Foundation

private let prefix = "com.theandreyzakharov.fifine.activity."
private let actions: Set<String> = ["time", "application", "goal", "graph", "control"]
private let periods = ["session", "last7", "last30", "today", "yesterday", "week", "lastWeek", "month", "lastMonth", "year", "lifetime"]

struct ActivityKey {
    var action: String
    var settings: [String: Any]
    var periodIndex = 0
}

final class ActivityPlugin: NSObject, URLSessionWebSocketDelegate {
    private let recorder: ActivityRecorder
    private let uuid: String
    private let registerEvent: String
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private let frames = FrameQueue()
    private var style = KeyStyle()
    private var contexts: [String: ActivityKey] = [:]
    private var phase: CGFloat = 0

    init(port: String, uuid: String, registerEvent: String) throws {
        self.uuid = uuid
        self.registerEvent = registerEvent
        let support = DeckRuntime.home
            .appendingPathComponent("Library/Application Support/FIFINEPluginSuite", isDirectory: true)
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        recorder = try ActivityRecorder(path: support.appendingPathComponent("activity.sqlite3").path)
        super.init()
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        socket = session.webSocketTask(with: URL(string: "ws://127.0.0.1:\(port)")!)
        socket.resume()
        receive()
        Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.recorder.sample()
            self.phase += 0.24
            self.drawAll()
        }
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didOpenWithProtocol protocol: String?) {
        send(["event": registerEvent, "uuid": uuid])
    }

    private func send(_ object: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: object),
              let value = String(data: data, encoding: .utf8) else { return }
        if object["event"] as? String == "setImage", let context = object["context"] as? String {
            frames.submit(value, context: context, socket: socket)
            return
        }
        socket.send(.string(value)) { error in
            if let error { fputs("Activity send: \(error)\n", stderr) }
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
            contexts[context] = ActivityKey(action: action, settings: payload["settings"] as? [String: Any] ?? [:])
            if action == "control", let minutes = contexts[context]?.settings["afkMinutes"] as? NSNumber {
                recorder.afkAfter = min(3600, max(60, minutes.doubleValue * 60))
            }
            draw(context)
        case "willDisappear": contexts.removeValue(forKey: context)
        case "didReceiveSettings":
            guard var key = contexts[context] else { return }
            key.settings = payload["settings"] as? [String: Any] ?? [:]
            contexts[context] = key
            if key.action == "control", let minutes = key.settings["afkMinutes"] as? NSNumber {
                recorder.afkAfter = min(3600, max(60, minutes.doubleValue * 60))
            }
            draw(context)
        case "keyUp":
            if contexts[context]?.action == "control" {
                recorder.setPaused(!recorder.isPaused)
                drawAll()
            } else if var key = contexts[context], key.action == "time",
                      key.settings["onPress"] as? String == "switch" {
                let selected = (key.settings["periods"] as? [String] ?? ["today", "week", "month"])
                    .filter { periods.contains($0) }
                if !selected.isEmpty {
                    key.periodIndex = (key.periodIndex + 1) % selected.count
                    contexts[context] = key
                    draw(context)
                }
            }
        case "sendToPlugin":
            guard var key = contexts[context] else { return }
            if let settings = payload["settings"] as? [String: Any] {
                key.settings.merge(settings) { _, new in new }
                contexts[context] = key
                if key.action == "control", let minutes = key.settings["afkMinutes"] as? NSNumber {
                    recorder.afkAfter = min(3600, max(60, minutes.doubleValue * 60))
                }
                send(["event": "setSettings", "context": context, "payload": key.settings])
                draw(context)
            }
            send(["event": "sendToPropertyInspector", "context": context,
                  "action": prefix + key.action,
                  "payload": ["bundles": recorder.recentBundles(), "paused": recorder.isPaused]])
        default: break
        }
    }

    private func drawAll() { for context in contexts.keys { draw(context) } }

    private func draw(_ context: String) {
        guard let key = contexts[context], let image = render(key) else { return }
        send(["event": "setImage", "context": context,
              "payload": ["target": 0, "image": "data:image/png;base64,\(image.base64EncodedString())"]])
    }

    private func render(_ key: ActivityKey) -> Data? {
        style = KeyStyle(key.settings)
        guard let bitmap = CGContext(data: nil, width: 126, height: 126, bitsPerComponent: 8,
                                     bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        bitmap.setFillColor(style.background.cgColor)
        bitmap.fill(CGRect(x: 0, y: 0, width: 126, height: 126))
        let isControl = key.action == "control"
        let isApplication = key.action == "application"
        let bundle = key.settings["bundle"] as? String
        let period: String
        if key.action == "graph" { period = "last7" }
        else if key.action == "time", key.settings["onPress"] as? String == "switch" {
            let selected = (key.settings["periods"] as? [String] ?? ["today", "week", "month"])
                .filter { periods.contains($0) }
            period = selected.isEmpty ? "today" : selected[key.periodIndex % selected.count]
        } else { period = key.settings["period"] as? String ?? "today" }
        let seconds = isApplication ? (bundle.map { recorder.totalSeconds(period: period, bundle: $0) } ?? 0)
            : recorder.totalSeconds(period: period)
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        let number = "\(hours)h \(minutes)m"
        let heading = isControl ? "TRACKING" : (isApplication ? String((bundle ?? "SELECT APP").split(separator: ".").last ?? "APP").uppercased() : key.action == "goal" ? "GOAL" : key.action == "graph" ? "7 DAYS" : period.uppercased())
        let tint: NSColor = recorder.isPaused ? .systemOrange : (style.accent ?? .systemCyan)
        style.label(bitmap, String(heading.prefix(16)), y: 106, size: 11, color: tint)
        if key.action == "goal" {
            let goalPeriod = key.settings["goalPeriod"] as? String == "week" ? "week" : "today"
            let target = max(15, min(10080, (key.settings["targetMinutes"] as? NSNumber)?.intValue ?? 480))
            let current = recorder.totalSeconds(period: goalPeriod)
            let fraction = min(1, current / Double(target * 60))
            bitmap.setStrokeColor(NSColor(white: 0.20, alpha: 1).cgColor)
            bitmap.setLineWidth(style.stroke + 4)
            bitmap.strokeEllipse(in: CGRect(x: 24, y: 24, width: 78, height: 78))
            bitmap.setStrokeColor(tint.cgColor)
            bitmap.addArc(center: CGPoint(x: 63, y: 63), radius: 39,
                          startAngle: .pi / 2, endAngle: .pi / 2 - 2 * .pi * fraction, clockwise: true)
            bitmap.strokePath()
            style.label(bitmap, "\(Int((current / Double(target * 60) * 100).rounded()))%", y: 55, size: 25, color: .white)
            style.label(bitmap, "\(Int(current / 60)) / \(target) MIN", y: 9, size: 9, color: tint)
        } else if key.action == "graph" {
            let history = recorder.dailyHistory()
            let maximum = max(1, history.map(\.1).max() ?? 1)
            for (index, day) in history.enumerated() {
                let x = CGFloat(13 + index * 16)
                let height = CGFloat(day.1 / maximum * 59)
                bitmap.setFillColor(tint.cgColor)
                bitmap.fill(CGRect(x: x, y: 29, width: 10, height: max(2, height)))
            }
            style.label(bitmap, number, y: 9, size: 13, color: .white)
        } else {
            bitmap.setStrokeColor(NSColor(white: 0.20, alpha: 1).cgColor)
            bitmap.setLineWidth(style.stroke)
            bitmap.strokeEllipse(in: CGRect(x: 23, y: 23, width: 80, height: 80))
            bitmap.setStrokeColor(tint.cgColor)
            bitmap.setLineCap(.round)
            bitmap.addArc(center: CGPoint(x: 63, y: 63), radius: 40,
                          startAngle: phase, endAngle: phase + 0.45, clockwise: false)
            bitmap.strokePath()
            if isControl {
                bitmap.setFillColor(style.foreground.cgColor)
                if recorder.isPaused {
                    bitmap.move(to: CGPoint(x: 54, y: 46)); bitmap.addLine(to: CGPoint(x: 80, y: 63))
                    bitmap.addLine(to: CGPoint(x: 54, y: 80)); bitmap.closePath(); bitmap.fillPath()
                } else {
                    for x in [50,68] { bitmap.fill(CGRect(x: x, y: 47, width: 8, height: 32)) }
                }
            } else {
                style.label(bitmap, isApplication && (bundle ?? "").isEmpty ? "—" : number, y: 53, size: 22, color: .white)
            }
            style.label(bitmap, recorder.isPaused ? "PAUSED" : (!recorder.isSessionTrackable ? "SESSION LOCKED" : (recorder.isIdle ? "IDLE" : isControl ? "TAP TO PAUSE" : "ACTIVE TIME")),
                  y: 9, size: 9, color: tint)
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
do {
    let plugin = try ActivityPlugin(port: port, uuid: uuid, registerEvent: event)
    RunLoop.main.run()
    withExtendedLifetime(plugin) {}
} catch {
    fputs("Activity initialization: \(error)\n", stderr)
    exit(1)
}

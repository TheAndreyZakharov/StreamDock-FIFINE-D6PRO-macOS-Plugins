import AppKit
import CoreText
import Foundation
import UniformTypeIdentifiers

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
    private lazy var motion = KeyMotion(frames, socket)
    private var style = KeyStyle()
    private var contexts: [String: ActivityKey] = [:]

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
            self.recorder.maintainHistory()
            if DeckRuntime.isolated == nil { self.recorder.sample() }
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
            if key.action=="control", let op=payload["historyAction"] as? String {
                history(op,payload,context); return
            }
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
                  "payload": ["bundles": ["control","application"].contains(key.action) ? recorder.recentBundles() : [],
                              "paused": recorder.isPaused, "retention":recorder.retentionDays]])
        default: break
        }
    }

    private func history(_ action:String,_ payload:[String:Any],_ context:String) {
        let result:(String)->Void = { [weak self] message in
            guard let self,self.contexts[context]?.action=="control" else {return}
            self.send(["event":"sendToPropertyInspector","context":context,"action":prefix+"control",
                       "payload":["historyResult":message,"retention":self.recorder.retentionDays,
                                  "bundles":self.recorder.recentBundles(),"paused":self.recorder.isPaused]])
            self.drawAll()
        }
        // Tests never open a live picker or act on the user's database. Core
        // backup/retention behavior is verified on disposable SQLite fixtures.
        guard DeckRuntime.isolated == nil else { result("History controls are inactive in isolated mode.");return }
        func confirm(_ question:String)->Bool {
            NSApplication.shared.setActivationPolicy(.accessory); NSApplication.shared.activate(ignoringOtherApps:true)
            let alert=NSAlert();alert.alertStyle = .warning;alert.messageText=question
            alert.informativeText="Only this Mac’s local Activity Tracker records are affected."
            alert.addButton(withTitle:"Cancel");alert.addButton(withTitle:"Continue")
            return alert.runModal() == .alertSecondButtonReturn
        }
        do {
            switch action {
            case "newSession":recorder.resetSession();result("Started a new activity session.")
            case "retention":
                guard let n=payload["days"] as? Int, ActivityRecorder.retentionOptions.contains(n) else {return}
                let old=recorder.retentionDays
                if n>0 && (old==0 || n<old) && !confirm("Keep only the last \(n) days? Older records will be permanently deleted.") {
                    result("No changes.");return
                }
                try recorder.setRetention(n);result("Retention updated.")
            case "removeDay","removeApp","clear":
                let bundle=payload["bundle"] as? String ?? "", day=payload["day"] as? String ?? ""
                guard action=="clear" || (!bundle.isEmpty && bundle.utf8.count<=255) else { result("Choose an application first.");return }
                if action=="removeDay",!ActivityRecorder.validDay(day) {result("Choose a valid date first.");return}
                let scope=action=="clear" ? "all activity history" : action=="removeApp" ? "history for "+bundle : day+" for "+bundle
                guard confirm("Permanently delete "+scope+"?") else {result("No changes.");return}
                try recorder.removeHistory(bundle:action=="clear" ? nil : bundle,day:action=="removeDay" ? day : nil)
                result("Selected history removed.")
            case "json","csv":
                let csv=action=="csv", panel=NSSavePanel()
                panel.nameFieldStringValue=csv ? "activity-days.csv" : "activity-days.json"
                panel.allowedContentTypes=csv ? [.commaSeparatedText] : [.json]
                NSApplication.shared.setActivationPolicy(.accessory);NSApplication.shared.activate(ignoringOtherApps:true)
                panel.begin { [weak self] response in
                    guard let self,response == .OK,let url=panel.url,self.contexts[context]?.action=="control" else {return}
                    do {try self.recorder.exportHistory(csv:csv).write(to:url,options:.atomic);result("Local export saved.")}
                    catch {result(error.localizedDescription)}
                }
            case "import":
                let panel=NSOpenPanel();panel.allowedContentTypes=[.json];panel.allowsMultipleSelection=false
                panel.message="Merge missing daily application records. Existing records will not be replaced."
                NSApplication.shared.setActivationPolicy(.accessory);NSApplication.shared.activate(ignoringOtherApps:true)
                panel.begin { [weak self] response in
                    guard let self,response == .OK,let url=panel.url,self.contexts[context]?.action=="control" else {return}
                    do {
                        let v=try url.resourceValues(forKeys:[.isRegularFileKey,.fileSizeKey])
                        guard v.isRegularFile==true,let size=v.fileSize,size<=16*1024*1024 else {throw HistoryError.tooLarge}
                        let count=try self.recorder.importHistory(Data(contentsOf:url,options:.mappedIfSafe))
                        result("Merged \(count) missing daily records.")
                    } catch {result(error.localizedDescription)}
                }
            default:break
            }
        } catch {result(error.localizedDescription)}
    }

    private func drawAll() { for context in contexts.keys { draw(context) } }

    private func draw(_ context: String) {
        guard let key = contexts[context], let face = render(key) else { return }
        motion.show(face, on: context)
    }

    private func render(_ key: ActivityKey) -> KeyFace? {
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
        let tint: NSColor = recorder.isPaused ? .systemOrange : (style.accent ?? NSColor(srgbRed:1, green:0.39, blue:0.54, alpha:1))
        let titled = style.showTitle
        let decorated = style.showDecoration
        if titled { style.label(bitmap, String(heading.prefix(16)), y: 106, size: 11, color: tint) }
        var glyphTransform = CGAffineTransform.identity
        if key.action == "goal" {
            let goalPeriod = key.settings["goalPeriod"] as? String == "week" ? "week" : "today"
            let target = max(15, min(10080, (key.settings["targetMinutes"] as? NSNumber)?.intValue ?? 480))
            let current = recorder.totalSeconds(period: goalPeriod)
            let fraction = min(1, current / Double(target * 60))
            let center = CGPoint(x: 63, y: titled ? (decorated ? 63 : 58) : 72)
            let radius: CGFloat = titled ? (decorated ? 39 : 41) : 47
            bitmap.setStrokeColor(NSColor(white: 0.20, alpha: 1).cgColor)
            bitmap.setLineWidth(style.stroke + 4)
            bitmap.strokeEllipse(in: CGRect(x: center.x - radius, y: center.y - radius,
                                             width: radius * 2, height: radius * 2))
            bitmap.setStrokeColor(tint.cgColor)
            bitmap.addArc(center: center, radius: radius,
                          startAngle: .pi / 2, endAngle: .pi / 2 - 2 * .pi * fraction, clockwise: true)
            bitmap.strokePath()
            style.label(bitmap, "\(Int((current / Double(target * 60) * 100).rounded()))%",
                        y: decorated ? (titled ? 47 : 46) : center.y - 11,
                        size: decorated ? (titled ? 23 : 30) : (titled ? 33 : 37), color: .white,
                        maxWidth: decorated && titled ? 126 : radius * 2 - 12)
            style.label(bitmap, "\(Int(current / 60)) / \(target) MIN", y: titled ? 9 : 8,
                        size: titled ? 9 : 11, color: tint)
        } else if key.action == "graph" {
            let history = recorder.dailyHistory()
            let maximum = max(1, history.map(\.1).max() ?? 1)
            for (index, day) in history.enumerated() {
                let x = CGFloat((titled ? 13 : 8) + index * 16)
                let barHeight: Double = decorated ? (titled ? 44 : 60) : (titled ? 63 : 85)
                let height = CGFloat(day.1 / maximum * barHeight)
                bitmap.setFillColor(tint.cgColor)
                bitmap.fill(CGRect(x: x, y: titled ? 29 : 25, width: titled ? 10 : 14,
                                   height: max(2, height)))
            }
            style.label(bitmap, number, y: titled ? 9 : 7,
                        size: decorated ? (titled ? 13 : 18) : (titled ? 17 : 19), color: .white)
            if !titled { glyphTransform = CGAffineTransform(translationX: 0, y: 15) }
        } else {
            // Keep the source of the value legible even when there is no
            // heading: a cycling time key still needs to identify its period.
            let appName = bundle?.split(separator: ".").last.map(String.init)
            let timeframe = ["last7": "Last 7 days", "last30": "Last 30 days",
                             "lastWeek": "Last week", "lastMonth": "Last month"][period] ?? period.capitalized
            let detail = titled ? nil : (isApplication ? appName : key.action == "time" ? timeframe : nil)
            let statusY: CGFloat = decorated ? (detail == nil ? 8 : 6) : 16
            if isControl {
                style.label(bitmap, recorder.isPaused ? "RESUME" : "PAUSE",
                            y: decorated ? (titled ? 34 : 30) : (titled ? 49 : 52),
                            size: decorated ? (titled ? 18 : 30) : (titled ? 35 : 41), color: .white)
            } else {
                let needsApp = isApplication && (bundle ?? "").isEmpty
                let label = needsApp ? (titled && decorated ? "—" : "SELECT APP") : number
                style.label(bitmap, label,
                            y: decorated ? (titled ? 34 : (detail == nil ? 30 : 36)) : (titled ? 48 : 56),
                            size: decorated ? (titled ? 22 : (needsApp ? 23 : 32)) :
                                  (needsApp ? 25 : titled ? 33 : 39), color: .white)
                if let detail { style.label(bitmap, detail, y: decorated ? 20 : 34, size: 11, color: tint) }
            }
            style.label(bitmap, recorder.isPaused ? "PAUSED" : (!recorder.isSessionTrackable ? "SESSION LOCKED" : (recorder.isIdle ? "IDLE" : isControl ? "ACTIVE NOW" : "ACTIVE TIME")),
                        y: titled && decorated ? 9 : statusY,
                        size: titled && decorated ? 9 : (detail == nil ? 11 : 10), color: tint)
            if !titled {
                glyphTransform = CGAffineTransform(translationX: 0, y: 10).scaledBy(x: 1.28, y: 1.28)
            }
        }
        guard let image = bitmap.makeImage() else { return nil }
        return KeyFace(base:image, family:.activity, action:key.action, style:style,
                       compact: key.action == "goal" || key.action == "graph",
                       paused: recorder.isPaused, drawsGlyph: decorated, glyphTransform: glyphTransform)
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

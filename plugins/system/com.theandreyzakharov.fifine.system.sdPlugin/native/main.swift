import AppKit
import CoreText
import Foundation

private let prefix = "com.theandreyzakharov.fifine.system."
private let actionNames: Set<String> = ["metric", "overview", "graph", "carousel"]
private let metricNames = ["cpu", "ram", "ramUsed", "diskFree", "diskUsed", "download", "upload", "load", "uptime",
    "userCPU", "kernelCPU", "idleCPU", "cores", "gpu", "ramFree", "ramTotal", "ramWired", "compressed", "swap", "diskTotal", "load5", "load15", "thermal", "lowPower", "charge", "temperature", "cycles", "voltage", "current", "power", "health",
    "charging", "cpuTemp", "cpuPeak", "gpuTemp", "gpuPeak", "ramActive", "ramInactive",
    "ramAvailable", "ramPurgeable", "swapFree", "swapTotal", "diskOccupied"]

private let labels = [
    "temperature":"BATTERY TEMP", "cpuTemp":"CPU AVG", "gpuTemp":"GPU AVG",
    "cpuPeak":"CPU MAX", "gpuPeak":"GPU MAX", "ramAvailable":"EST AVAIL",
    "ramActive":"ACTIVE RAM", "ramInactive":"INACTIVE RAM", "ramPurgeable":"PURGEABLE",
    "swapFree":"SWAP FREE", "swapTotal":"SWAP TOTAL", "diskOccupied":"DISK",
    "diskFree":"FREE", "download":"DOWN", "upload":"UP", "voltage":"BATT VOLT",
    "power":"BATT POWER", "current":"BATT AMPS", "thermal":"THERMAL", "charging":"CHARGING"
]

struct SystemKey {
    var action: String
    var settings: [String: Any]
    var index = 0
    var lastSwitch = Date()
}

final class SystemPlugin: NSObject, URLSessionWebSocketDelegate {
    private let collector = MetricsCollector()
    private var nextSensors = Date.distantPast
    private var probing = false

    private func refreshSensors() {
        let requested = contexts.values.contains { state in
            if state.action == "overview" || state.action == "carousel" {
                return !TemperatureProbe.metrics.isDisjoint(with:state.settings["metrics"] as? [String] ?? [])
            }
            return TemperatureProbe.metrics.contains(metric(state))
        }
        guard requested, !probing, Date() >= nextSensors, DeckRuntime.isolated == nil else { return }
        probing = true
        nextSensors = Date().addingTimeInterval(6)
        TemperatureProbe.request { [weak self] values in
            self?.probing = false
            self?.collector.acceptTemperatures(values)
        }
    }
    private let uuid: String
    private let registerEvent: String
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private let frames = FrameQueue()
    private lazy var motion = KeyMotion(frames, socket)
    private var style = KeyStyle()
    private var contexts: [String: SystemKey] = [:]

    init(port: String, uuid: String, registerEvent: String) {
        self.uuid = uuid
        self.registerEvent = registerEvent
        super.init()
        collector.collect()
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        socket = session.webSocketTask(with: URL(string: "ws://127.0.0.1:\(port)")!)
        socket.resume()
        receive()
        Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            guard self?.contexts.isEmpty == false else { return }
            self?.refreshSensors()
            self?.collector.collect()
            self?.drawAll()
        }
        Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in self?.tick() }
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didOpenWithProtocol protocol: String?) {
        send(["event": registerEvent, "uuid": uuid])
    }

    private func send(_ object: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: object),
              let value = String(data: data, encoding: .utf8) else { return }
        socket.send(.string(value)) { error in
            if let error { fputs("System send: \(error)\n", stderr) }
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
            guard actionNames.contains(action) else { return }
            contexts[context] = SystemKey(action: action, settings: payload["settings"] as? [String: Any] ?? [:])
            draw(context)
        case "willDisappear": contexts.removeValue(forKey: context)
        case "didReceiveSettings":
            guard var state = contexts[context] else { return }
            state.settings = payload["settings"] as? [String: Any] ?? [:]
            contexts[context] = state
            draw(context)
        case "keyUp":
            guard var state = contexts[context] else { return }
            if state.action == "carousel" {
                state.index += 1
                state.lastSwitch = Date()
                contexts[context] = state
            } else { collector.collect() }
            draw(context)
        case "sendToPlugin":
            guard var state = contexts[context] else { return }
            if let settings = payload["settings"] as? [String: Any] {
                state.settings.merge(settings) { _, new in new }
                contexts[context] = state
                send(["event": "setSettings", "context": context, "payload": state.settings])
                draw(context)
            }
            send(["event": "sendToPropertyInspector", "context": context,
                  "action": prefix + state.action,
                  "payload": ["interfaces": collector.latest.interfaces]])
        default: break
        }
    }

    private func drawAll() { for context in contexts.keys { draw(context) } }

    private func tick() {
        for (context, var state) in contexts {
            if state.action == "carousel", state.settings["autoRotate"] as? Bool == true,
               Date().timeIntervalSince(state.lastSwitch) >= max(3, (state.settings["interval"] as? NSNumber)?.doubleValue ?? 6) {
                state.index += 1
                state.lastSwitch = Date()
                contexts[context] = state
                draw(context)
            }
        }
    }

    private func metric(_ state: SystemKey) -> String {
        if state.action == "carousel" {
            let selected = (state.settings["metrics"] as? [String] ?? ["cpu", "ram", "diskFree", "download"])
                .filter { metricNames.contains($0) }
            return selected.isEmpty ? "cpu" : selected[state.index % selected.count]
        }
        let choice = state.settings["metric"] as? String ?? "cpu"
        return metricNames.contains(choice) ? choice : "cpu"
    }

    private func interface(_ state: SystemKey) -> String {
        let requested = state.settings["interface"] as? String ?? ""
        if !requested.isEmpty { return requested }
        return collector.latest.interfaces.contains("en0") ? "en0" : (collector.latest.interfaces.first ?? "")
    }

    private func key(_ metric: String, _ state: SystemKey) -> String {
        metric == "download" || metric == "upload" ? "\(metric).\(interface(state))" : metric
    }

    private func display(_ name: String, _ value: Double?) -> (String, String, NSColor) {
        guard let value, value.isFinite else { return ("N/A", "", .gray) }
        switch name {
        case "userCPU", "kernelCPU", "idleCPU", "gpu", "health", "charge":
            return ("\(Int(value.rounded()))%", name.uppercased(), style.accent ?? .systemCyan)
        case "cores", "cycles": return (String(Int(value)), name.uppercased(), .systemCyan)
        case "charging": return (value > 0 ? "YES" : "NO", "BATTERY", .systemGreen)
        case "cpuTemp", "gpuTemp", "cpuPeak", "gpuPeak":
            return (String(format:"%.1f°C", value), "HID SENSOR", .systemOrange)
        case "lowPower": return (value > 0 ? "ON" : "OFF", "LOW POWER", .systemGreen)
        case "thermal":
            let names = ["NOMINAL", "FAIR", "SERIOUS", "CRITICAL"]
            return (names.indices.contains(Int(value)) ? names[Int(value)] : "N/A", "THERMAL STATE", value >= 2 ? .systemRed : .systemGreen)
        case "voltage", "current", "power", "temperature":
            let unit = ["voltage": "V", "current": "A", "power": "W", "temperature": "°C"][name]!
            return (String(format: "%.2f", value), "BATTERY " + unit, .systemOrange)
        case "ramTotal", "ramWired", "ramFree", "compressed", "swap", "diskTotal",
             "ramAvailable", "ramActive", "ramInactive", "ramPurgeable", "swapFree", "swapTotal", "diskOccupied":
            return (String(format: "%.2f", value), "GiB", .systemPurple)
        case "cpu": return ("\(Int(value.rounded()))%", "CPU", style.accent ?? .systemCyan)
        case "ram": return ("\(Int(value.rounded()))%", "RAM", .systemPurple)
        case "ramUsed": return (String(format: "%.1f", value), "GiB RAM", .systemPurple)
        case "diskFree": return (String(format: "%.0f", value), "GiB FREE", .systemGreen)
        case "diskUsed": return ("\(Int(value.rounded()))%", "SSD USED", .systemGreen)
        case "download", "upload":
            let mb = value / 1_048_576
            return mb >= 1 ? (String(format: "%.1f", mb), "MiB/s", .systemBlue)
                : (String(format: "%.0f", value / 1024), "KiB/s", .systemBlue)
        case "load", "load5", "load15": return (String(format: "%.2f", value), "LOAD", .systemOrange)
        case "uptime": return (String(format: "%.1f", value), "HOURS UP", .systemYellow)
        default: return ("N/A", "", .gray)
        }
    }

    private func draw(_ context: String) {
        guard let key = contexts[context], let face = render(key) else { return }
        motion.show(face, on: context)
    }

    private func render(_ state: SystemKey) -> KeyFace? {
        style = KeyStyle(state.settings)
        guard let image = CGContext(data: nil, width: 126, height: 126, bitsPerComponent: 8,
                                    bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        image.setFillColor(style.background.cgColor)
        image.fill(CGRect(x: 0, y: 0, width: 126, height: 126))
        var gauge: CGFloat?
        if state.action == "overview" {
            style.label(image, "SYSTEM", y: 107, size: 12, color: .white)
            let names = (state.settings["metrics"] as? [String] ?? ["cpu", "ram", "diskFree", "download"])
                .filter { metricNames.contains($0) }
            for (index, name) in names.prefix(4).enumerated() {
                let (value, unit, tint) = display(name, collector.latest.values[key(name, state)])
                let heading = labels[name] ?? name.uppercased()
                let suffix: String
                if unit.hasPrefix("GiB") { suffix = " GiB" }
                else if unit.hasPrefix("BATTERY ") { suffix = " " + unit.dropFirst(8) }
                else if ["download","upload"].contains(name) { suffix = " " + unit }
                else if name == "uptime" && !unit.isEmpty { suffix = " h" }
                else { suffix = "" }
                let row = "\(heading)  \(value)\(suffix)"
                style.label(image, row, y: CGFloat(61 - index * 17), size: 11, color: tint)
            }
        } else {
            let name = metric(state)
            let metricKey = key(name, state)
            let value = collector.latest.values[metricKey]
            let (number, unit, defaultTint) = display(name, value)
            let tint = style.accent ?? defaultTint
            style.label(image, labels[name] ?? name.uppercased(), y: 107, size: 11, color: tint)
            if state.action == "graph" {
                let span = max(5, min(60, state.settings["samples"] as? Int ?? 60))
                let points = Array((collector.history[metricKey] ?? []).suffix(span))
                let minimum = min(0, points.min() ?? 0)
                let maximum = ["cpu", "gpu", "ram", "diskUsed"].contains(name) ? 100 : max(1, (points.max() ?? 1) * 1.2)
                if points.count > 1 {
                    image.setStrokeColor(tint.cgColor)
                    image.setLineWidth(2)
                    for (index, point) in points.enumerated() {
                        let x = CGFloat(12 + 102 * Double(index) / Double(max(1, points.count - 1)))
                        let y = CGFloat(20 + 25 * min(1, max(0, (point - minimum) / (maximum - minimum))))
                        if index == 0 { image.move(to: CGPoint(x: x, y: y)) }
                        else { image.addLine(to: CGPoint(x: x, y: y)) }
                    }
                    image.strokePath()
                }
                style.label(image, number, y: 53, size: 18, color: .white)
            } else {
                if ["cpu","gpu","ram","diskUsed","charge","health","userCPU","kernelCPU","idleCPU"].contains(name),
                   let value { gauge = CGFloat(value) }
                style.label(image, number, y: 34, size: number.count > 5 ? 21 : 26, color: .white)
            }
            let subtitle = value == nil ? (TemperatureProbe.metrics.contains(name) ? "NO HID SENSOR" : "UNAVAILABLE") : name == "cores" ? "LOGICAL CPU" : name == "cycles" ? "BATTERY CYCLES" : unit
            style.label(image, subtitle.isEmpty || subtitle == name.uppercased() ? (state.action == "carousel" ? "METRIC CAROUSEL" : "SYSTEM MONITOR") : subtitle,
                  y: 9, size: 9, color: tint)
        }
        guard let cgImage = image.makeImage() else { return nil }
        return KeyFace(base:cgImage, family:.system, action:state.action, style:style, value: gauge, compact: state.action == "graph" || state.action == "overview")
    }


}

let arguments = ProcessInfo.processInfo.arguments
if arguments.dropFirst() == ["--temperatures"] {
    guard DeckRuntime.isolated == nil else { exit(1) }
    alarm(3)
    if let data = try? JSONEncoder().encode(TemperatureProbe.read()) {
        FileHandle.standardOutput.write(data)
    }
    exit(0)
}
func argument(_ name: String) -> String? {
    guard let index = arguments.firstIndex(of: name), arguments.indices.contains(index + 1) else { return nil }
    return arguments[index + 1]
}
guard let port = argument("-port"), let number = UInt16(port), number > 0, let uuid = argument("-pluginUUID"),
      let event = argument("-registerEvent") else {
    fputs("Missing StreamDock launch arguments\n", stderr)
    exit(2)
}
let plugin = SystemPlugin(port: port, uuid: uuid, registerEvent: event)
RunLoop.main.run()

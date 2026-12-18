import AppKit
import CoreText
import Foundation

private let prefix = "com.theandreyzakharov.fifine.system."
private let actionNames: Set<String> = ["metric", "overview", "graph", "carousel"]
private let metricNames = ["cpu", "ram", "ramUsed", "diskFree", "diskUsed", "download", "upload", "load", "uptime",
    "userCPU", "kernelCPU", "idleCPU", "cores", "gpu", "ramFree", "ramTotal", "ramWired", "compressed", "swap", "diskTotal", "load5", "load15", "thermal", "lowPower", "charge", "temperature", "cycles", "voltage", "current", "power", "health",
    "charging", "cpuTemp", "cpuPeak", "gpuTemp", "gpuPeak", "ramActive", "ramInactive",
    "ramAvailable", "ramPurgeable", "swapFree", "swapTotal", "diskOccupied"]

private let defaultMetrics = ["cpu", "ram", "diskFree", "download"]
private let sampledCPU: Set<String> = ["cpu", "userCPU", "kernelCPU", "idleCPU"]

private struct SystemAvailability: Equatable {
    let interfaces: [String]
    let available: [String]
    let live: [String]

    var payload: [String:Any] {
        ["interfaces": interfaces, "availableMetrics": available, "liveMetrics": live]
    }
}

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
    #if FIFINE_SYSTEM_TITLE_TEST
    private var fixtureURL: URL?
    #endif

    private func collectMetrics() {
        #if FIFINE_SYSTEM_TITLE_TEST
        if let fixtureURL {
            if let data = try? Data(contentsOf:fixtureURL),
               let fixture = try? JSONDecoder().decode([String:[Double]].self,from:data) {
                collector.acceptFixture(fixture)
            }
            return
        }
        #endif
        collector.collect()
    }
    private var nextSensors = Date.distantPast
    private var probing = false

    private func refreshSensors() {
        // Opening the selector can discover supported sensors even if no key has
        // selected them yet. Otherwise, only keep probing saved die-temperature keys.
        let requested = !inspectors.isEmpty || contexts.values.contains { state in
            let names = (state.action == "overview" || state.action == "carousel") ? selection(state) : [metric(state)]
            return !TemperatureProbe.metrics.isDisjoint(with: names)
        }
        guard requested, !probing, Date() >= nextSensors, DeckRuntime.isolated == nil else { return }
        probing = true
        TemperatureProbe.request { [weak self] values in
            guard let self else { return }
            self.probing = false
            // Unsupported Macs don't need a new process every sampling interval.
            self.nextSensors = Date().addingTimeInterval(values.isEmpty ? 60 : 6)
            self.collector.acceptTemperatures(values)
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
    private var inspectors: [String: SystemAvailability] = [:]

    init(port: String, uuid: String, registerEvent: String) {
        self.uuid = uuid
        self.registerEvent = registerEvent
        super.init()
        #if FIFINE_SYSTEM_TITLE_TEST
        if DeckRuntime.isolated != nil {
            let candidate = DeckRuntime.home.appendingPathComponent("system-fixture.json")
            if FileManager.default.fileExists(atPath:candidate.path) { fixtureURL = candidate }
        }
        #endif
        collectMetrics()
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        socket = session.webSocketTask(with: URL(string: "ws://127.0.0.1:\(port)")!)
        socket.resume()
        receive()
        Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            guard self?.contexts.isEmpty == false else { return }
            self?.refreshSensors()
            self?.collectMetrics()
            self?.drawAll()
            self?.refreshInspectors()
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
                // The host owns our lifetime; do not leave background sampling running.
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
            refreshSensors()
            draw(context)
        case "willDisappear":
            contexts.removeValue(forKey: context)
            inspectors.removeValue(forKey: context)
        case "propertyInspectorDidAppear":
            sendAvailability(context, force:true)
            refreshSensors()
        case "propertyInspectorDidDisappear":
            inspectors.removeValue(forKey:context)
        case "didReceiveSettings":
            guard var state = contexts[context] else { return }
            let previous = selection(state)
            state.settings = payload["settings"] as? [String: Any] ?? [:]
            if selection(state) != previous { state.index = 0 }
            contexts[context] = state
            refreshSensors()
            draw(context)
            if inspectors[context] != nil { sendAvailability(context) }
        case "keyUp":
            guard var state = contexts[context] else { return }
            if state.action == "carousel" {
                advance(&state)
                contexts[context] = state
            } else { collectMetrics(); refreshInspectors() }
            draw(context)
        case "sendToPlugin":
            guard var state = contexts[context] else { return }
            if let settings = payload["settings"] as? [String: Any] {
                let previous = selection(state)
                state.settings.merge(settings) { _, new in new }
                if selection(state) != previous { state.index = 0 }
                contexts[context] = state
                send(["event": "setSettings", "context": context, "payload": state.settings])
                draw(context)
            }
            sendAvailability(context, force:payload["request"] != nil)
            refreshSensors()
        default: break
        }
    }

    private func refreshInspectors() {
        for context in Array(inspectors.keys) { sendAvailability(context) }
    }

    private func sendAvailability(_ context: String, force: Bool = false) {
        guard let state = contexts[context] else { return }
        let readings = SystemAvailability(interfaces:collector.latest.interfaces,
            available:metricNames.filter { supported($0,state) },
            live:metricNames.filter { collector.latest.values[key($0,state)] != nil })
        guard force || inspectors[context] != readings else { return }
        inspectors[context] = readings
        send(["event":"sendToPropertyInspector", "context":context,
              "action":prefix + state.action, "payload":readings.payload])
    }

    private func drawAll() { for context in Array(contexts.keys) { draw(context) } }

    private func tick() {
        for (context, var state) in contexts {
            if state.action == "carousel", state.settings["autoRotate"] as? Bool == true,
               Date().timeIntervalSince(state.lastSwitch) >= max(3, (state.settings["interval"] as? NSNumber)?.doubleValue ?? 6) {
                advance(&state)
                contexts[context] = state
                draw(context)
            }
        }
    }

    private func selection(_ state: SystemKey) -> [String] {
        var seen = Set<String>()
        return (state.settings["metrics"] as? [String] ?? defaultMetrics)
            .filter { metricNames.contains($0) && seen.insert($0).inserted }
    }

    private func metric(_ state: SystemKey) -> String {
        let choice = state.settings["metric"] as? String ?? "cpu"
        return metricNames.contains(choice) ? choice : "cpu"
    }

    // Keep the rotation anchored to the saved order, not a filtered array
    // that shifts underneath us when a reading disappears or comes back.
    private func carouselPosition(_ state: SystemKey, _ names: [String]) -> Int? {
        guard !names.isEmpty else { return nil }
        return (0..<names.count).lazy.map { (state.index + $0) % names.count }
            .first { collector.latest.values[key(names[$0],state)] != nil }
    }

    private func advance(_ state: inout SystemKey) {
        let names = selection(state)
        if let current = carouselPosition(state,names) { state.index = (current + 1) % names.count }
        state.lastSwitch = Date()
    }

    private func supported(_ name: String, _ state: SystemKey) -> Bool {
        if name == "download" || name == "upload" {
            return collector.latest.interfaces.contains(interface(state))
        }
        return collector.observed.contains(name)
    }

    private func missingStatus(_ name: String, _ state: SystemKey) -> String {
        if TemperatureProbe.metrics.contains(name), probing && !supported(name,state) { return "CHECKING SENSOR" }
        if name == "download" || name == "upload" {
            guard collector.latest.interfaces.contains(interface(state)) else { return "INTERFACE OFFLINE" }
            return collector.observed.contains(key(name,state)) ? "NO CURRENT DATA" : "SAMPLING"
        }
        if sampledCPU.contains(name), collector.collectedIntervals < 2 { return "SAMPLING" }
        return collector.observed.contains(key(name,state)) ? "NO CURRENT DATA" : "NOT EXPOSED"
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
        guard let value, value.isFinite else { return ("—", "", .gray) }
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
        guard var key = contexts[context] else { return }
        if key.action == "carousel", let current = carouselPosition(key,selection(key)), key.index != current {
            // When a page disappears, anchor to the page actually shown. A
            // recovered metric rejoins the next rotation instead of jumping in.
            key.index = current
            contexts[context] = key
        }
        if let face = render(key) { motion.show(face, on: context) }
    }

    private func render(_ state: SystemKey) -> KeyFace? {
        style = KeyStyle(state.settings)
        guard let image = CGContext(data: nil, width: 126, height: 126, bitsPerComponent: 8,
                                    bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        image.setFillColor(style.background.cgColor)
        image.fill(CGRect(x: 0, y: 0, width: 126, height: 126))
        var gauge: CGFloat?
        let expanded = !style.showTitle
        let bare = !style.showDecoration
        if state.action == "overview" {
            style.label(image, "SYSTEM", y: 107, size: 12, color: .white)
            let names = selection(state).filter { collector.latest.values[key($0,state)] != nil }
            if names.isEmpty {
                style.label(image, "NO READINGS", y: bare ? (expanded ? 56 : 52) : (expanded ? 47 : 39),
                            size: bare ? 17 : (expanded ? 15 : 11), color: .gray)
            }
            for (index, name) in names.prefix(4).enumerated() {
                let (value, unit, tint) = display(name, collector.latest.values[key(name, state)])
                let heading = labels[name] ?? name.uppercased()
                let suffix: String
                if unit.hasPrefix("GiB") { suffix = " GiB" }
                else if unit.hasPrefix("BATTERY ") { suffix = " " + unit.dropFirst(8) }
                else if ["download","upload"].contains(name) { suffix = " " + unit }
                else if name == "uptime" && !unit.isEmpty { suffix = " h" }
                else { suffix = "" }
                if bare || expanded {
                    let y = CGFloat(bare ? (expanded ? 88 : 83) - index*22 : 70 - index*20)
                    style.label(image, heading, x:34, y:y, size:bare ? 12 : 11, color:tint,maxWidth:49)
                    style.label(image, value + suffix, x:91, y:y, size:bare ? 15 : 13, color:.white,maxWidth:54)
                } else {
                    style.label(image, "\(heading)  \(value)\(suffix)", y:CGFloat(61-index*17), size:11, color:tint)
                }
            }
        } else {
            let name = {
                guard state.action == "carousel" else { return metric(state) }
                let names = selection(state)
                return carouselPosition(state,names).map { names[$0] } ?? ""
            }()
            if name.isEmpty {
                style.label(image, "CAROUSEL", y: 107, size: 11, color: .white)
                style.label(image, "NO READINGS", y: bare ? (expanded ? 56 : 52) : (expanded ? 47 : 39),
                            size: bare ? 17 : (expanded ? 15 : 11), color: .gray)
            } else {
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
                        image.setLineWidth(expanded ? 2.5 : 2)
                        let plotMinX: Double = bare ? 7 : expanded ? 8 : 12
                        let plotWidth: Double = bare ? 112 : expanded ? 110 : 102
                        let plotHeight: Double = bare ? (expanded ? 49 : 44) : (expanded ? 33 : 25)
                        for (index, point) in points.enumerated() {
                            let x = CGFloat(plotMinX + plotWidth * Double(index) / Double(max(1, points.count - 1)))
                            let y = CGFloat(20 + plotHeight * min(1, max(0, (point - minimum) / (maximum - minimum))))
                            if index == 0 { image.move(to: CGPoint(x: x, y: y)) }
                            else { image.addLine(to: CGPoint(x: x, y: y)) }
                        }
                        image.strokePath()
                    }
                    let numberY: CGFloat = bare ? (points.count > 1 ? (expanded ? 81 : 75) : (expanded ? 54 : 50))
                                                 : (expanded ? (points.count > 1 ? 61 : 48) : 53)
                    let numberSize: CGFloat = bare ? (points.count > 1 ? 25 : 33)
                                                    : (expanded ? (points.count > 1 ? 23 : 28) : 18)
                    style.label(image, number, y: numberY, size: numberSize, color: .white)
                } else {
                    if ["cpu","gpu","ram","diskUsed","charge","health","userCPU","kernelCPU","idleCPU"].contains(name),
                       let value { gauge = CGFloat(value) }
                    if bare, let gauge {
                        // An unanimated data bar preserves the percentage encoded by the dial.
                        let bar = CGRect(x:13,y:expanded ? 39 : 33,width:100,height:7)
                        image.setFillColor(style.foreground.withAlphaComponent(0.22).cgColor)
                        image.fill(bar)
                        image.setFillColor(tint.cgColor)
                        image.fill(CGRect(x:bar.minX,y:bar.minY,width:bar.width*max(0,min(1,gauge/100)),height:bar.height))
                    }
                    let numberY: CGFloat = bare ? (gauge == nil ? (expanded ? 54 : 50) : (expanded ? 58 : 52))
                                                 : (expanded ? 41 : 34)
                    let numberSize: CGFloat = bare ? (number.count > 5 ? 28 : 36)
                                                    : (expanded ? (number.count > 5 ? 25 : 32) : (number.count > 5 ? 21 : 26))
                    style.label(image, number, y:numberY,size:numberSize,color:.white)
                }
                let subtitle = value == nil ? missingStatus(name,state) : name == "cores" ? "LOGICAL CPU" : name == "cycles" ? "BATTERY CYCLES" : unit
                if expanded && (state.action == "carousel" || value == nil) {
                    let metricName = labels[name] ?? name.uppercased()
                    // The key keeps naming whichever metric is active when its banner is hidden.
                    let distinctSubtitle = !subtitle.isEmpty && subtitle != metricName && subtitle != name.uppercased()
                    if distinctSubtitle {
                        style.label(image, metricName, y: 25, size: 9, color: tint)
                    }
                    style.label(image, distinctSubtitle ? subtitle : metricName,y:10,size:10,color:tint)
                } else {
                    style.label(image, subtitle.isEmpty || subtitle == name.uppercased() ? (state.action == "carousel" ? "METRIC CAROUSEL" : "SYSTEM MONITOR") : subtitle,
                          y: expanded ? 10 : 9, size: expanded ? 10 : 9, color: tint)
                }
            }
        }
        guard let cgImage = image.makeImage() else { return nil }
        return KeyFace(base:cgImage, family:.system, action:state.action, style:style, value: gauge, compact: state.action == "graph" || state.action == "overview",
                       drawsGlyph:style.showDecoration, glyphTransform:expanded ? CGAffineTransform(a:1.20,b:0,c:0,d:1.20,tx:0,ty:7) : .identity)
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

import AppKit
import CoreText
import Foundation
import IOKit.ps

private let prefix = "com.theandreyzakharov.fifine.battery."
private let actions: Set<String> = ["device", "carousel", "overview"]

struct BatteryDevice: Codable {
    var id: String
    var name: String
    var level: Int?
    var charging: Bool
    var connected: Bool
    var lastSeen: Date
}

struct KeyState {
    var action: String
    var settings: [String: Any]
    var index = 0
    var lastSwitch = Date()
}

final class BatteryPlugin: NSObject, URLSessionWebSocketDelegate {
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private var contexts: [String: KeyState] = [:]
    private var known: [String: BatteryDevice] = [:]
    private var phase: CGFloat = 0
    private let uuid: String
    private let registerEvent: String
    private let registryURL: URL

    init(port: String, uuid: String, registerEvent: String) {
        self.uuid = uuid
        self.registerEvent = registerEvent
        let support = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/FIFINEPluginSuite", isDirectory: true)
        try? FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        registryURL = support.appendingPathComponent("battery-devices.json")
        if let data = try? Data(contentsOf: registryURL),
           let saved = try? JSONDecoder().decode([String: BatteryDevice].self, from: data) {
            known = saved.mapValues { value in
                var offline = value
                offline.connected = false
                return offline
            }
        }
        super.init()
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        socket = session.webSocketTask(with: URL(string: "ws://127.0.0.1:\(port)")!)
        socket.resume()
        receive()
        refreshDevices()
        Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in self?.tick() }
        Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in self?.refreshDevices() }
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didOpenWithProtocol protocol: String?) {
        send(["event": registerEvent, "uuid": uuid])
    }

    private func send(_ object: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: object),
              let value = String(data: data, encoding: .utf8) else { return }
        socket.send(.string(value)) { error in
            if let error { fputs("Battery send: \(error)\n", stderr) }
        }
    }

    private func receive() {
        socket.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let message):
                if case .string(let text) = message,
                   let data = text.data(using: .utf8),
                   let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    DispatchQueue.main.async { self.handle(object) }
                }
                self.receive()
            case .failure(let error):
                fputs("Battery receive: \(error)\n", stderr)
            }
        }
    }

    private func handle(_ message: [String: Any]) {
        guard let event = message["event"] as? String,
              let context = message["context"] as? String else { return }
        let action = (message["action"] as? String)?.replacingOccurrences(of: prefix, with: "") ?? ""
        let payload = message["payload"] as? [String: Any] ?? [:]
        switch event {
        case "willAppear":
            guard actions.contains(action) else { return }
            contexts[context] = KeyState(action: action, settings: payload["settings"] as? [String: Any] ?? [:])
            draw(context)
        case "willDisappear":
            contexts.removeValue(forKey: context)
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
                draw(context)
            } else { refreshDevices() }
        case "sendToPlugin":
            guard var state = contexts[context] else { return }
            if let forgotten = payload["forget"] as? String, known[forgotten]?.connected == false {
                known.removeValue(forKey: forgotten)
                persistDevices()
                for key in Array(contexts.keys) {
                    guard var bound = contexts[key] else { continue }
                    if bound.settings["deviceId"] as? String == forgotten { bound.settings.removeValue(forKey: "deviceId") }
                    if let ids = bound.settings["deviceIds"] as? [String] {
                        bound.settings["deviceIds"] = ids.filter { $0 != forgotten }
                    }
                    contexts[key] = bound
                    send(["event": "setSettings", "context": key, "payload": bound.settings])
                    draw(key)
                    sendDevices(key)
                }
            }
            if let settings = payload["settings"] as? [String: Any] {
                state.settings.merge(settings) { _, new in new }
                contexts[context] = state
                send(["event": "setSettings", "context": context, "payload": state.settings])
                draw(context)
            }
            sendDevices(context)
        default: break
        }
    }

    private func refreshDevices() {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else { return }
        var next = known.mapValues { value in
            var offline = value
            offline.connected = false
            return offline
        }
        for source in sources {
            guard let data = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any],
                  let serial = data[kIOPSHardwareSerialNumberKey] as? String, !serial.isEmpty else { continue }
            let id = "iops:\(serial)"
            let name = (data[kIOPSTransportTypeKey] as? String) == "Internal"
                ? "MacBook" : (data[kIOPSNameKey] as? String ?? "Battery")
            let current = data[kIOPSCurrentCapacityKey] as? Int
            let maximum = data[kIOPSMaxCapacityKey] as? Int
            let level = current.flatMap { value in maximum.flatMap { capacity in
                capacity > 0 ? min(100, Swift.max(0, Int((Double(value) / Double(capacity) * 100).rounded()))) : nil
            } }
            next[id] = BatteryDevice(id: id, name: name, level: level,
                                     charging: data[kIOPSIsChargingKey] as? Bool ?? false,
                                     connected: data[kIOPSIsPresentKey] as? Bool ?? true, lastSeen: Date())
        }
        known = next
        persistDevices()
        for context in contexts.keys { draw(context); sendDevices(context) }
    }

    private func persistDevices() {
        if let encoded = try? JSONEncoder().encode(known) { try? encoded.write(to: registryURL, options: .atomic) }
    }

    private func sendDevices(_ context: String) {
        guard let state = contexts[context] else { return }
        let list: [[String: Any]] = known.values.sorted { $0.name < $1.name }.map {
            ["id": $0.id, "name": $0.name, "level": $0.level as Any? ?? NSNull(),
             "connected": $0.connected, "charging": $0.charging]
        }
        send(["event": "sendToPropertyInspector", "context": context,
              "action": prefix + state.action, "payload": ["devices": list]])
    }

    private func tick() {
        phase += 0.22
        for (context, var state) in contexts {
            if state.action == "carousel", state.settings["autoRotate"] as? Bool == true,
               Date().timeIntervalSince(state.lastSwitch) >= max(3, state.settings["interval"] as? Double ?? 10) {
                state.index += 1
                state.lastSwitch = Date()
                contexts[context] = state
            }
            draw(context)
        }
    }

    private func draw(_ context: String) {
        guard let state = contexts[context], let image = render(state),
              let encoded = image.base64EncodedString() as String? else { return }
        send(["event": "setImage", "context": context,
              "payload": ["target": 0, "image": "data:image/png;base64,\(encoded)"]])
    }

    private func render(_ state: KeyState) -> Data? {
        let width = 126
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let bitmap = CGContext(data: nil, width: width, height: width,
                                     bitsPerComponent: 8, bytesPerRow: 0, space: colorSpace,
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        bitmap.setFillColor(NSColor(calibratedRed: 0.02, green: 0.03, blue: 0.05, alpha: 1).cgColor)
        bitmap.fill(CGRect(x: 0, y: 0, width: width, height: width))
        let ids = (state.settings["deviceIds"] as? [String] ?? [])
        let chosen = state.settings["deviceId"] as? String
        let available = known.values.sorted { $0.name < $1.name }
        let devices = ids.isEmpty ? available : ids.compactMap { known[$0] }

        if state.action == "overview" {
            label(bitmap, "BATTERIES", y: 106, size: 12, color: .white)
            if devices.isEmpty { label(bitmap, "NO DEVICES", y: 57, size: 14, color: .gray) }
            for (index, device) in devices.prefix(3).enumerated() {
                let text = "\(String(device.name.prefix(8)).uppercased())  \(device.level.map { "\($0)%" } ?? "—")"
                label(bitmap, text, y: CGFloat(80 - index * 25), size: 12,
                      color: device.connected ? .white : .gray)
            }
        } else {
            let device: BatteryDevice? = state.action == "carousel"
                ? (devices.isEmpty ? nil : devices[state.index % devices.count])
                : chosen.flatMap { known[$0] }
            let name = device?.name ?? (state.action == "device" ? "SELECT DEVICE" : "NO DEVICES")
            let level = device?.level
            let connected = device?.connected ?? false
            let tint: NSColor = !connected ? .gray : (device?.charging == true ? .systemCyan
                : (level ?? 0) < 15 ? .systemRed : (level ?? 0) < 30 ? .systemOrange
                : (level ?? 0) < 60 ? .systemYellow : .systemGreen)
            label(bitmap, String(name.prefix(15)).uppercased(), y: 106, size: 11, color: .white)
            bitmap.setLineWidth(5)
            bitmap.setStrokeColor(NSColor(white: 0.20, alpha: 1).cgColor)
            bitmap.strokeEllipse(in: CGRect(x: 28, y: 26, width: 70, height: 70))
            bitmap.setStrokeColor(tint.cgColor)
            bitmap.setLineCap(.round)
            bitmap.addArc(center: CGPoint(x: 63, y: 61), radius: 35,
                          startAngle: .pi / 2, endAngle: .pi / 2 + 2 * .pi * CGFloat(level ?? 0) / 100,
                          clockwise: false)
            bitmap.strokePath()
            bitmap.setStrokeColor(NSColor.systemCyan.cgColor)
            bitmap.setLineWidth(2)
            bitmap.addArc(center: CGPoint(x: 63, y: 61), radius: 42,
                          startAngle: phase, endAngle: phase + 0.32, clockwise: false)
            bitmap.strokePath()
            label(bitmap, connected ? level.map { "\($0)%" } ?? "—" : "—", y: 55,
                  size: 25, color: connected ? .white : .gray)
            let footer = !connected ? (level.map { "LAST \($0)%" } ?? "OFFLINE")
                : (device?.charging == true ? "CHARGING" : "CONNECTED")
            label(bitmap, footer, y: 9, size: 9, color: tint)
            if state.action == "carousel", !devices.isEmpty {
                label(bitmap, "\(state.index % devices.count + 1)/\(devices.count)", y: 98, size: 8, color: .systemCyan)
            }
        }
        guard let image = bitmap.makeImage() else { return nil }
        return NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
    }

    private func label(_ context: CGContext, _ value: String, y: CGFloat, size: CGFloat, color: NSColor) {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: size, weight: .semibold), .foregroundColor: color
        ]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: value, attributes: attributes))
        let width = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
        context.textPosition = CGPoint(x: (126 - width) / 2, y: y)
        CTLineDraw(line, context)
    }
}

let arguments = ProcessInfo.processInfo.arguments
func argument(_ name: String) -> String? {
    guard let index = arguments.firstIndex(of: name), arguments.indices.contains(index + 1) else { return nil }
    return arguments[index + 1]
}
guard let port = argument("-port"), let uuid = argument("-pluginUUID"),
      let event = argument("-registerEvent") else {
    fputs("Missing StreamDock launch arguments\n", stderr)
    exit(2)
}
let plugin = BatteryPlugin(port: port, uuid: uuid, registerEvent: event)
RunLoop.main.run()

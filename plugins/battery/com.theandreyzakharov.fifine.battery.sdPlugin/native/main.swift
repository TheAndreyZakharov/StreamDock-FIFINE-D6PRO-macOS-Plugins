import AppKit
import CoreText
import Foundation
import IOKit.ps
import IOKit

private let prefix = "com.theandreyzakharov.fifine.battery."
private let actions: Set<String> = ["device", "carousel", "overview"]

struct KeyState {
    var action: String
    var settings: [String: Any]
    var index = 0
    var lastSwitch = Date()
}

final class BatteryPlugin: NSObject, URLSessionWebSocketDelegate {
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private let frames = FrameQueue()
    private lazy var motion = KeyMotion(frames, socket)
    private var style = KeyStyle()
    private var contexts: [String: KeyState] = [:]
    private var known: [String: BatteryDevice] = [:]
    private let uuid: String
    private let registerEvent: String
    private let registryURL: URL
    private var scanning = false
    private var lastScan = Date.distantPast

    init(port: String, uuid: String, registerEvent: String) {
        self.uuid = uuid
        self.registerEvent = registerEvent
        let support = DeckRuntime.home
            .appendingPathComponent("Library/Application Support/FIFINEPluginSuite", isDirectory: true)
        try? FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        registryURL = support.appendingPathComponent("battery-devices.json")
        if let data = try? Data(contentsOf: registryURL),
           let saved = try? JSONDecoder().decode([String: BatteryDevice].self, from: data) {
            known = saved.mapValues { value in
                var offline = value
                offline.connected = false
                offline.stale = true
                offline.charging = false
                return offline
            }
        }
        super.init()
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        socket = session.webSocketTask(with: URL(string: "ws://127.0.0.1:\(port)")!)
        socket.resume()
        receive()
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
            contexts[context] = KeyState(action: action, settings: payload["settings"] as? [String: Any] ?? [:])
            draw(context)
            if Date().timeIntervalSince(lastScan) >= 30 { refreshDevices() }
        case "willDisappear":
            contexts.removeValue(forKey: context)
        case "didReceiveSettings":
            guard var state = contexts[context] else { return }
            state.settings = payload["settings"] as? [String: Any] ?? [:]
            contexts[context] = state
            draw(context)
            sendDevices(context)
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
                let previous = known
                known.removeValue(forKey: forgotten)
                persistDevices()
                for key in Array(contexts.keys) {
                    guard var bound = contexts[key] else { continue }
                    if let id = bound.settings["deviceId"] as? String,
                       DeviceRegistry.resolve(id,in:previous)?.id == forgotten {
                        bound.settings.removeValue(forKey:"deviceId")
                    }
                    if let ids = bound.settings["deviceIds"] as? [String] {
                        bound.settings["deviceIds"] = ids.filter { DeviceRegistry.resolve($0,in:previous)?.id != forgotten }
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

    // Query published properties only. Opening HID devices to read events would
    // require additional privileges and is unnecessary for battery reporting.
    private func hidDevices() -> [BatteryDevice] {
        var devices: [String: BatteryDevice] = [:]
        for service in ["IOHIDDevice", "IOHIDEventService", "AppleDeviceManagementHIDEventService",
                        "AppleBluetoothHIDKeyboard", "AppleBluetoothHIDMouse", "AppleHSBluetoothDevice"] {
            var iterator: io_iterator_t = 0
            guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching(service), &iterator) == KERN_SUCCESS else { continue }
            defer { IOObjectRelease(iterator) }
            while case let entry = IOIteratorNext(iterator), entry != 0 {
                defer { IOObjectRelease(entry) }
                func property(_ key: String) -> Any? {
                    IORegistryEntryCreateCFProperty(entry, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue()
                }
                func inheritedBluetoothAddress(_ key: String) -> Any? {
                    IORegistryEntrySearchCFProperty(entry, kIOServicePlane, key as CFString, kCFAllocatorDefault,
                        IOOptionBits(kIORegistryIterateRecursively | kIORegistryIterateParents))
                }
                let level = ["BatteryPercent","BatteryPercentCombined","BatteryPercentSingle"].lazy
                    .compactMap { BluetoothReport.percentage(property($0)) }.first
                let primary = ["SerialNumber","DeviceAddress","BluetoothAddress","PhysicalDeviceUniqueID"].compactMap { property($0) }
                let fallback = ["BluetoothAddress","Bluetooth Device Address","PhysicalDeviceUniqueID"].compactMap { inheritedBluetoothAddress($0) }
                let aliases = (primary + fallback).compactMap(DeviceRegistry.identifier)
                guard let serial = aliases.first else { continue }
                let transport = property("Transport") as? String ?? ""
                guard level != nil || transport.lowercased().contains("bluetooth") else { continue }
                let id = "hid:" + serial
                let allAliases = Array(Set(aliases + (devices[id]?.aliases ?? []))).sorted()
                if level == nil && devices[id]?.level != nil {
                    devices[id]?.aliases = allAliases
                    continue
                }
                let name = property("Product") as? String ?? property("ProductName") as? String
                    ?? property("Bluetooth Product Name") as? String ?? "HID"
                let usage = (property("PrimaryUsagePage") as? Int) == 1 ? property("PrimaryUsage") as? Int : nil
                let hint = [2:"mouse",5:"gamepad",6:"keyboard"][usage ?? -1] ?? ""
                devices[id] = BatteryDevice(id:id, name:name, level:level,
                    charging:property("BatteryIsCharging") as? Bool ?? false, connected:true, lastSeen:Date(),
                    source:"HID", aliases:allAliases, kind:DeviceRegistry.kind(name,hint:hint))
            }
        }
        return Array(devices.values)
    }

    private func powerSources() -> [BatteryDevice] {
        var power: [BatteryDevice] = []
        if let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
           let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] {
            for source in sources {
                guard let data = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any] else { continue }
                let internalBattery = data[kIOPSTransportTypeKey] as? String == "Internal"
                let aliases = [kIOPSHardwareSerialNumberKey, "Bluetooth Address", "DeviceAddress"]
                    .compactMap { DeviceRegistry.identifier(data[$0]) }
                guard let serial = aliases.first ?? (internalBattery ? "internal-mac" : nil) else { continue }
                let id = "iops:" + serial
                let name = internalBattery ? "MacBook" : (data[kIOPSNameKey] as? String ?? "Battery")
                let level = DeviceRegistry.capacity(current:data[kIOPSCurrentCapacityKey] as? Int,
                                                    maximum:data[kIOPSMaxCapacityKey] as? Int)
                power.append(BatteryDevice(id: id, name: name, level: level,
                    charging: data[kIOPSIsChargingKey] as? Bool ?? false,
                    connected: data[kIOPSIsPresentKey] as? Bool ?? true,
                    lastSeen:Date(), stale:level == nil, source:"Power Sources", aliases:aliases,
                    kind:DeviceRegistry.kind(name)))
            }
        }
        return power
    }

    private func refreshDevices() {
        guard !contexts.isEmpty, !scanning else { return }
        if DeckRuntime.isolated != nil {
            guard let fixture = try? Data(contentsOf:DeckRuntime.home.appendingPathComponent("battery-accessory-fixture.xml"))
            else { return }
            let hidFixture = try? Data(contentsOf:DeckRuntime.home.appendingPathComponent("battery-hid-fixture.json"))
            let simulatedHID = hidFixture.flatMap { try? JSONDecoder().decode([BatteryDevice].self,from:$0) } ?? []
            known = DeviceRegistry.merge(known:known,hid:simulatedHID,power:AccessoryPower.parse(fixture))
            lastScan = Date()
            return
        }
        scanning = true
        lastScan = Date()
        DispatchQueue.global(qos:.utility).async { [weak self] in
            guard let self else { return }
            let bluetooth = BluetoothReport.connected()
            let hid = self.hidDevices(), power = self.powerSources() + AccessoryPower.connected()
            DispatchQueue.main.async {
                self.scanning = false
                self.known = DeviceRegistry.merge(known:self.known, hid:hid, power:power, bluetooth:bluetooth)
                self.persistDevices()
                for context in self.contexts.keys { self.draw(context); self.sendDevices(context) }
            }
        }
    }

    private func persistDevices() {
        if let encoded = try? JSONEncoder().encode(known) { try? encoded.write(to: registryURL, options: .atomic) }
    }

    private func sendDevices(_ context: String) {
        guard let state = contexts[context] else { return }
        var bindings: [String:String] = [:]
        let ids = state.settings["deviceIds"] as? [String] ?? []
        for id in ids + [state.settings["deviceId"] as? String ?? ""] where !id.isEmpty {
            if let resolved = DeviceRegistry.resolve(id,in:known), resolved.id != id {
                bindings[id] = resolved.id
            }
        }
        let list: [[String: Any]] = known.values.filter(\.hasReading).sorted { $0.name < $1.name }.map {
            ["id": $0.id, "name": $0.name, "level": $0.level as Any? ?? NSNull(),
             "connected": $0.connected, "charging": $0.charging, "stale": $0.stale ?? false,
             "source": $0.source ?? "Saved", "kind": $0.kind ?? "battery",
             "lastSeen": $0.lastSeen.timeIntervalSince1970]
        }
        send(["event": "sendToPropertyInspector", "context": context,
              "action": prefix + state.action, "payload": ["devices": list, "bindings": bindings]])
    }

    private func tick() {
        for (context, var state) in contexts {
            if state.action == "carousel", state.settings["autoRotate"] as? Bool == true,
               Date().timeIntervalSince(state.lastSwitch) >= max(3, state.settings["interval"] as? Double ?? 10) {
                state.index += 1
                state.lastSwitch = Date()
                contexts[context] = state
                draw(context)
            }
        }
    }

    private func draw(_ context: String) {
        guard let key = contexts[context], let face = render(key) else { return }
        motion.show(face, on: context)
    }

    private func render(_ state: KeyState) -> KeyFace? {
        style = KeyStyle(state.settings)
        let width = 126
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let bitmap = CGContext(data: nil, width: width, height: width,
                                     bitsPerComponent: 8, bytesPerRow: 0, space: colorSpace,
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        bitmap.setFillColor(style.background.cgColor)
        bitmap.fill(CGRect(x: 0, y: 0, width: width, height: width))
        var charge: CGFloat?
        var equipment: EquipmentGlyph?
        let ids = state.settings["deviceIds"] as? [String]
        let chosen = state.settings["deviceId"] as? String
        let available = known.values.filter(\.hasReading).sorted { $0.name < $1.name }
        var seen = Set<String>()
        let selected = ids?.compactMap { DeviceRegistry.resolve($0,in:known) }
            .filter { seen.insert($0.id).inserted } ?? available
        let devices = state.settings["skipOffline"] as? Bool == true ? selected.filter(\.connected) : selected

        let layout = state.action == "overview" ? BatteryOverview.layout(state.settings["overviewLayout"]) : .animated
        let expanded = !style.showTitle
        let bare = !style.showDecoration
        if state.action == "overview" {
            if devices.isEmpty {
                if layout == .animated { style.label(bitmap, "BATTERIES", y:106,size:12,color:.white) }
                if layout == .animated || bare {
                    style.label(bitmap, "NO DEVICES", y: bare ? (expanded ? 57 : 52) : (expanded ? 61 : 57),
                                size: bare ? 18 : (expanded ? 16 : 14), color: .gray)
                }
            } else if layout == .animated {
                style.label(bitmap, "BATTERIES", y: 106, size: 12, color: .white)
                for (index, device) in devices.prefix(3).enumerated() {
                    let text = (device.connected && device.stale != true ? "" : "LAST ") + "\(device.label(limit:8).uppercased())  \(device.level.map { "\($0)%" } ?? "—")"
                    let y = CGFloat(bare ? (expanded ? 83 : 76) - index*27 : expanded ? 64 - index*25 : 57 - index*22)
                    style.label(bitmap, text, y:y,size:bare ? 16 : (expanded ? 14 : 12),
                                color: device.connected ? .white : .gray)
                }
            } else {
                if !devices.isEmpty { style.label(bitmap, "BATTERIES", y: 108, size: 11, color: .white) }
                layout.draw(bitmap,devices:devices,style:style)
            }
        } else {
            let device: BatteryDevice? = state.action == "carousel"
                ? (devices.isEmpty ? nil : devices[state.index % devices.count])
                : chosen.flatMap { DeviceRegistry.resolve($0,in:known) }
            let name = device?.label(limit:15) ?? (state.action == "device" ? "SELECT DEVICE" : "NO DEVICES")
            let level = device?.level
            equipment = device?.kind.flatMap(EquipmentGlyph.init(rawValue:))
            let connected = device?.connected == true && device?.stale != true
            let warning = max(5, min(50, state.settings["warning"] as? Int ?? 15))
            let tint: NSColor = !connected ? .gray : (device?.charging == true ? .systemCyan
                : (level ?? 0) < warning ? .systemRed : (level ?? 0) < 30 ? .systemOrange
                : (level ?? 0) < 60 ? .systemYellow : .systemGreen)
            style.label(bitmap, name.uppercased(), y: 106, size: 11, color: .white)
            if connected, let level { charge = CGFloat(level) }
            if bare, let charge {
                // Keep the charging/low-level signal and gauge even with the artwork off.
                let bar = CGRect(x:13,y:expanded ? 34 : 30,width:100,height:8)
                bitmap.setFillColor(style.foreground.withAlphaComponent(0.22).cgColor)
                bitmap.fill(bar)
                bitmap.setFillColor(tint.cgColor)
                bitmap.fill(CGRect(x:bar.minX,y:bar.minY,width:bar.width*max(0,min(1,charge/100)),height:bar.height))
            }
            style.label(bitmap, connected ? level.map { "\($0)%" } ?? "—" : "—",
                        y:bare ? (expanded ? 56 : 50) : (expanded ? 41 : 34),
                        size:bare ? 38 : (expanded ? 30 : 25),color:connected ? .white : .gray)
            let footer = !connected ? (level.map { "LAST \($0)%" } ?? (device?.connected == true ? "NO LEVEL" : "OFFLINE"))
                : (device?.charging == true ? "CHARGING" : (level ?? 100) < warning ? "LOW BATTERY" : "CONNECTED")
            style.label(bitmap, footer, y: expanded ? 11 : 9, size: expanded ? 10 : 9, color: tint)
            if state.action == "carousel", !devices.isEmpty {
                style.label(bitmap, "\(state.index % devices.count + 1)/\(devices.count)", x:18,y:bare ? 17 : (expanded ? 88 : 80),size:expanded ? 8 : 7,color:.systemCyan)
            }
        }
        guard let image = bitmap.makeImage() else { return nil }
        return KeyFace(base:image, family:.battery, action:state.action, style:style, value: charge, compact: state.action == "overview", equipment: equipment, drawsGlyph: style.showDecoration && layout == .animated,
                       glyphTransform: expanded ? CGAffineTransform(a:1.15,b:0,c:0,d:1.15,tx:0,ty:9) : .identity)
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
let plugin = BatteryPlugin(port: port, uuid: uuid, registerEvent: event)
RunLoop.main.run()

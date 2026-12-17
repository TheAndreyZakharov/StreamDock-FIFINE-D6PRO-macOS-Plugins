import AppKit
import CoreText
import Foundation

private let prefix = "com.theandreyzakharov.fifine.rgb."
private let actions: Set<String> = ["toggle", "preset", "effect", "brightness"]
private let animated: Set<String> = ["rainbow", "breathe", "meteor", "circle"]

struct RGBKey {
    var action: String
    var settings: [String: Any]
}

final class RGBPlugin: NSObject, URLSessionWebSocketDelegate {
    private let uuid: String
    private let registerEvent: String
    private let hid = RGBHID()
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private var keys: [String: RGBKey] = [:]
    private var inspectors = Set<String>()
    private var color: (UInt8, UInt8, UInt8) = (0, 180, 255)
    private var effect = "off"
    private var brightness = 50
    private var phase = 0
    private var active = false
    private var status = "Press a key after entering PC RGB mode"

    init(port: String, uuid: String, registerEvent: String) {
        self.uuid = uuid
        self.registerEvent = registerEvent
        super.init()
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        socket = session.webSocketTask(with: URL(string: "ws://127.0.0.1:\(port)")!)
        socket.resume()
        receive()
        Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { [weak self] _ in self?.tick() }
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didOpenWithProtocol protocol: String?) {
        send(["event": registerEvent, "uuid": uuid])
    }

    private func send(_ value: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: value),
              let text = String(data: data, encoding: .utf8) else { return }
        socket.send(.string(text)) { error in
            if let error { fputs("RGB send: \(error)\n", stderr) }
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
            case .failure(let error): fputs("RGB receive: \(error)\n", stderr)
            }
        }
    }

    private func handle(_ message: [String: Any]) {
        guard let event = message["event"] as? String, let context = message["context"] as? String else { return }
        let action = (message["action"] as? String)?.replacingOccurrences(of: prefix, with: "") ?? ""
        let payload = message["payload"] as? [String: Any] ?? [:]
        switch event {
        case "willAppear":
            guard actions.contains(action) else { return }
            keys[context] = RGBKey(action: action, settings: payload["settings"] as? [String: Any] ?? [:])
            draw(context)
        case "willDisappear": keys.removeValue(forKey: context); inspectors.remove(context)
        case "didReceiveSettings":
            guard var key = keys[context] else { return }
            key.settings = payload["settings"] as? [String: Any] ?? [:]
            keys[context] = key
            draw(context); sendStatus(context)
        case "keyUp": press(context)
        case "propertyInspectorDidAppear": inspectors.insert(context); sendStatus(context)
        case "propertyInspectorDidDisappear": inspectors.remove(context)
        case "sendToPlugin":
            if var key = keys[context], let settings = payload["settings"] as? [String: Any] {
                key.settings.merge(settings) { _, new in new }
                keys[context] = key
                send(["event": "setSettings", "context": context, "payload": key.settings])
                draw(context)
            }
            sendStatus(context)
        default: break
        }
    }

    private func press(_ context: String) {
        guard let key = keys[context] else { return }
        switch key.action {
        case "toggle": effect = active ? "off" : "solid"
        case "preset":
            guard let chosen = RGBEffects.hex(key.settings["color"] as? String ?? "#00B4FF") else {
                status = "Invalid color"; drawAll(); sendAllStatus(); return
            }
            color = chosen; effect = "solid"
        case "effect":
            let chosen = key.settings["effect"] as? String ?? "rainbow"
            effect = ["solid", "rainbow", "breathe", "meteor", "circle", "off"].contains(chosen) ? chosen : "rainbow"
            if let chosen = RGBEffects.hex(key.settings["color"] as? String ?? "#00B4FF") { color = chosen }
        case "brightness":
            let step = max(1, min(50, (key.settings["step"] as? NSNumber)?.intValue ?? 25))
            brightness = brightness >= 100 ? step : min(100, brightness + step)
            if !active { effect = "solid" }
        default: return
        }
        active = effect != "off"
        phase = 0
        write()
        drawAll(); sendAllStatus()
    }

    private func write() {
        guard hid.open() else { status = "D6 Pro RGB HID unavailable"; active = false; return }
        let frame = RGBEffects.frame(effect: effect, color: color, brightness: brightness, phase: phase)
        if hid.send(frame) { status = "HID report sent · visual check needed" }
        else { status = "HID write failed"; active = false; hid.close() }
    }

    private func tick() {
        guard active, animated.contains(effect) else { return }
        phase += 1
        write()
        if phase % 3 == 0 { drawAll() }
    }

    private func sendStatus(_ context: String) {
        guard let key = keys[context] else { return }
        send(["event": "sendToPropertyInspector", "context": context, "action": prefix + key.action,
              "payload": ["status": status, "effect": effect, "brightness": brightness,
                          "active": active, "device": hid.info?.product ?? "Not opened"]])
    }
    private func sendAllStatus() { for context in inspectors { sendStatus(context) } }
    private func drawAll() { for context in keys.keys { draw(context) } }
    private func draw(_ context: String) {
        guard let key = keys[context], let png = render(key) else { return }
        send(["event": "setImage", "context": context,
              "payload": ["target": 0, "image": "data:image/png;base64,\(png.base64EncodedString())"]])
    }

    private func render(_ key: RGBKey) -> Data? {
        guard let cg = CGContext(data: nil, width: 126, height: 126, bitsPerComponent: 8,
                                 bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                 bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        cg.setFillColor(NSColor.black.cgColor); cg.fill(CGRect(x: 0, y: 0, width: 126, height: 126))
        let tint = NSColor(calibratedRed: CGFloat(color.0)/255, green: CGFloat(color.1)/255,
                           blue: CGFloat(color.2)/255, alpha: 1)
        for index in 0..<23 {
            let angle = Double(index) * 2 * .pi / 23 - .pi / 2
            let x = 63 + 43 * cos(angle), y = 61 - 43 * sin(angle)
            let highlighted = !active || !animated.contains(effect) || index == phase % 23
            cg.setFillColor((highlighted ? tint : tint.withAlphaComponent(0.25)).cgColor)
            cg.fillEllipse(in: CGRect(x: x - 3.5, y: y - 3.5, width: 7, height: 7))
        }
        let title: String
        switch key.action {
        case "toggle": title = active ? "RGB ON" : "RGB OFF"
        case "preset": title = "COLOR"
        case "effect": title = (key.settings["effect"] as? String ?? "rainbow").uppercased()
        default: title = "\(brightness)%"
        }
        label(cg, title, y: 54, size: title.count > 8 ? 12 : 16, color: .white)
        label(cg, key.action == "brightness" ? "BRIGHTNESS" : "D6 PRO", y: 9, size: 10, color: tint)
        guard let image = cg.makeImage() else { return nil }
        return NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
    }

    private func label(_ cg: CGContext, _ text: String, y: CGFloat, size: CGFloat, color: NSColor) {
        let attr: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: size, weight: .bold), .foregroundColor: color]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attr))
        let width = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
        cg.textPosition = CGPoint(x: (126 - width)/2, y: y)
        CTLineDraw(line, cg)
    }
}

let arguments = ProcessInfo.processInfo.arguments
func argument(_ name: String) -> String? {
    guard let index = arguments.firstIndex(of: name), arguments.indices.contains(index + 1) else { return nil }
    return arguments[index + 1]
}
guard let port = argument("-port"), let uuid = argument("-pluginUUID"),
      let event = argument("-registerEvent") else {
    fputs("Missing StreamDock launch arguments\n", stderr); exit(2)
}
let plugin = RGBPlugin(port: port, uuid: uuid, registerEvent: event)
RunLoop.main.run()

import AppKit
import CoreText
import Foundation

private let prefix = "com.theandreyzakharov.fifine.rgb."
private let actions: Set<String> = ["toggle", "preset", "effect", "brightness"]
private let animated: Set<String> = ["rainbow", "breathe", "meteor", "circle", "wave", "pulse"]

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
    private let frames = FrameQueue()
    private lazy var motion = KeyMotion(frames, socket)
    private var style = KeyStyle()
    private var keys: [String: RGBKey] = [:]
    private var inspectors = Set<String>()
    private var color: (UInt8, UInt8, UInt8) = (0, 180, 255)
    private var effect = "off"
    private var lastEffect = "solid"
    private var brightness = 50
    private var speed = 50
    private var phase = 0
    private var ticks = 0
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
            case .failure:
                // The host owns our lifetime; do not leave timers or HID writes running.
                DispatchQueue.main.async { exit(0) }
            }
        }
    }

    private func handle(_ message: [String: Any]) {
        guard let event = message["event"] as? String, let context = message["context"] as? String else { return }
        let action = (message["action"] as? String)?.replacingOccurrences(of: prefix, with: "") ?? ""
        let payload = message["payload"] as? [String: Any] ?? [:]
        if event == "willDisappear" { motion.forget(context) }
        if event == "sendToPlugin", payload["requestPreview"] as? Bool == true {
            guard let key = keys[context], let image = render(key)?.png(0) else { return }
            send(["event": "sendToPropertyInspector", "context": context, "action": prefix + key.action,
                  "payload": ["keyPreview": "data:image/png;base64,\(image.base64EncodedString())"]])
            return
        }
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
        guard DeckRuntime.isolated == nil, let key = keys[context] else { return }
        switch key.action {
        case "toggle":
            let mode = key.settings["mode"] as? String ?? "toggle"
            let turnOn = RGBPowerCommand.turnsOn(mode: mode, active: active)
            if !turnOn {
                if active { lastEffect = effect }
                effect = "off"
            } else {
                effect = (key.settings["restore"] as? Bool ?? true) ? lastEffect : "solid"
            }
        case "preset":
            guard let chosen = RGBEffects.hex(key.settings["color"] as? String ?? "#00B4FF") else {
                status = "Invalid color"; drawAll(); sendAllStatus(); return
            }
            color = chosen
            brightness = max(0, min(100, (key.settings["brightness"] as? NSNumber)?.intValue ?? 50))
            speed = max(1, min(100, (key.settings["speed"] as? NSNumber)?.intValue ?? 50))
            let selected = key.settings["effect"] as? String ?? "solid"
            effect = ["solid", "rainbow", "breathe", "meteor", "circle", "wave", "pulse", "off"].contains(selected) ? selected : "solid"
        case "effect":
            let chosen = key.settings["effect"] as? String ?? "rainbow"
            effect = ["solid", "rainbow", "breathe", "meteor", "circle", "wave", "pulse", "off"].contains(chosen) ? chosen : "rainbow"
            if let chosen = RGBEffects.hex(key.settings["color"] as? String ?? "#00B4FF") { color = chosen }
            speed = max(1, min(100, (key.settings["speed"] as? NSNumber)?.intValue ?? 50))
        case "brightness":
            let step = max(1, min(50, (key.settings["step"] as? NSNumber)?.intValue ?? 25))
            switch key.settings["brightnessMode"] as? String ?? "cycle" {
            case "increase": brightness = min(100, brightness + step)
            case "decrease": brightness = max(0, brightness - step)
            case "set": brightness = max(0, min(100, (key.settings["value"] as? NSNumber)?.intValue ?? 50))
            default: brightness = brightness >= 100 ? step : min(100, brightness + step)
            }
            if !active { effect = "solid" }
        default: return
        }
        active = effect != "off"
        if active { lastEffect = effect }
        phase = 0
        ticks = 0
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
        ticks += 1
        let interval = max(1, 7 - Int((Double(speed) / 100 * 6).rounded()))
        guard ticks % interval == 0 else { return }
        phase += 1
        write()
        if !active { drawAll(); sendAllStatus() }
        else if phase % 3 == 0 {
            // The selected effect still animates the hardware; only keys
            // displaying LCD decoration need a new cosmetic frame.
            for (context, key) in keys where KeyStyle(key.settings).showDecoration { draw(context) }
        }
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
        guard let key = keys[context], let face = render(key) else { return }
        motion.show(face, on: context)
    }

    private func render(_ key: RGBKey) -> KeyFace? {
        style = KeyStyle(key.settings)
        guard let cg = CGContext(data: nil, width: 126, height: 126, bitsPerComponent: 8,
                                 bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                 bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        cg.setFillColor(style.background.cgColor); cg.fill(CGRect(x: 0, y: 0, width: 126, height: 126))
        let custom = key.action == "preset" || key.action == "effect"
        let selected = custom ? RGBEffects.hex(key.settings["color"] as? String ?? "#00B4FF") ?? color : color
        let mode = custom ? (key.settings["effect"] as? String ?? (key.action == "preset" ? "solid" : "rainbow")) : effect
        let level = key.action == "preset" ? (key.settings["brightness"] as? Int ?? 50) : brightness
        let decorated = style.showDecoration
        // Keep the selected effect and all color/brightness data on the key,
        // but use a representative frame rather than mirror the LED phase.
        let pixels = RGBEffects.frame(effect: mode, color: selected, brightness: level,
                                      phase: decorated ? phase : (mode == "pulse" ? 4 : 0))
        let tint = style.accent ?? NSColor.systemCyan
        let expanded = !style.showTitle
        let radius: CGFloat = decorated ? (expanded ? 45 : 39) : (expanded ? 49 : 42)
        let centreY: CGFloat = decorated ? (expanded ? 66 : 63) : (expanded ? 67 : 59)
        let dot: CGFloat = decorated ? (expanded ? 4 : 3.5) : 4.8
        for (index, pixel) in pixels.enumerated() {
            let angle = Double(index) * 2 * .pi / 23 - .pi / 2
            let x = 63 + radius * cos(angle), y = centreY - radius * sin(angle)
            let led = NSColor(srgbRed:CGFloat(pixel.0)/255, green:CGFloat(pixel.1)/255, blue:CGFloat(pixel.2)/255, alpha:1)
            cg.setFillColor((pixel == (0,0,0) ? NSColor(white:0.18,alpha:1) : led).cgColor)
            cg.fillEllipse(in:CGRect(x:x-dot,y:y-dot,width:2*dot,height:2*dot))
        }
        style.label(cg, "RGB", y: 108, size: 9, color:tint)
        if key.action == "toggle" {
            let powerMode = key.settings["mode"] as? String ?? "toggle"
            let turnOn = RGBPowerCommand.turnsOn(mode: powerMode, active: active)
            let width = 2 * radius - 16
            style.label(cg, "TURN", y: centreY + (expanded ? 9 : 8),
                        size: expanded ? 18 : 16, color: .white, maxWidth: width)
            style.label(cg, turnOn ? "ON" : "OFF", y: centreY - (expanded ? 22 : 20),
                        size: expanded ? 32 : 28, color: .white, maxWidth: width)
        } else {
            let title: String
            switch key.action {
            case "preset": title = String((key.settings["name"] as? String ?? "COLOR").prefix(9)).uppercased()
            case "effect": title = (key.settings["effect"] as? String ?? "rainbow").uppercased()
            default: title = "\(brightness)%"
            }
            let valueY = decorated ? (expanded ? 56.0 : 54.0) : centreY - 8
            let valueSize: CGFloat = decorated ? (expanded ? (title.count > 8 ? 15 : 20) : (title.count > 8 ? 12 : 16))
                                               : (title.count > 8 ? 18 : (expanded ? 29 : 24))
            style.label(cg,title,y:valueY,size:valueSize,color:.white,
                        maxWidth:decorated ? (expanded ? 65 : 54) : 2 * radius - 16)
        }
        let failed = status.contains("failed") || status.contains("unavailable")
        let footer = failed ? "HID ERROR" : key.action == "effect" ? "PREVIEW" : custom ? mode.uppercased() : key.action == "brightness" ? "BRIGHTNESS" : "D6 PRO"
        style.label(cg,footer,y:expanded || !decorated ? 6 : 9,size:expanded || !decorated ? 11 : 10,
                    color:failed ? .systemOrange : tint)
        guard let image = cg.makeImage() else { return nil }
        // Animate a glow in each LED’s own hue. A preset remains red even
        // if the inspector accent is blue. This preview never writes to HID.
        let hues: [NSColor]? = decorated ? pixels.map { pixel in
            let peak = max(pixel.0,pixel.1,pixel.2)
            guard peak > 0 else { return .clear }
            let scale = CGFloat(peak)
            return NSColor(srgbRed:CGFloat(pixel.0)/scale, green:CGFloat(pixel.1)/scale,
                           blue:CGFloat(pixel.2)/scale, alpha:1)
        } : nil
        // RGB's animated overlay is centred 19 px below the common glyph
        // anchor (y=82). Match the static ring's expanded radius and centre.
        let scale = radius / 39
        let transform = expanded ? CGAffineTransform(a:scale,b:0,c:0,d:scale,tx:0,ty:centreY-82+19*scale)
                                 : .identity
        return KeyFace(base:image,family:.rgb,action:key.action,style:style,ring:hues,
                       drawsGlyph:decorated,glyphTransform:transform)
    }


}

let arguments = ProcessInfo.processInfo.arguments
func argument(_ name: String) -> String? {
    guard let index = arguments.firstIndex(of: name), arguments.indices.contains(index + 1) else { return nil }
    return arguments[index + 1]
}
guard let port = argument("-port"), let number = UInt16(port), number > 0, let uuid = argument("-pluginUUID"),
      let event = argument("-registerEvent") else {
    fputs("Missing StreamDock launch arguments\n", stderr); exit(2)
}
let plugin = RGBPlugin(port: port, uuid: uuid, registerEvent: event)
RunLoop.main.run()

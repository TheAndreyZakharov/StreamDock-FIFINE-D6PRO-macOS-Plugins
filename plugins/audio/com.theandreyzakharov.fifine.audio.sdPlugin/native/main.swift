import AppKit
import CoreText
import Foundation

private let prefix = "com.theandreyzakharov.fifine.audio."
private let actions: Set<String> = ["selectInput", "selectOutput", "cycleOutput", "profile", "lockInput", "status"]

struct AudioKey {
    var action: String
    var settings: [String: Any]
    var message = ""
    var locked = false
}

final class AudioPlugin: NSObject, URLSessionWebSocketDelegate {
    private let uuid: String
    private let registerEvent: String
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private var contexts: [String: AudioKey] = [:]
    private var inspectorContexts: Set<String> = []
    private var devices: [AudioDeviceInfo] = []
    private var observer: AudioDeviceObserver?
    private var lockContext: String?
    private var restorePending = false
    private var restoreAttempts = 0
    private var restoreWindow = Date()
    private var lockPaused = false
    private var restoreGeneration = 0

    init(port: String, uuid: String, registerEvent: String) {
        self.uuid = uuid
        self.registerEvent = registerEvent
        super.init()
        refresh()
        observer = AudioDeviceObserver { [weak self] in self?.refresh() }
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        socket = session.webSocketTask(with: URL(string: "ws://127.0.0.1:\(port)")!)
        socket.resume()
        receive()
        Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in self?.refresh() }
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didOpenWithProtocol protocol: String?) {
        send(["event": registerEvent, "uuid": uuid])
    }

    private func send(_ object: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: object),
              let value = String(data: data, encoding: .utf8) else { return }
        socket.send(.string(value)) { error in
            if let error { fputs("Audio send: \(error)\n", stderr) }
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
            case .failure(let error): fputs("Audio receive: \(error)\n", stderr)
            }
        }
    }

    private func refresh() {
        devices = AudioDevices.list()
        for context in contexts.keys { draw(context) }
        for context in inspectorContexts { sendStatus(context) }
        maybeRestoreInput()
    }

    private func handle(_ message: [String: Any]) {
        guard let event = message["event"] as? String,
              let context = message["context"] as? String else { return }
        let action = (message["action"] as? String)?.replacingOccurrences(of: prefix, with: "") ?? ""
        let payload = message["payload"] as? [String: Any] ?? [:]
        switch event {
        case "willAppear":
            guard actions.contains(action) else { return }
            contexts[context] = AudioKey(action: action, settings: payload["settings"] as? [String: Any] ?? [:])
            draw(context)
        case "willDisappear":
            contexts.removeValue(forKey: context); inspectorContexts.remove(context)
            if lockContext == context {
                lockContext = nil; restorePending = false; restoreGeneration += 1
            }
        case "didReceiveSettings":
            guard var key = contexts[context] else { return }
            key.settings = payload["settings"] as? [String: Any] ?? [:]
            if key.action == "lockInput", key.locked {
                key.locked = false; key.message = "Lock off after settings change"
                lockContext = nil; restorePending = false; restoreGeneration += 1
            }
            contexts[context] = key
            draw(context)
            sendStatus(context)
        case "keyUp": activate(context)
        case "propertyInspectorDidAppear": inspectorContexts.insert(context); sendStatus(context)
        case "propertyInspectorDidDisappear": inspectorContexts.remove(context)
        case "sendToPlugin":
            guard var key = contexts[context] else { return }
            inspectorContexts.insert(context)
            if let settings = payload["settings"] as? [String: Any] {
                key.settings.merge(settings) { _, new in new }
                if key.action == "lockInput", key.locked {
                    key.locked = false
                    lockContext = nil
                    restorePending = false
                    restoreGeneration += 1
                }
                key.message = ""
                contexts[context] = key
                send(["event": "setSettings", "context": context, "payload": key.settings])
                draw(context)
            }
            if payload["refresh"] as? Bool == true { refresh() }
            sendStatus(context)
        default: break
        }
    }

    private func activate(_ context: String) {
        guard var key = contexts[context] else { return }
        if key.action == "lockInput" { toggleInputLock(context); return }
        if key.action == "profile" { applyProfile(context); return }
        let target: String?
        let kind: String
        switch key.action {
        case "selectInput": target = key.settings["uid"] as? String; kind = "input"
        case "selectOutput": target = key.settings["uid"] as? String; kind = "output"
        case "cycleOutput":
            let selected = (key.settings["uids"] as? [String] ?? []).filter { uid in
                devices.contains { $0.uid == uid && $0.output }
            }
            let current = devices.first(where: { $0.isDefaultOutput })?.uid
            if let index = selected.firstIndex(of: current ?? "") {
                target = selected.isEmpty ? nil : selected[(index + 1) % selected.count]
            } else { target = selected.first }
            kind = "output"
        default: refresh(); return
        }
        guard let uid = target, !uid.isEmpty else {
            key.message = "Select a device in Inspector"
            contexts[context] = key; draw(context); sendStatus(context); return
        }
        let accepted = AudioDevices.select(uid: uid, kind: kind)
        key.message = accepted ? "Switching…" : "Device unavailable"
        contexts[context] = key
        draw(context)
        sendStatus(context)
        if accepted {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
                guard let self else { return }
                self.refresh()
                guard var latest = self.contexts[context] else { return }
                let active = self.devices.contains { $0.uid == uid &&
                    (kind == "input" ? $0.isDefaultInput : $0.isDefaultOutput) }
                latest.message = active ? "Active" : "Switch not confirmed"
                self.contexts[context] = latest
                self.draw(context)
                self.sendStatus(context)
            }
        }
    }

    private func toggleInputLock(_ context: String) {
        guard var key = contexts[context] else { return }
        if key.locked {
            key.locked = false
            key.message = "Lock off"
            if lockContext == context {
                lockContext = nil; restorePending = false; restoreGeneration += 1
            }
        } else {
            let uid = key.settings["uid"] as? String ?? ""
            guard devices.contains(where: { $0.uid == uid && $0.input }) else {
                key.message = "Choose available mic"
                contexts[context] = key; draw(context); sendStatus(context); return
            }
            if let previous = lockContext, var old = contexts[previous] {
                old.locked = false
                old.message = "Replaced by new lock"
                contexts[previous] = old
                draw(previous); sendStatus(previous)
            }
            key.locked = true
            key.message = "Lock active"
            lockContext = context
            restoreAttempts = 0
            restoreWindow = Date()
            restorePending = false
            lockPaused = false
            restoreGeneration += 1
        }
        contexts[context] = key
        draw(context); sendStatus(context)
        maybeRestoreInput()
    }

    private func maybeRestoreInput() {
        guard let context = lockContext, var key = contexts[context], key.locked,
              let uid = key.settings["uid"] as? String, !uid.isEmpty else { return }
        guard !lockPaused else { return }
        guard devices.contains(where: { $0.uid == uid && $0.input }) else {
            key.message = "Mic offline"
            contexts[context] = key; draw(context); sendStatus(context); return
        }
        if devices.contains(where: { $0.uid == uid && $0.isDefaultInput }) {
            if Date().timeIntervalSince(restoreWindow) > 60 {
                restoreAttempts = 0
                restoreWindow = Date()
            }
            if key.message != "Lock active" {
                key.message = "Lock active"; contexts[context] = key
                draw(context); sendStatus(context)
            }
            return
        }
        if Date().timeIntervalSince(restoreWindow) > 60 {
            restoreAttempts = 0
            restoreWindow = Date()
        }
        guard restoreAttempts < 3 else {
            lockPaused = true
            key.message = "Lock paused: conflict"
            contexts[context] = key; draw(context); sendStatus(context); return
        }
        guard !restorePending else { return }
        restorePending = true
        let generation = restoreGeneration
        let delay = max(1, min(10, (key.settings["restoreDelay"] as? NSNumber)?.doubleValue ?? 1))
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self else { return }
            guard self.restoreGeneration == generation else { return }
            self.restorePending = false
            guard self.lockContext == context, let current = self.contexts[context], current.locked,
                  current.settings["uid"] as? String == uid else { return }
            let live = AudioDevices.list()
            guard live.contains(where: { $0.uid == uid && $0.input }),
                  !live.contains(where: { $0.uid == uid && $0.isDefaultInput }) else { return }
            self.restoreAttempts += 1
            let accepted = AudioDevices.select(uid: uid, kind: "input")
            if var latest = self.contexts[context] {
                latest.message = accepted ? "Restoring mic…" : "Restore failed"
                self.contexts[context] = latest
                self.draw(context); self.sendStatus(context)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { [weak self] in self?.refresh() }
        }
    }

    private func applyProfile(_ context: String) {
        guard var key = contexts[context] else { return }
        let assignments = [("output", key.settings["outputUID"] as? String ?? ""),
                           ("input", key.settings["inputUID"] as? String ?? ""),
                           ("systemOutput", key.settings["systemOutputUID"] as? String ?? "")]
            .filter { !$0.1.isEmpty }
        guard !assignments.isEmpty else {
            key.message = "Set profile devices"
            contexts[context] = key; draw(context); sendStatus(context); return
        }
        let allAvailable = assignments.allSatisfy { kind, uid in
            devices.contains { $0.uid == uid && (kind == "input" ? $0.input : $0.output) }
        }
        guard allAvailable else {
            key.message = "Profile device offline"
            contexts[context] = key; draw(context); sendStatus(context); return
        }
        let outputUID = key.settings["outputUID"] as? String ?? ""
        let volume = key.settings["volume"] as? Int
        if volume != nil && outputUID.isEmpty {
            key.message = "Choose output for volume"
            contexts[context] = key; draw(context); sendStatus(context); return
        }
        let applied = assignments.map { kind, uid in AudioDevices.select(uid: uid, kind: kind) }
        let volumeApplied = volume.map { AudioDevices.setOutputVolume(uid: outputUID, percent: $0) } ?? true
        key.message = applied.allSatisfy { $0 } && volumeApplied ? "Applying…" : "Partial apply"
        contexts[context] = key
        draw(context); sendStatus(context)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { [weak self] in
            guard let self else { return }
            self.refresh()
            guard var latest = self.contexts[context] else { return }
            let confirmed = assignments.allSatisfy { kind, uid in
                self.devices.contains { device in
                    device.uid == uid && (kind == "input" ? device.isDefaultInput :
                        kind == "output" ? device.isDefaultOutput : device.isDefaultSystemOutput)
                }
            }
            let volumeConfirmed = volume.map { desired in
                AudioDevices.outputVolume(uid: outputUID).map { abs($0 - desired) <= 2 } ?? false
            } ?? true
            latest.message = confirmed && volumeApplied && volumeConfirmed ? "Profile active" : "Check audio settings"
            self.contexts[context] = latest
            self.draw(context); self.sendStatus(context)
        }
    }

    private func sendStatus(_ context: String) {
        guard let key = contexts[context] else { return }
        let values: [[String: Any]] = devices.map { device in
            ["uid": device.uid, "name": device.name, "input": device.input,
             "output": device.output, "isDefaultInput": device.isDefaultInput,
             "isDefaultOutput": device.isDefaultOutput,
             "isDefaultSystemOutput": device.isDefaultSystemOutput,
             "volume": device.output ? (AudioDevices.outputVolume(uid: device.uid) as Any? ?? NSNull()) : NSNull()]
        }
        send(["event": "sendToPropertyInspector", "context": context, "action": prefix + key.action,
              "payload": ["action": key.action, "devices": values, "message": key.message]])
    }

    private func draw(_ context: String) {
        guard let key = contexts[context], let data = render(key) else { return }
        send(["event": "setImage", "context": context,
              "payload": ["target": 0, "image": "data:image/png;base64,\(data.base64EncodedString())"]])
    }

    private func render(_ key: AudioKey) -> Data? {
        guard let canvas = CGContext(data: nil, width: 126, height: 126, bitsPerComponent: 8,
                                     bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        canvas.setFillColor(NSColor(calibratedRed: 0.02, green: 0.03, blue: 0.05, alpha: 1).cgColor)
        canvas.fill(CGRect(x: 0, y: 0, width: 126, height: 126))
        let tint = NSColor(calibratedRed: 0.23, green: 0.82, blue: 0.95, alpha: 1)
        let heading: String
        let main: String
        let footer: String
        switch key.action {
        case "selectInput", "selectOutput":
            let input = key.action == "selectInput"
            let uid = key.settings["uid"] as? String ?? ""
            let device = devices.first { $0.uid == uid }
            heading = input ? "MIC INPUT" : "OUTPUT"
            main = device?.name ?? (uid.isEmpty ? "CHOOSE" : "OFFLINE")
            footer = device == nil ? (uid.isEmpty ? "SELECT DEVICE" : "DEVICE OFFLINE") :
                ((input ? device!.isDefaultInput : device!.isDefaultOutput) ? "ACTIVE" : "TAP TO SET")
        case "cycleOutput":
            heading = "OUTPUT CYCLE"
            main = devices.first(where: { $0.isDefaultOutput })?.name ?? "NO OUTPUT"
            footer = "TAP TO SWITCH"
        case "lockInput":
            let uid = key.settings["uid"] as? String ?? ""
            heading = "MIC LOCK"
            main = devices.first(where: { $0.uid == uid })?.name ?? (uid.isEmpty ? "CHOOSE" : "OFFLINE")
            footer = key.locked ? "LOCK ACTIVE" : "TAP TO LOCK"
        case "profile":
            heading = "AUDIO PROFILE"
            main = key.settings["profileName"] as? String ?? "PROFILE"
            footer = "TAP TO APPLY"
        default:
            heading = "AUDIO STATUS"
            main = devices.first(where: { $0.isDefaultOutput })?.name ?? "NO OUTPUT"
            footer = "IN: " + (devices.first(where: { $0.isDefaultInput })?.name ?? "NONE")
        }
        label(canvas, heading, y: 106, size: 11, color: tint)
        canvas.setStrokeColor(tint.cgColor); canvas.setLineWidth(2.5)
        canvas.strokeEllipse(in: CGRect(x: 45, y: 64, width: 36, height: 36))
        label(canvas, key.action == "selectInput" ? "M" : "♪", y: 70, size: 19, color: tint)
        label(canvas, String(main.prefix(18)), y: 42, size: main.count > 12 ? 11 : 14, color: .white)
        label(canvas, String((key.message.isEmpty ? footer : key.message).prefix(20)).uppercased(),
              y: 17, size: 9, color: key.message.contains("unavailable") ? .systemOrange : tint)
        guard let image = canvas.makeImage() else { return nil }
        return NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
    }

    private func label(_ canvas: CGContext, _ value: String, y: CGFloat, size: CGFloat, color: NSColor) {
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: value,
            attributes: [.font: NSFont.systemFont(ofSize: size, weight: .semibold), .foregroundColor: color]))
        let width = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
        canvas.textPosition = CGPoint(x: max(2, (126 - width) / 2), y: y)
        CTLineDraw(line, canvas)
    }
}

let arguments = ProcessInfo.processInfo.arguments
func argument(_ name: String) -> String? {
    guard let index = arguments.firstIndex(of: name), arguments.indices.contains(index + 1) else { return nil }
    return arguments[index + 1]
}
guard let port = argument("-port"), let uuid = argument("-pluginUUID"),
      let event = argument("-registerEvent") else { exit(1) }
let plugin = AudioPlugin(port: port, uuid: uuid, registerEvent: event)
withExtendedLifetime(plugin) { RunLoop.main.run() }

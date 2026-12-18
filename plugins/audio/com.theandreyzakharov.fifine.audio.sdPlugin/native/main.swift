import AppKit
import CoreText
import Foundation

private let prefix = "com.theandreyzakharov.fifine.audio."
private let actions: Set<String> = ["selectInput", "selectOutput", "cycleOutput", "toggleOutput", "profile", "lockInput", "status"]

struct AudioKey {
    var action: String
    var settings: [String: Any]
    var messageTime = Date.distantPast
    var message = "" { didSet { messageTime = Date() } }
    var currentMessage: String { locked || Date().timeIntervalSince(messageTime) < 3 ? message : "" }
    var cycleKind: String {
        let value = settings["cycleKind"] as? String ?? ""
        return ["input", "systemOutput"].contains(value) ? value : "output"
    }
    var locked = false
    var switchRevision = UUID()
    var switchingTo: String? = nil
}

final class AudioPlugin: NSObject, URLSessionWebSocketDelegate {
    private let uuid: String
    private let registerEvent: String
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private let frames = FrameQueue()
    private lazy var motion = KeyMotion(frames, socket)
    private var style = KeyStyle()
    private var contexts: [String: AudioKey] = [:]
    private var inspectorContexts: Set<String> = []
    private var devices: [AudioDeviceInfo] = []
    private var fixture: [AudioDeviceInfo]?
    private let registry = DeckRuntime.home.appendingPathComponent("Library/Application Support/FIFINEPluginSuite/audio-devices.json")
    private var known: [String: AudioDeviceInfo] = [:]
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
        if DeckRuntime.isolated != nil,
           let data = try? Data(contentsOf: DeckRuntime.home.appendingPathComponent("audio-fixture.json")) {
            fixture = try? JSONDecoder().decode([AudioDeviceInfo].self, from: data)
        }
        if let data = try? Data(contentsOf: registry) {
            known = (try? JSONDecoder().decode([String: AudioDeviceInfo].self, from: data)) ?? [:]
        }
        refresh()
        if DeckRuntime.isolated == nil {
            observer = AudioDeviceObserver { [weak self] in self?.refresh() }
        }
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
            case .failure:
                // The host owns our lifetime; do not leave timers or HID writes running.
                DispatchQueue.main.async { exit(0) }
            }
        }
    }

    private func refresh() {
        devices = DeckRuntime.isolated == nil ? AudioDevices.list() : (fixture ?? [])
        var changed = false
        for device in devices {
            if let old = known[device.uid], old.name == device.name, old.input == device.input,
               old.output == device.output, old.transport == device.transport,
               old.outputTerminal == device.outputTerminal { continue }
            known[device.uid] = device
            changed = true
        }
        if changed { persistRegistry() }
        for context in contexts.keys { draw(context) }
        for context in inspectorContexts { sendStatus(context) }
        maybeRestoreInput()
    }

    private func persistRegistry() {
        try? FileManager.default.createDirectory(at: registry.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? JSONEncoder().encode(known).write(to: registry, options: .atomic)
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
            contexts[context] = AudioKey(action: action, settings: payload["settings"] as? [String: Any] ?? [:])
            draw(context)
        case "willDisappear":
            contexts.removeValue(forKey: context); inspectorContexts.remove(context)
            if lockContext == context {
                lockContext = nil; restorePending = false; restoreGeneration += 1
            }
        case "didReceiveSettings":
            guard var key = contexts[context] else { return }
            let old = key.settings["uid"] as? String
            let previousPair = OutputPair(key.settings)
            key.settings = payload["settings"] as? [String: Any] ?? [:]
            if key.action == "toggleOutput", previousPair != OutputPair(key.settings) {
                key.switchingTo = nil; key.message = ""
            }
            if key.action == "lockInput", key.locked, old != (key.settings["uid"] as? String) {
                key.locked = false; key.message = "Lock off after settings change"
                lockContext = nil; restorePending = false; restoreGeneration += 1
            }
            contexts[context] = key
            draw(context)
            sendStatus(context)
        case "keyUp":
            if contexts[context]?.action == "toggleOutput" {
                if DeckRuntime.isolated == nil || fixture != nil { toggleOutput(context) }
            } else if DeckRuntime.isolated == nil { activate(context) }
        case "propertyInspectorDidAppear": inspectorContexts.insert(context); sendStatus(context)
        case "propertyInspectorDidDisappear": inspectorContexts.remove(context)
        case "sendToPlugin":
            guard var key = contexts[context] else { return }
            inspectorContexts.insert(context)
            if let settings = payload["settings"] as? [String: Any] {
                let old = key.settings["uid"] as? String
                let previousPair = OutputPair(key.settings)
                key.settings.merge(settings) { _, new in new }
                if key.action == "toggleOutput", previousPair != OutputPair(key.settings) { key.switchingTo = nil }
                if key.action == "lockInput", key.locked, (key.settings["uid"] as? String) != old {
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
            if let uid = payload["forget"] as? String, !devices.contains(where: { $0.uid == uid }) {
                known.removeValue(forKey: uid)
                persistRegistry()
            }
            if payload["refresh"] as? Bool == true { refresh() }
            sendStatus(context)
        default: break
        }
    }

    private func isDefault(_ device: AudioDeviceInfo, _ kind: String) -> Bool {
        kind == "input" ? device.isDefaultInput : kind == "systemOutput" ? device.isDefaultSystemOutput : device.isDefaultOutput
    }

    private func activate(_ context: String) {
        guard DeckRuntime.isolated == nil else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) { [weak self] in
            self?.draw(context); self?.sendStatus(context)
        }
        guard var key = contexts[context] else { return }
        if key.action == "lockInput" { toggleInputLock(context); return }
        if key.action == "profile" { applyProfile(context); return }
        let target: String?
        let kind: String
        switch key.action {
        case "selectInput": target = key.settings["uid"] as? String; kind = "input"
        case "selectOutput": target = key.settings["uid"] as? String; kind = "output"
        case "cycleOutput":
            kind = key.cycleKind
            let selected = (key.settings["uids"] as? [String] ?? []).filter { uid in
                devices.contains { $0.uid == uid && (kind == "input" ? $0.input : $0.output) }
            }
            let current = devices.first(where: { isDefault($0, kind) })?.uid
            if let index = selected.firstIndex(of: current ?? "") {
                target = selected.isEmpty ? nil : selected[(index + 1) % selected.count]
            } else { target = selected.first }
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
                    self.isDefault($0, kind) }
                latest.message = active ? "Active" : "Switch not confirmed"
                self.contexts[context] = latest
                self.draw(context)
                self.sendStatus(context)
            }
        }
    }

    private func toggleOutput(_ context: String) {
        guard var key = contexts[context], key.switchingTo == nil else { return }
        // Read the current route at the time of the press. The last painted
        // frame may predate a physical disconnect or a macOS route change.
        devices = DeckRuntime.isolated == nil ? AudioDevices.list() : (fixture ?? [])
        let destination = OutputPair(key.settings).destination(in:devices)
        switch destination {
        case .unconfigured: key.message = "Choose two different outputs"
        case .unavailable: key.message = "Other output unavailable"
        case .output(let uid):
            if selectToggleOutput(uid) {
                key.message = "Switching…"
                key.switchingTo = uid
                key.switchRevision = UUID()
            } else { key.message = "Device unavailable" }
        }
        contexts[context] = key
        draw(context); sendStatus(context)
        if key.switchingTo != nil {
            confirmOutput(context, revision:key.switchRevision, deadline:ProcessInfo.processInfo.systemUptime + 4)
        }
        DispatchQueue.main.asyncAfter(deadline:.now() + 8) { [weak self] in
            self?.draw(context); self?.sendStatus(context)
        }
    }

    private func selectToggleOutput(_ uid: String) -> Bool {
        if DeckRuntime.isolated == nil { return AudioDevices.select(uid:uid,kind:"output") }
        guard let fixture, fixture.contains(where:{ $0.uid == uid && $0.output }) else { return false }
        // Offline protocol tests update only the in-memory fixture.
        self.fixture = fixture.map {
            AudioDeviceInfo(uid:$0.uid, name:$0.name, input:$0.input, output:$0.output, transport:$0.transport,
                            isDefaultInput:$0.isDefaultInput, isDefaultOutput:$0.uid == uid,
                            isDefaultSystemOutput:$0.isDefaultSystemOutput, outputTerminal:$0.outputTerminal)
        }
        return true
    }

    private func confirmOutput(_ context: String, revision: UUID, deadline: TimeInterval) {
        DispatchQueue.main.asyncAfter(deadline:.now() + 0.2) { [weak self] in
            guard let self, var key = self.contexts[context],
                  key.switchRevision == revision, let uid = key.switchingTo else { return }
            self.refresh()
            let active = self.devices.contains { $0.uid == uid && $0.isDefaultOutput }
            let available = self.devices.contains { $0.uid == uid && $0.output }
            if !active && available && ProcessInfo.processInfo.systemUptime < deadline {
                self.confirmOutput(context,revision:revision,deadline:deadline)
                return
            }
            key.switchingTo = nil
            key.message = active ? "Active" : (available ? "Switch not confirmed" : "Device unavailable")
            self.contexts[context] = key
            self.draw(context); self.sendStatus(context)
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
        var values: [[String: Any]] = devices.map { device in
            ["uid": device.uid, "name": device.name, "input": device.input,
             "output": device.output, "isDefaultInput": device.isDefaultInput,
             "isDefaultOutput": device.isDefaultOutput,
             "isDefaultSystemOutput": device.isDefaultSystemOutput,
             "volume": device.output && DeckRuntime.isolated == nil ? (AudioDevices.outputVolume(uid: device.uid) as Any? ?? NSNull()) : NSNull()]
        }
        let live = Set(devices.map(\.uid))
        for device in known.values.filter({ !live.contains($0.uid) }).sorted(by: { $0.name < $1.name }) {
            values.append(["uid": device.uid, "name": device.name, "input": device.input,
                           "output": device.output, "offline": true, "isDefaultInput": false,
                           "isDefaultOutput": false, "isDefaultSystemOutput": false])
        }
        var payload: [String: Any] = ["action": key.action, "devices": values, "message": key.currentMessage]
        if key.action == "toggleOutput" {
            let current = devices.first { $0.isDefaultOutput && $0.output }
            payload["activeOutputGlyph"] = OutputPair(key.settings).glyph(for:current)?.rawValue ?? ""
        }
        send(["event": "sendToPropertyInspector", "context": context, "action": prefix + key.action,
              "payload": payload])
    }

    private func draw(_ context: String) {
        guard let key = contexts[context], let face = render(key) else { return }
        motion.show(face, on: context)
    }

    private func render(_ key: AudioKey) -> KeyFace? {
        style = KeyStyle(key.settings)
        guard let canvas = CGContext(data: nil, width: 126, height: 126, bitsPerComponent: 8,
                                     bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        canvas.setFillColor(style.background.cgColor)
        canvas.fill(CGRect(x: 0, y: 0, width: 126, height: 126))
        let tint = style.accent ?? NSColor(calibratedRed: 0.23, green: 0.82, blue: 0.95, alpha: 1)
        var equipment: EquipmentGlyph?
        func output(_ device: AudioDeviceInfo?) -> EquipmentGlyph? {
            guard let device else { return nil }
            let saved = key.settings["glyphOverrides"] as? [String:String]
            return device.outputGlyph(override: saved?[device.uid])
        }
        let heading: String
        let main: String
        let footer: String
        switch key.action {
        case "selectInput", "selectOutput":
            let input = key.action == "selectInput"
            let uid = key.settings["uid"] as? String ?? ""
            let device = devices.first { $0.uid == uid }
            if !input { equipment = output(device ?? known[uid]) }
            heading = input ? "MIC INPUT" : "OUTPUT"
            main = device?.name ?? known[uid]?.name ?? (uid.isEmpty ? "CHOOSE" : "OFFLINE")
            footer = device == nil ? (uid.isEmpty ? "SELECT DEVICE" : "DEVICE OFFLINE") :
                ((input ? device!.isDefaultInput : device!.isDefaultOutput) ? "ACTIVE" : "TAP TO SET")
        case "cycleOutput":
            heading = key.cycleKind == "input" ? "MIC CYCLE" : key.cycleKind == "systemOutput" ? "SOUNDS CYCLE" : "OUTPUT CYCLE"
            let current = devices.first { isDefault($0, key.cycleKind) }
            equipment = key.cycleKind == "input" ? .microphone : output(current)
            main = current?.name ?? "NO DEVICE"
            footer = "TAP TO SWITCH"
        case "toggleOutput":
            let pair = OutputPair(key.settings)
            let current = devices.first { $0.isDefaultOutput && $0.output }
            equipment = pair.glyph(for:current)
            heading = "AUDIO OUTPUT"
            main = current?.name ?? "NO OUTPUT"
            switch pair.destination(in:devices) {
            case .unconfigured: footer = "SET BOTH OUTPUTS"
            case .unavailable: footer = "OUTPUT OFFLINE"
            case .output(let uid): footer = uid == pair.headphones ? "TAP FOR HEADPHONES" : "TAP FOR SPEAKERS"
            }
        case "lockInput":
            let uid = key.settings["uid"] as? String ?? ""
            heading = "MIC LOCK"
            main = devices.first(where: { $0.uid == uid })?.name ?? known[uid]?.name ?? (uid.isEmpty ? "CHOOSE" : "OFFLINE")
            footer = key.locked ? "LOCK ACTIVE" : "TAP TO LOCK"
        case "profile":
            if let uid = key.settings["outputUID"] as? String {
                equipment = output(devices.first { $0.uid == uid } ?? known[uid])
            }
            heading = "AUDIO PROFILE"
            main = key.settings["profileName"] as? String ?? "PROFILE"
            let chosen = ["input", "output", "systemOutput"].compactMap { kind -> (String, String)? in
                guard let uid = key.settings[kind + "UID"] as? String, !uid.isEmpty else { return nil }
                return (kind, uid)
            }
            let matches = !chosen.isEmpty && chosen.allSatisfy { kind, uid in
                devices.contains { $0.uid == uid && isDefault($0, kind) }
            }
            let volumeOK = (key.settings["volume"] as? Int).map { desired in
                DeckRuntime.isolated == nil && (AudioDevices.outputVolume(uid: key.settings["outputUID"] as? String ?? "").map { abs(desired - $0) <= 2 } ?? false)
            } ?? true
            footer = matches && volumeOK ? "PROFILE ACTIVE" : "TAP TO APPLY"
        default:
            equipment = output(devices.first { $0.isDefaultOutput })
            heading = "AUDIO STATUS"
            main = devices.first(where: { $0.isDefaultOutput })?.name ?? "NO OUTPUT"
            footer = "IN: " + (devices.first(where: { $0.isDefaultInput })?.name ?? "NONE")
        }
        let expanded = !style.showTitle
        let bare = !style.showDecoration
        style.label(canvas, heading, y: 106, size: 11, color: tint)
        let wrapsName = (bare || expanded) && main.count > 14
        if wrapsName {
            let split = main.prefix(14).lastIndex(of: " ").flatMap { main.distance(from:main.startIndex,to:$0) >= 6 ? $0 : nil }
                ?? main.index(main.startIndex,offsetBy:14)
            let second = main[split...].trimmingCharacters(in:.whitespacesAndNewlines)
            style.label(canvas, String(main[..<split]), y:bare ? (expanded ? 72 : 67) : 46,
                        size:bare ? 19 : 13,color:.white)
            style.label(canvas, second.count > 14 ? String(second.prefix(13)) + "…" : second,
                        y:bare ? (expanded ? 51 : 46) : 30,size:bare ? 19 : 13,color:.white)
        } else {
            style.label(canvas, String(main.prefix(18)), y:bare ? (expanded ? 58 : 52) : (expanded ? 44 : 37),
                        size:bare ? 25 : (expanded ? 20 : (main.count > 12 ? 12 : 15)),color:.white)
        }
        let detail = key.currentMessage.isEmpty ? footer : key.currentMessage
        let shownDetail = (expanded || bare) && detail == "TAP FOR HEADPHONES" ? "TO HEADPHONES" : detail
        var role: String?
        if bare, key.action == "toggleOutput" {
            if equipment == .headphones { role = "HEADPHONES ACTIVE" }
            if equipment == .speaker { role = "SPEAKERS ACTIVE" }
        }
        if let role { style.label(canvas,role,y:26,size:11,color:tint) }
        style.label(canvas, String(shownDetail.prefix(20)).uppercased(),
                    y: bare ? (role == nil ? 17 : 9) : (wrapsName ? 12 : 17),
                    size: bare ? 12 : (expanded ? 10 : 9),
                    color: key.currentMessage.contains("unavailable") ? .systemOrange : tint)
        guard let image = canvas.makeImage() else { return nil }
        return KeyFace(base:image, family:.audio, action:key.action, style:style, equipment:equipment,
                       drawsGlyph:style.showDecoration, glyphTransform:expanded ? CGAffineTransform(a:1.22,b:0,c:0,d:1.22,tx:0,ty:7) : .identity)
    }


}

let arguments = ProcessInfo.processInfo.arguments
func argument(_ name: String) -> String? {
    guard let index = arguments.firstIndex(of: name), arguments.indices.contains(index + 1) else { return nil }
    return arguments[index + 1]
}
guard let port = argument("-port"), let number = UInt16(port), number > 0, let uuid = argument("-pluginUUID"),
      let event = argument("-registerEvent") else { exit(1) }
let plugin = AudioPlugin(port: port, uuid: uuid, registerEvent: event)
withExtendedLifetime(plugin) { RunLoop.main.run() }

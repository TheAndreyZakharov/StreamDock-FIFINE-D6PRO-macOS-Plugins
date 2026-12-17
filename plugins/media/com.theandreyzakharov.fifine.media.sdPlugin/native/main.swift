import AppKit
import CoreText
import Foundation

private let actionID = "com.theandreyzakharov.fifine.media.tile"

struct CanvasTile {
    var groupID: String
    var device: String
    var settings: [String: Any]
    var sdkColumn: Int?
    var sdkRow: Int?
    var column: Int?
    var row: Int?
}

final class MediaPlugin: NSObject, URLSessionWebSocketDelegate {
    private let uuid: String
    private let registerEvent: String
    private let library: URL
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private let frames = FrameQueue()
    private lazy var motion = KeyMotion(frames, socket)
    private var tiles: [String: CanvasTile] = [:]
    private var groups: [String: CanvasGroup] = [:]
    private var displayed: [String: Data] = [:]
    private var lastFrame: [String: Int] = [:]
    private var inspectorContexts: Set<String> = []
    private var lastPreview = Date()

    init(port: String, uuid: String, registerEvent: String) {
        self.uuid = uuid
        self.registerEvent = registerEvent
        library = DeckRuntime.home
            .appendingPathComponent("Library/Application Support/FIFINEPluginSuite/media-canvas", isDirectory: true)
        try? FileManager.default.createDirectory(at: library, withIntermediateDirectories: true)
        super.init()
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        socket = session.webSocketTask(with: URL(string: "ws://127.0.0.1:\(port)")!)
        socket.resume()
        receive()
        Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in self?.tick() }
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didOpenWithProtocol protocol: String?) { send(["event": registerEvent, "uuid": uuid]) }
    private func send(_ object: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: object),
              let value = String(data: data, encoding: .utf8) else { return }
        if object["event"] as? String == "setImage", let context = object["context"] as? String {
            frames.submit(value, context: context, socket: socket)
            return
        }
        socket.send(.string(value)) { error in
            if let error { fputs("Media send: \(error)\n", stderr) }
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

    private func canvasID(_ settings: [String: Any]) -> String {
        let raw = (settings["canvasId"] as? String ?? "default").trimmingCharacters(in: .whitespacesAndNewlines)
        let allowed = raw.unicodeScalars.filter { CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "_- ")).contains($0) }
        let cleaned = String(String.UnicodeScalarView(allowed)).prefix(40)
        return cleaned.isEmpty ? "default" : String(cleaned)
    }
    private func groupID(device: String, settings: [String: Any]) -> String { device + ":" + canvasID(settings) }
    private func group(_ id: String) -> CanvasGroup {
        if let existing = groups[id] { return existing }
        let created = CanvasGroup(id: id, root: library)
        groups[id] = created
        return created
    }
    private func position(_ tile: CanvasTile) -> (Int, Int)? {
        let col = (tile.settings["manualColumn"] as? NSNumber)?.intValue ?? tile.sdkColumn
        let row = (tile.settings["manualRow"] as? NSNumber)?.intValue ?? tile.sdkRow
        guard let col, let row, (0..<5).contains(col), (0..<3).contains(row) else { return nil }
        return (col, row)
    }
    private func remove(_ context: String) {
        motion.forget(context)
        displayed.removeValue(forKey: context)
        guard let tile = tiles.removeValue(forKey: context), let current = groups[tile.groupID] else { return }
        current.contexts.removeValue(forKey: context)
        if current.contexts.isEmpty { groups.removeValue(forKey: tile.groupID); lastFrame.removeValue(forKey: tile.groupID) }
    }
    private func put(_ context: String, device: String, settings: [String: Any], sdkColumn: Int?, sdkRow: Int?) {
        remove(context)
        let id = groupID(device: device, settings: settings)
        var tile = CanvasTile(groupID: id, device: device, settings: settings,
                              sdkColumn: sdkColumn, sdkRow: sdkRow)
        if let (column, row) = position(tile) {
            tile.column = column
            tile.row = row
            group(id).contexts[context] = (column, row)
        }
        tiles[context] = tile
        render(id, only:context)
        if tile.column == nil || tile.row == nil { drawGuide(context) }
        sendStatus(context)
    }

    private func drawGuide(_ context: String, index: Int? = nil, playing: Bool = true) {
        guard let bitmap = CGContext(data:nil,width:126,height:126,bitsPerComponent:8,bytesPerRow:0,
                                     space:CGColorSpaceCreateDeviceRGB(),
                                     bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
        let style = KeyStyle(playing ? tiles[context]?.settings ?? [:] : ["appearance":["motion":"off"]])
        let pink = NSColor(srgbRed:1,green:0.5,blue:0.73,alpha:1)
        bitmap.setFillColor(style.background.cgColor)
        bitmap.fill(CGRect(x:0,y:0,width:126,height:126))
        style.label(bitmap, "MEDIA", y:107, size:11, color:pink)
        style.label(bitmap, index.map { String(format:"%02d",$0+1) } ?? "—", y:34, size:25, color:.white)
        style.label(bitmap, index == nil ? "SET POSITION" : "ADD MEDIA", y:12, size:10, color:pink)
        guard let base = bitmap.makeImage() else { return }
        displayed.removeValue(forKey:context)
        motion.show(KeyFace(base:base,family:.media,action:"tile",style:style,
                            value:index.map { CGFloat($0) }),on:context)
    }

    private func handle(_ message: [String: Any]) {
        guard let event = message["event"] as? String,
              let context = message["context"] as? String else { return }
        let payload = message["payload"] as? [String: Any] ?? [:]
        if event == "willDisappear" { motion.forget(context) }
        switch event {
        case "willAppear":
            guard message["action"] as? String == actionID else { return }
            let settings = payload["settings"] as? [String: Any] ?? [:]
            let coordinates = payload["coordinates"] as? [String: Any] ?? [:]
            put(context, device: message["device"] as? String ?? "unknown", settings: settings,
                sdkColumn: coordinates["column"] as? Int, sdkRow: coordinates["row"] as? Int)
        case "willDisappear": inspectorContexts.remove(context); remove(context)
        case "propertyInspectorDidAppear": inspectorContexts.insert(context); sendStatus(context)
        case "propertyInspectorDidDisappear": inspectorContexts.remove(context)
        case "didReceiveSettings":
            guard let tile = tiles[context] else { return }
            put(context, device: tile.device, settings: payload["settings"] as? [String: Any] ?? [:],
                sdkColumn: tile.sdkColumn, sdkRow: tile.sdkRow)
        case "keyUp":
            guard let tile = tiles[context], let current = groups[tile.groupID] else { return }
            switch current.config.press ?? "toggle" {
            case "next": current.advance()
            case "previous": current.advance(-1)
            case "restart": current.restart()
            default: current.setPlaying(!current.config.playing)
            }
            render(tile.groupID)
            broadcastStatus(tile.groupID)
        case "sendToPlugin":
            guard var tile = tiles[context] else { return }
            inspectorContexts.insert(context)
            if let settings = payload["settings"] as? [String: Any] {
                tile.settings.merge(settings) { _, new in new }
                send(["event": "setSettings", "context": context, "payload": tile.settings])
                put(context, device: tile.device, settings: tile.settings,
                    sdkColumn: tile.sdkColumn, sdkRow: tile.sdkRow)
            }
            guard let currentTile = tiles[context], let current = groups[currentTile.groupID] else { return }
            if let values = payload["canvasSettings"] as? [String: Any] {
                if let fit = values["fit"] as? String, ["fit", "fill", "stretch"].contains(fit) { current.config.fit = fit }
                if let zoom = values["zoom"] as? NSNumber { current.config.zoom = min(3, max(0.2, zoom.doubleValue)) }
                if let x = values["offsetX"] as? NSNumber { current.config.offsetX = min(1, max(-1, x.doubleValue)) }
                if let y = values["offsetY"] as? NSNumber { current.config.offsetY = min(1, max(-1, y.doubleValue)) }
                if let gap = values["gap"] as? NSNumber { current.config.gap = min(24, max(0, gap.intValue)) }
                if let speed = values["speed"] as? NSNumber { current.config.speed = min(3, max(0.25, speed.doubleValue)) }
                if let fps = values["fps"] as? Int { current.config.fps = min(5,max(1,fps)) }
                if let seconds = values["slideshow"] as? Double { current.config.slideshow = min(3600,max(0,seconds)) }
                if let press = values["press"] as? String, ["toggle","restart","next","previous"].contains(press) {
                    current.config.press = press
                }
                current.save()
                render(currentTile.groupID)
                broadcastStatus(currentTile.groupID)
            }
            if payload["choose"] as? Bool == true { chooseFile(for: currentTile.groupID) }
            if payload["append"] as? Bool == true { chooseFile(for: currentTile.groupID, append: true) }
            if let step = payload["advance"] as? Int { current.advance(step); render(currentTile.groupID) }
            if payload["remove"] as? Bool == true {
                do { try current.removeCurrent(); render(currentTile.groupID); broadcastStatus(currentTile.groupID) }
                catch {
                    send(["event":"sendToPropertyInspector","context":context,"action":actionID,
                          "payload":["error":"Could not remove the local media copy"]])
                    return
                }
            }
            if payload["restart"] as? Bool == true { current.restart(); render(currentTile.groupID) }
            if payload["play"] as? Bool == true { current.setPlaying(true); render(currentTile.groupID) }
            if payload["pause"] as? Bool == true { current.setPlaying(false); render(currentTile.groupID) }
            sendStatus(context)
        default: break
        }
    }

    private func chooseFile(for groupID: String, append: Bool = false) {
        guard DeckRuntime.isolated == nil else { return }
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.message = "Choose one image, GIF, or video for the whole canvas"
        NSApplication.shared.setActivationPolicy(.accessory)
        NSApplication.shared.activate(ignoringOtherApps: true)
        panel.begin { [weak self] result in
            guard let self, result == .OK, let url = panel.url,
                  let current = self.groups[groupID] else { return }
            let access = url.startAccessingSecurityScopedResource()
            defer { if access { url.stopAccessingSecurityScopedResource() } }
            do {
                try current.importFile(url, append: append)
                self.render(groupID)
                self.broadcastStatus(groupID)
            } catch {
                for context in current.contexts.keys {
                    self.send(["event": "sendToPropertyInspector", "context": context,
                               "action": actionID, "payload": ["error": "Could not load this image, GIF, or video"]])
                }
            }
        }
    }

    private func tick() {
        for (id, current) in groups {
            guard current.config.playing, !current.contexts.isEmpty else { continue }
            if let seconds = current.config.slideshow, seconds >= 1, current.playlist.count > 1,
               current.elapsed >= seconds {
                current.advance()
                render(id)
                broadcastStatus(id)
                continue
            }
            let now = ProcessInfo.processInfo.systemUptime
            let fps = max(1,min(5,current.config.fps ?? 5))
            let interval = 1.0 / Double(fps)
            guard now - current.lastTick >= interval - 0.01 else { continue }
            current.lastTick = now - current.lastTick > interval * 2 ? now : current.lastTick + interval
            if current.video != nil {
                current.requestVideoFrame { [weak self] in self?.render(id) }
                continue
            }
            guard let asset = current.asset, asset.frameCount > 1 else { continue }
            if lastFrame[id] == current.currentIndex() { continue }
            render(id)
        }
        if Date().timeIntervalSince(lastPreview) >= 1 {
            lastPreview = Date()
            for context in inspectorContexts { sendStatus(context) }
        }
    }
    private func render(_ id: String, only: String? = nil) {
        guard let current = groups[id] else { return }
        if current.video == nil && current.asset == nil {
            for (context, coordinate) in current.contexts where only == nil || only == context {
                drawGuide(context,index:coordinate.row*5+coordinate.column,playing:current.config.playing)
            }
            return
        }
        guard let full = current.frame() else { return }
        lastFrame[id] = current.currentIndex()
        for (context, coordinate) in current.contexts where only == nil || only == context {
            guard let image = current.tile(full, column: coordinate.column, row: coordinate.row) else { continue }
            if displayed[context] == image { continue }
            if displayed[context] == nil { motion.forget(context) }
            displayed[context] = image
            send(["event": "setImage", "context": context,
                  "payload": ["target": 0, "image": "data:image/png;base64,\(image.base64EncodedString())"]])
        }
    }
    private func broadcastStatus(_ id: String) {
        for (context, tile) in tiles where tile.groupID == id { sendStatus(context) }
    }
    private func sendStatus(_ context: String) {
        guard inspectorContexts.contains(context), let tile = tiles[context] else { return }
        let current = group(tile.groupID)
        let positions = current.contexts.values.map { $0.row * 5 + $0.column }
        let duplicate = positions.count != Set(positions).count
        let preview = current.frame().flatMap(current.preview) ?? ""
        let config = current.config
        send(["event": "sendToPropertyInspector", "context": context, "action": actionID,
              "payload": ["column": tile.column as Any? ?? NSNull(), "row": tile.row as Any? ?? NSNull(),
                          "connected": current.contexts.count, "duplicate": duplicate,
                          "positions": positions, "preview": preview,
                          "mediaName": config.mediaName, "frameCount": current.asset?.frameCount ?? current.video?.frameCount ?? 0,
                          "width": current.asset?.width ?? current.video?.width ?? 0,
                          "height": current.asset?.height ?? current.video?.height ?? 0,
                          "duration": current.video?.duration ?? 0, "isVideo": current.video != nil,
                          "fit": config.fit, "zoom": config.zoom, "offsetX": config.offsetX,
                          "offsetY": config.offsetY, "gap": config.gap, "speed": config.speed,
                          "fps": config.fps ?? 5, "press":config.press ?? "toggle",
                          "slideshow":config.slideshow ?? 0, "items":current.playlist.count,
                          "index":(current.playlist.firstIndex(of: config.mediaName) ?? -1) + 1,
                          "playing": config.playing]])
    }
}

let arguments = ProcessInfo.processInfo.arguments
func argument(_ name: String) -> String? {
    guard let index = arguments.firstIndex(of: name), arguments.indices.contains(index + 1) else { return nil }
    return arguments[index + 1]
}
guard let port = argument("-port"), let number = UInt16(port), number > 0, let uuid = argument("-pluginUUID"),
      let event = argument("-registerEvent") else { exit(2) }
let plugin = MediaPlugin(port: port, uuid: uuid, registerEvent: event)
RunLoop.main.run()
withExtendedLifetime(plugin) {}

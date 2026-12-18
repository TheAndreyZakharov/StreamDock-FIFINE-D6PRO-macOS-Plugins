import AppKit
import CoreText
import Foundation

private let actionID = "com.theandreyzakharov.fifine.media.tile"

struct CanvasTile {
    var groupID: String
    var device: String
    var settings: [String: Any]
    var automaticColumn: Int?
    var automaticRow: Int?
    var column: Int?
    var row: Int?
}

final class MediaPlugin: NSObject, URLSessionWebSocketDelegate {
    private let uuid: String
    private let registerEvent: String
    private let library: URL
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private let frames = FrameQueue(), statuses = FrameQueue()
    private lazy var motion = KeyMotion(frames, socket)
    private var tiles: [String: CanvasTile] = [:]
    private var groups: [String: CanvasGroup] = [:]
    private var guides = Set<String>()
    private var timer: Timer?
    private var observers = [NSObjectProtocol]()
    private var accessibilityObserver: NSObjectProtocol?
    private var reduced = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    private var now: Double { ProcessInfo.processInfo.systemUptime }
    private var constrained: Bool {
        ProcessInfo.processInfo.isLowPowerModeEnabled || ProcessInfo.processInfo.thermalState == .serious
    }
    private lazy var wall = WallPipe { [weak self] body, done in
        guard let self else { done(false); return }
        self.socket.send(.string(body)) { [weak self] error in
            if error != nil { self?.hostEnded() }
            DispatchQueue.main.async { done(error == nil) }
        }
    }
    private var inspectorContexts: Set<String> = []
    private var lastPreview = 0.0
    private var upload: MediaUpload?
    private var uploadTimer: Timer?

    init(port: String, uuid: String, registerEvent: String) {
        self.uuid = uuid
        self.registerEvent = registerEvent
        library = DeckRuntime.home
            .appendingPathComponent("Library/Application Support/FIFINEPluginSuite/media-canvas", isDirectory: true)
        try? FileManager.default.createDirectory(at: library, withIntermediateDirectories: true)
        super.init()
        frames.onFailure = { [weak self] in self?.hostEnded() }; statuses.onFailure=frames.onFailure
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        socket = session.webSocketTask(with: URL(string: "ws://127.0.0.1:\(port)")!)
        socket.maximumMessageSize = 256 * 1024
        socket.resume()
        receive()
        accessibilityObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName:NSWorkspace.accessibilityDisplayOptionsDidChangeNotification,object:nil,queue:.main) { [weak self] _ in
                guard let self else { return }
                self.reduced = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
                self.refreshPolicy()
            }
        for name in [ProcessInfo.thermalStateDidChangeNotification, .NSProcessInfoPowerStateDidChange] {
            observers.append(NotificationCenter.default.addObserver(forName:name,object:nil,queue:.main) {
                [weak self] _ in self?.refreshPolicy()
            })
        }
    }
    deinit {
        timer?.invalidate()
        if let accessibilityObserver { NSWorkspace.shared.notificationCenter.removeObserver(accessibilityObserver) }
        for observer in observers { NotificationCenter.default.removeObserver(observer) }
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didOpenWithProtocol protocol: String?) { send(["event": registerEvent, "uuid": uuid]) }
    // URLSession can report send failure, task completion, close, or receive
    // failure first (notably a TCP reset with a large preview outstanding).
    // Persisted changes finish on main; don't run AppKit/CFNetwork process-exit
    // destructors concurrently with the PNG encoder after the SDK host is gone.
    private func hostEnded() {
        DispatchQueue.main.async { [weak self] in
            self?.clearUpload()
            Darwin._exit(0)
        }
    }
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) { hostEnded() }
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if task === socket { hostEnded() }
    }
    private func send(_ object: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: object),
              let value = String(data: data, encoding: .utf8) else { return }
        if object["event"] as? String == "sendToPropertyInspector", let key=object["context"] as? String,
           (object["payload"] as? [String:Any])?["uploadAck"] == nil {
            statuses.submit(value,context:key,socket:socket); return
        }
        socket.send(.string(value)) { [weak self] error in if error != nil { self?.hostEnded() } }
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
                self.hostEnded()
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
    // Core canvas coordinates are top-down, matching CGImage crops and the
    // Inspector grid. FIFINE's 5 × 3 deck reports row zero at the bottom in
    // willAppear. Convert exactly once, before storing automatic coordinates.
    private func physicalRow(fromDeckRow value: Any?) -> Int? {
        guard let row = value as? Int, (0..<3).contains(row) else { return nil }
        return 2 - row
    }

    private func position(_ tile: CanvasTile) -> (Int, Int)? {
        let col = (tile.settings["manualColumn"] as? NSNumber)?.intValue ?? tile.automaticColumn
        let row = (tile.settings["manualRow"] as? NSNumber)?.intValue ?? tile.automaticRow
        guard let col, let row, (0..<5).contains(col), (0..<3).contains(row) else { return nil }
        return (col, row)
    }
    private func remove(_ context: String, notify: Bool = true) {
        if upload?.context == context { clearUpload() }
        motion.forget(context); guides.remove(context); inspectorContexts.remove(context); statuses.forget(context)
        guard let tile = tiles.removeValue(forKey:context), let g = groups[tile.groupID] else { return }
        g.contexts.removeValue(forKey:context); g.unpositioned.remove(context)
        if g.contexts.isEmpty && g.unpositioned.isEmpty {
            wall.invalidate(g.id); g.video?.cancel(); groups.removeValue(forKey:g.id); schedule()
        } else if notify { changed(g.id) }
    }

    private func put(_ context: String, device: String, settings: [String:Any], automaticColumn: Int?, automaticRow: Int?, appeared:Bool=false) {
        let id = groupID(device:device,settings:settings)
        let old = tiles[context]
        if let old, old.groupID != id {
            let inspecting = inspectorContexts.contains(context)
            remove(context)
            if inspecting { inspectorContexts.insert(context) }
        }
        let g=group(id)
        var tile=CanvasTile(groupID:id,device:device,settings:settings,automaticColumn:automaticColumn,automaticRow:automaticRow)
        if let (c,r)=position(tile) {
            tile.column=c; tile.row=r
            g.contexts[context]=(c,r); g.unpositioned.remove(context)
        } else {
            g.contexts.removeValue(forKey:context); g.unpositioned.insert(context)
        }
        tiles[context]=tile
        if tile.column == nil { drawGuide(context,playing:g.config.playing) }
        let moved = old?.groupID != id || old?.column != tile.column || old?.row != tile.row
        if moved || appeared { changed(id,guideOnly:context) }
        else if g.asset == nil && g.video == nil, let c=tile.column, let r=tile.row {
            drawGuide(context,index:r*5+c,playing:g.config.playing)
        }
        sendStatus(context)
    }

    private func guideFace(_ context: String, index: Int?, playing: Bool) -> KeyFace? {
        guard let bitmap = CGContext(data:nil,width:126,height:126,bitsPerComponent:8,bytesPerRow:0,
                                     space:CGColorSpaceCreateDeviceRGB(),
                                     bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        var settings = tiles[context]?.settings ?? [:]
        if !playing {
            var appearance = settings["appearance"] as? [String:Any] ?? [:]
            appearance["motion"] = "off"
            settings["appearance"] = appearance
        }
        let style = KeyStyle(settings)
        let expanded = !style.showTitle
        let plain = !style.showDecoration
        let pink = NSColor(srgbRed:1,green:0.5,blue:0.73,alpha:1)
        bitmap.setFillColor(style.background.cgColor)
        bitmap.fill(CGRect(x:0,y:0,width:126,height:126))
        style.label(bitmap, "MEDIA", y:107, size:11, color:pink)
        style.label(bitmap, index.map { String(format:"%02d",$0+1) } ?? "—",
                    y: plain ? (expanded ? 53 : 49) : (expanded ? 28 : 34),
                    size: plain ? (expanded ? 43 : 37) : (expanded ? 34 : 25), color: .white)
        style.label(bitmap, index == nil ? "SET POSITION" : "ADD MEDIA",
                    y: plain ? 22 : (expanded ? 8 : 12), size: plain || expanded ? 12 : 10, color: pink)
        guard let base = bitmap.makeImage() else { return nil }
        return KeyFace(base: base, family: .media, action: "tile", style: style,
                       value: index.map { CGFloat($0) }, drawsGlyph: style.showDecoration,
                       glyphTransform: expanded ? CGAffineTransform(a:1.35,b:0,c:0,d:1.35,tx:0,ty:7) : .identity)
    }

    private func drawGuide(_ context: String, index: Int? = nil, playing: Bool = true) {
        guard let face = guideFace(context, index: index, playing: playing) else { return }
        guides.insert(context)
        motion.show(face, on: context)
    }

    private func handle(_ message: [String: Any]) {
        guard let event=message["event"] as? String else { return }
        // Device-level SDK events have no action context. Old device contexts
        // must not satisfy the ready barrier after a reconnect.
        if event == "deviceDidDisconnect", let device=message["device"] as? String {
            for key in tiles.compactMap({ $0.value.device == device ? $0.key : nil }) { remove(key,notify:false) }
            schedule(); return
        }
        if event == "systemDidWakeUp" { refreshPolicy(); return }
        guard let context=message["context"] as? String else { return }
        let payload=message["payload"] as? [String:Any] ?? [:]
        switch event {
        case "willAppear":
            guard message["action"] as? String == actionID else { return }
            let settings = payload["settings"] as? [String: Any] ?? [:]
            let coordinates = payload["coordinates"] as? [String: Any] ?? [:]
            put(context, device: message["device"] as? String ?? "unknown", settings: settings,
                automaticColumn: coordinates["column"] as? Int, automaticRow: physicalRow(fromDeckRow:coordinates["row"]), appeared:true)
        case "willDisappear": remove(context)
        case "propertyInspectorDidAppear": inspectorContexts.insert(context); sendStatus(context); schedule()
        case "propertyInspectorDidDisappear":
            if upload?.context == context { clearUpload() }
            inspectorContexts.remove(context); statuses.forget(context); schedule()
        case "didReceiveSettings":
            guard let tile = tiles[context] else { return }
            put(context, device: tile.device, settings: payload["settings"] as? [String: Any] ?? [:],
                automaticColumn: tile.automaticColumn, automaticRow: tile.automaticRow)
        case "keyUp":
            guard let tile = tiles[context], let current = groups[tile.groupID] else { return }
            switch current.config.press ?? "toggle" {
            case "next": current.advance()
            case "previous": current.advance(-1)
            case "restart": current.restart()
            default: current.setPlaying(!current.config.playing)
            }
            changed(tile.groupID)
        case "sendToPlugin":
            guard var tile = tiles[context] else { return }
            inspectorContexts.insert(context)
            if let request = payload["mediaUpload"] as? [String:Any] {
                // Keep the existing wall timer alive between upload chunks.
                handleUpload(request,context:context,tile:tile)
                return
            }
            schedule()
            if let settings = payload["settings"] as? [String: Any] {
                tile.settings.merge(settings) { _, new in new }
                send(["event": "setSettings", "context": context, "payload": tile.settings])
                put(context, device: tile.device, settings: tile.settings,
                    automaticColumn: tile.automaticColumn, automaticRow: tile.automaticRow)
            }
            guard let currentTile = tiles[context], let current = groups[currentTile.groupID] else { return }
            if let values = payload["canvasSettings"] as? [String: Any] {
                if let fit = values["fit"] as? String, ["fit", "fill", "stretch"].contains(fit) { current.config.fit = fit }
                if let zoom = values["zoom"] as? NSNumber { current.config.zoom = min(3, max(0.2, zoom.doubleValue)) }
                if let x = values["offsetX"] as? NSNumber { current.config.offsetX = min(1, max(-1, x.doubleValue)) }
                if let y = values["offsetY"] as? NSNumber { current.config.offsetY = min(1, max(-1, y.doubleValue)) }
                if let gap = values["gap"] as? NSNumber { current.config.gap = min(24, max(0, gap.intValue)) }
                if let speed = values["speed"] as? NSNumber { current.config.speed = min(3, max(0.25, speed.doubleValue)) }
                if let fps=values["fps"] as? Int, CanvasConfig.rates.contains(fps) { current.config.fps=fps }
                if let wait=values["waitForAll"] as? Bool { current.config.waitForAll=wait }
                if let seconds = values["slideshow"] as? Double { current.config.slideshow = min(3600,max(0,seconds)) }
                if let press = values["press"] as? String, ["toggle","restart","next","previous"].contains(press) {
                    current.config.press = press
                }
                current.save()
                changed(currentTile.groupID)
            }
            if let step = payload["advance"] as? Int { current.advance(step); changed(currentTile.groupID) }
            if payload["remove"] as? Bool == true {
                do { try current.removeCurrent(); changed(currentTile.groupID) }
                catch {
                    send(["event":"sendToPropertyInspector","context":context,"action":actionID,
                          "payload":["error":"Could not remove the local media copy"]])
                    return
                }
            }
            if payload["restart"] as? Bool == true { current.restart(); changed(currentTile.groupID) }
            if payload["play"] as? Bool == true { current.setPlaying(true); changed(currentTile.groupID) }
            if payload["pause"] as? Bool == true { current.setPlaying(false); changed(currentTile.groupID) }
            sendStatus(context)
        default: break
        }
    }

    private func clearUpload() {
        uploadTimer?.invalidate()
        uploadTimer = nil
        upload = nil
    }

    private func uploadAck(_ context: String, id: String, request: Int,
                           offset: Int? = nil, completed: Bool = false, error: String? = nil) {
        var ack: [String:Any] = ["id":id,"request":request,"completed":completed]
        if let offset { ack["offset"] = offset }
        if let error { ack["error"] = error }
        send(["event":"sendToPropertyInspector","context":context,"action":actionID,"payload":["uploadAck":ack]])
    }

    private func handleUpload(_ message: [String:Any], context: String, tile: CanvasTile) {
        guard let id = message["id"] as? String, UUID(uuidString:id) != nil,
              let request = MediaUpload.integer(message["request"]), request > 0,
              let command = message["type"] as? String else { return }
        func ack(_ offset: Int? = nil, completed: Bool = false, error: String? = nil) {
            uploadAck(context,id:id,request:request,offset:offset,completed:completed,error:error)
        }
        if command == "begin" {
            guard upload == nil else { ack(error:"Another file is being loaded"); return }
            guard let group = groups[tile.groupID], let name = message["name"] as? String,
                  let size = MediaUpload.integer(message["size"]), let mode = message["mode"] as? String,
                  ["replace","append"].contains(mode) else { ack(error:"Unsupported file or size"); return }
            let append = mode == "append"
            if append && group.playlist.count >= 32 { ack(error:"The playlist is full"); return }
            do {
                upload = try MediaUpload(id:id,context:context,groupID:tile.groupID,group:group,
                                         append:append,name:name,size:size)
                uploadTimer = Timer.scheduledTimer(withTimeInterval:2,repeats:true) { [weak self] _ in
                    guard let self, let active = self.upload,
                          self.now - active.updated >= MediaUpload.timeout else { return }
                    self.clearUpload()
                }
                ack(0)
            } catch { ack(error:"Unsupported file or size") }
            return
        }
        guard let active = upload, active.id == id, active.context == context,
              active.groupID == tile.groupID, active.group === groups[tile.groupID] else {
            ack(error:"This upload is no longer active")
            return
        }
        if command == "cancel" { clearUpload(); ack(); return }
        if command == "chunk" {
            do {
                guard let offset = MediaUpload.integer(message["offset"]), let chunk = message["data"] as? String
                else { throw UploadError.invalidChunk }
                try active.write(encoded:chunk,position:offset)
                ack(active.offset)
            } catch {
                clearUpload()
                ack(error:"File transfer interrupted. Try again.")
            }
            return
        }
        if command == "finish" {
            do {
                try active.finish()
                try active.group.importFile(active.file,append:active.append,staged:true)
                clearUpload()
                ack(active.offset,completed:true)
                changed(active.groupID)
                sendStatus(context)
            } catch {
                clearUpload()
                ack(error:"Could not load this image, GIF, or video")
            }
        }
    }

    private func align(_ g: CanvasGroup, at time: Double) {
        let canRun = g.config.playing && !g.contexts.isEmpty && !reduced &&
            ProcessInfo.processInfo.thermalState != .critical && (!(g.config.waitForAll ?? true) || g.ready)
        g.clock.set(running:canRun,speed:min(3,max(0.25,g.config.speed)),at:time)
    }
    private func refreshPolicy() {
        for id in Array(groups.keys) { changed(id) }
        schedule()
    }
    private func period(_ g:CanvasGroup) -> Double {
        let cap=constrained ? min(2,g.config.frameCap) : g.config.frameCap
        let speed=min(3,max(0.25,g.config.speed)), base=1/Double(cap)
        if let asset=g.asset { return asset.samplingPeriod(cap:cap,speed:speed) }
        if let video=g.video {
            let ratio=base*speed/video.duration
            if ratio>=0.99 && abs(ratio-ratio.rounded())<0.02 {
                return base+min(video.duration/2,1/max(1,video.nominalFPS))/speed
            }
        }
        return base
    }
    private func schedule() {
        let t=now
        var deadline=inspectorContexts.isEmpty ? Double.infinity : lastPreview+1
        for g in groups.values {
            if let retry=g.retryAt { deadline=min(deadline,retry) }
            guard g.clock.running else { continue }
            if g.video != nil || (g.asset?.frameCount ?? 0)>1 { deadline=min(deadline,g.nextTick) }
            if let seconds=g.config.slideshow, seconds>=1, g.playlist.count>1 {
                deadline=min(deadline,t+seconds-g.clock.sample(t).played)
            }
        }
        timer?.invalidate(); timer=nil
        guard deadline.isFinite else { return }
        let delay=max(0.001,deadline-t)
        timer=Timer.scheduledTimer(withTimeInterval:delay,repeats:false) { [weak self] _ in self?.tick() }
        timer?.tolerance=min(0.003,delay/16)
    }
    private func changed(_ id: String, guideOnly: String? = nil) {
        guard let g=groups[id] else { return }
        g.revision &+= 1; g.offered=nil; g.retryAt=nil; g.video?.cancel(); wall.invalidate(id)
        let t=now
        align(g,at:t); g.nextTick=t+period(g)
        if g.video == nil && g.asset == nil {
            g.published=nil; g.previewPNG=nil
            for (context,p) in g.contexts where guideOnly == nil || guideOnly == context {
                drawGuide(context,index:p.row*5+p.column,playing:g.config.playing)
            }
        } else {
            for key in g.contexts.keys where guides.remove(key) != nil { motion.forget(key) }
            present(g,at:t)
        }
        schedule(); broadcastStatus(id)
    }

    private func tick() {
        let t=now
        for g in groups.values {
            if let retry=g.retryAt, retry <= t {
                g.retryAt=nil; present(g,at:t)
            }
            guard g.clock.running else { continue }
            if let seconds=g.config.slideshow, seconds>=1, g.playlist.count>1,
               g.clock.sample(t).played >= seconds {
                g.advance(); changed(g.id); continue
            }
            guard g.video != nil || (g.asset?.frameCount ?? 0)>1, t+0.001 >= g.nextTick else { continue }
            let period=period(g)
            g.nextTick=max(t+period*0.5,g.nextTick+period)
            present(g,at:t)
        }
        if t-lastPreview >= 1 {
            lastPreview=t
            for context in inspectorContexts { sendStatus(context) }
        }
        schedule()
    }

    private func present(_ g: CanvasGroup, at time: Double) {
        guard !g.contexts.isEmpty, g.contexts.count<=15 else { return }
        let seconds=g.clock.sample(time).source, revision=g.revision
        if let asset=g.asset {
            let index=asset.index(elapsed:seconds)
            offer(g,signature:index,seconds:seconds.truncatingRemainder(dividingBy:asset.duration)) {
                asset.image(at:index)
            }
        } else if let video=g.video {
            let index=video.index(elapsed:seconds)
            let use: ()->Void = { [weak self,weak g,weak video] in
                guard let self, let g, let video, self.groups[g.id] === g,
                      g.revision == revision, g.video === video, video.cachedIndex==index else { return }
                let image=video.cachedImage, pts=video.actualSeconds
                self.offer(g,signature:Int((pts*Double(CanvasVideo.timescale)).rounded()),seconds:pts) { image }
            }
            if video.cachedIndex == index { use() }
            else { video.request(index:index,completed:use) }
        }
    }

    private func offer(_ g: CanvasGroup, signature: Int, seconds: Double, source: @escaping ()->CGImage?) {
        guard signature != g.offered else { return }
        let id=g.id, revision=g.revision, config=g.config
        let members=g.contexts.sorted {
            let a=$0.value.row*5+$0.value.column, b=$1.value.row*5+$1.value.column
            return a==b ? $0.key<$1.key : a<b
        }
        g.offered=signature; g.ticket &+= 1
        let ticket=g.ticket
        wall.offer(id,prepare:{
            guard let image=source(), let full=CanvasGroup.frame(config:config,image:image) else { return nil }
            var packets=[String]()
            for (key,p) in members {
                guard let data=CanvasGroup.tile(full,column:p.column,row:p.row,gap:config.gap) else { return nil }
                let msg:[String:Any]=["event":"setImage","context":key,
                    "payload":["target":0,"image":"data:image/png;base64,"+data.base64EncodedString()]]
                guard let json=try? JSONSerialization.data(withJSONObject:msg),
                      let body=String(data:json,encoding:.utf8) else { return nil }
                packets.append(body)
            }
            return WallPipe.Batch(image:full,packets:packets)
        },done:{ [weak self,weak g] result,batch,span in
            guard let self, let g, self.groups[id] === g else { return }
            if case .superseded=result { g.droppedGroups &+= 1 }
            guard g.revision==revision else { return }
            if case .sent=result, let batch {
                g.sentGroups &+= 1; g.lastSendSpan=span; g.presentedSourceSeconds=seconds
                g.published=batch.image; g.previewPNG=nil
            } else if g.ticket==ticket {
                g.offered=nil
                if case .superseded=result {
                    // A ninth independent waiting wall was not admitted. A
                    // paused/still poster must retry too, without a busy loop.
                    g.retryAt=self.now+0.25; self.schedule()
                }
            }
        })
    }

    private func broadcastStatus(_ id: String) {
        for (context, tile) in tiles where tile.groupID == id { sendStatus(context) }
    }
    private func sendStatus(_ context: String) {
        guard inspectorContexts.contains(context), let tile = tiles[context] else { return }
        let current = group(tile.groupID)
        let positions = current.contexts.values.map { $0.row * 5 + $0.column }
        let duplicate = positions.count != Set(positions).count
        if current.previewPNG == nil {
            let snapshot = current.published ?? (current.asset == nil && current.video == nil
                ? CanvasGroup.frame(config:current.config,image:nil) : nil)
            current.previewPNG = snapshot.flatMap(current.preview)
        }
        let preview = current.previewPNG ?? ""
        let config = current.config
        let index = current.contexts[context].map { $0.row * 5 + $0.column }
        // Only the setup guide uses appearance. The wall preview is the
        // original selected media and stays separate from this key preview.
        let guide = (index == nil || (current.asset == nil && current.video == nil))
            ? guideFace(context, index: index, playing: config.playing)?.png(0) : nil
        send(["event": "sendToPropertyInspector", "context": context, "action": actionID,
              "payload": ["column": tile.column as Any? ?? NSNull(), "row": tile.row as Any? ?? NSNull(),
                          "connected": Set(positions).count, "duplicate": duplicate,
                          "positions": positions, "preview": preview,
                          "guidePreview": guide.map { "data:image/png;base64," + $0.base64EncodedString() } ?? "",
                          "mediaName": config.mediaName, "mediaDisplayName": config.mediaDisplayNames?[config.mediaName] ?? config.mediaName,
                          "frameCount": current.asset?.frameCount ?? 0,
                          "width": current.asset?.width ?? current.video?.width ?? 0,
                          "height": current.asset?.height ?? current.video?.height ?? 0,
                          "duration": current.video?.duration ?? 0, "isVideo": current.video != nil,
                          "fit": config.fit, "zoom": config.zoom, "offsetX": config.offsetX,
                          "offsetY": config.offsetY, "gap": config.gap, "speed": config.speed,
                          "fps":config.frameCap, "waitForAll":config.waitForAll ?? true, "ready":current.ready, "unpositioned":current.unpositioned.count,
                          "heldForTiles":(config.waitForAll ?? true) && !current.ready,
                          "motionSuppressed":reduced || ProcessInfo.processInfo.thermalState == .critical,
                          "sentGroups":current.sentGroups, "droppedGroups":current.droppedGroups,
                          "sendSpanMs":current.lastSendSpan*1000, "sourceSeconds":current.presentedSourceSeconds,
                          "press":config.press ?? "toggle",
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

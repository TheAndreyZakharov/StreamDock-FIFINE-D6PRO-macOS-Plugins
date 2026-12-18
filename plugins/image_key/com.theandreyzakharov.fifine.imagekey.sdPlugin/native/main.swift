import AppKit
import CoreFoundation
import Foundation

private let actionID = "com.theandreyzakharov.fifine.imagekey.image"

private final class ImageKey {
    let device: String
    var id: String?
    var image: ImageAsset?
    var placement = Placement.fill
    var shownAt: TimeInterval = 0
    var lastFrame = -1

    init(device: String) { self.device = device }

    var settings: [String:Any] {
        var value: [String:Any] = ["placement":placement.rawValue]
        if let id { value["imageID"] = id }
        return value
    }
}

private final class ImageTransfer {
    static let chunkSize = 32 * 1024
    static let encodedLimit = ((chunkSize + 2) / 3) * 4
    static let timeout: TimeInterval = 20
    let id: String, context: String, key: ImageKey, size: Int
    var bytes = Data()
    var request: Int
    var updated = ProcessInfo.processInfo.systemUptime
    var finishing = false

    init(id: String, context: String, key: ImageKey, size: Int, request: Int) {
        self.id=id; self.context=context; self.key=key; self.size=size; self.request=request
    }

    func append(encoded: String, offset: Int) -> Bool {
        guard offset == bytes.count, encoded.utf8.count <= Self.encodedLimit,
              let chunk = Data(base64Encoded:encoded), !chunk.isEmpty,
              chunk.count <= Self.chunkSize, chunk.count <= size - bytes.count else { return false }
        bytes.append(chunk)
        return true
    }
}

private struct AnimatedPreview {
    let context: String
    var expires: TimeInterval
    var lastFrame = -1
    var nextFrameAt: TimeInterval = 0
}

private final class ImageKeyPlugin: NSObject, URLSessionWebSocketDelegate {
    private let uuid: String, registerEvent: String
    private let library = ImageLibrary()
    private let frames = FrameQueue(), previewFrames = FrameQueue()
    private var animatedPreview: AnimatedPreview?
    private let decoder = DispatchQueue(label:"imagekey.decode",qos:.userInitiated)
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private var keys: [String:ImageKey] = [:]
    private var transfer: ImageTransfer?
    private var watchdog: Timer?
    private var decoding = false
    private var ended = false
    private var timer: Timer?
    private var observers: [NSObjectProtocol] = []
    private var workspaceObserver: NSObjectProtocol?
    private var order: [String] = []
    private var cursor = 0
    private var quiet = false
    private var reduce = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    private var uptime: TimeInterval { ProcessInfo.processInfo.systemUptime }
    private var suppressed: Bool { reduce || ProcessInfo.processInfo.thermalState == .critical }

    init(port: UInt16, uuid: String, event: String) {
        self.uuid=uuid; registerEvent=event
        super.init()
        frames.onFailure = { [weak self] in self?.end() }
        previewFrames.onFailure = { [weak self] in self?.end() }
        session = URLSession(configuration:.ephemeral,delegate:self,delegateQueue:nil)
        socket = session.webSocketTask(with:URL(string:"ws://127.0.0.1:\(port)")!)
        socket.maximumMessageSize = 256*1024
        socket.resume()
        receive()
        workspaceObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName:NSWorkspace.accessibilityDisplayOptionsDidChangeNotification,object:nil,queue:.main) { [weak self] _ in
                guard let self else { return }
                self.reduce = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
                self.refreshPolicy()
            }
        for name in [ProcessInfo.thermalStateDidChangeNotification, .NSProcessInfoPowerStateDidChange] {
            observers.append(NotificationCenter.default.addObserver(forName:name,object:nil,queue:.main) { [weak self] _ in
                self?.refreshPolicy()
            })
        }
    }

    func urlSession(_ session:URLSession,webSocketTask:URLSessionWebSocketTask,didOpenWithProtocol protocol:String?) {
        send(["event":registerEvent,"uuid":uuid])
    }

    func urlSession(_ session:URLSession,webSocketTask:URLSessionWebSocketTask,didCloseWith closeCode:URLSessionWebSocketTask.CloseCode,reason:Data?) {
        end()
    }

    func urlSession(_ session:URLSession,task:URLSessionTask,didCompleteWithError error:Error?) {
        if task === socket && error != nil { end() }
    }

    private func end() {
        DispatchQueue.main.async { [weak self] in
            guard let self, !self.ended else { return }
            self.ended=true
            self.timer?.invalidate(); self.clearTransfer()
            Darwin._exit(0)
        }
    }

    private func body(_ object: [String:Any]) -> String? {
        guard let data=try? JSONSerialization.data(withJSONObject:object) else { return nil }
        return String(data:data,encoding:.utf8)
    }

    private func send(_ object: [String:Any]) {
        guard let text=body(object) else { return }
        socket.send(.string(text)) { [weak self] error in if error != nil { self?.end() } }
    }

    private func receive() {
        socket.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let message):
                if case .string(let text)=message, let data=text.data(using:.utf8),
                   let value=try? JSONSerialization.jsonObject(with:data) as? [String:Any] {
                    DispatchQueue.main.async { if !self.ended { self.handle(value) } }
                }
                self.receive()
            case .failure: self.end()
            }
        }
    }

    private func handle(_ message: [String:Any]) {
        guard let event=message["event"] as? String else { return }
        // Explicitly no keyDown/keyUp path, even when an animated image is
        // visible. The device button sends no commands and changes no state.
        if event == "keyUp" || event == "keyDown" { return }
        if event == "deviceDidDisconnect", let device=message["device"] as? String {
            for context in keys.compactMap({ $0.value.device==device ? $0.key : nil }) { remove(context) }
            schedule()
            return
        }
        if event == "systemDidWakeUp" { refreshPolicy(); return }
        guard let context=message["context"] as? String, (1...512).contains(context.utf8.count),
              message["action"] == nil || message["action"] as? String==actionID else { return }
        let payload=message["payload"] as? [String:Any] ?? [:]
        if event == "willAppear" {
            guard message["action"] as? String == actionID else { return }
            let device=message["device"] as? String ?? ""
            if keys[context]?.device != device { remove(context) }
            if keys[context]==nil { keys[context]=ImageKey(device:device) }
            if let key=keys[context] { restore(payload["settings"] as? [String:Any] ?? [:],key:key,context:context,force:true) }
            return
        }
        guard let key=keys[context] else { return }
        switch event {
        case "willDisappear": remove(context); schedule()
        case "propertyInspectorDidAppear": status(context,key); preview(context,key)
        case "propertyInspectorDidDisappear":
            if transfer?.context==context { clearTransfer() }
            stopPreview(context)
        case "didReceiveSettings":
            guard let settings=payload["settings"] as? [String:Any] else { return }
            restore(settings,key:key,context:context)
        case "sendToPlugin":
            if let request=payload["imageUpload"] as? [String:Any] { upload(request,context:context,key:key); return }
            if payload["clearImage"] as? Bool == true {
                if transfer?.context==context { clearTransfer() }
                key.id=nil; key.image=nil; persist(context,key)
                present(context,key,force:true); schedule(); status(context,key); preview(context,key)
            } else if let settings=payload["settings"] as? [String:Any],
                      let raw=settings["placement"] as? String, let placement=Placement(rawValue:raw) {
                key.placement=placement; persist(context,key)
                present(context,key,force:true); status(context,key); preview(context,key)
            } else {
                if let watch = payload["watchPreview"] as? Bool {
                    if watch { startPreview(context) } else { stopPreview(context) }
                }
                if payload["requestStatus"] as? Bool == true { status(context,key) }
                if payload["requestPreview"] as? Bool == true { preview(context,key) }
            }
        default: break
        }
    }

    private func restore(_ settings: [String:Any],key: ImageKey,context: String,force: Bool=false) {
        let requested=(settings["imageID"] as? String).flatMap { ImageLibrary.valid($0) ? $0 : nil }
        let previous=key.placement
        key.placement=(settings["placement"] as? String).flatMap(Placement.init) ?? .fill
        if requested != key.id || (force && requested != nil && key.image == nil) {
            if transfer?.context==context { clearTransfer() }
            key.id=requested; key.image=requested.flatMap(library.load)
            key.shownAt=uptime; key.lastFrame = -1
        }
        if force || key.lastFrame == -1 || previous != key.placement { present(context,key,force:true) }
        schedule()
    }

    private func remove(_ context: String) {
        if transfer?.context==context { clearTransfer() }
        stopPreview(context)
        keys.removeValue(forKey:context); frames.forget(context)
    }

    private func persist(_ context: String, _ key: ImageKey) {
        send(["event":"setSettings","context":context,"payload":key.settings])
    }

    private func frameIndex(_ key: ImageKey) -> Int {
        guard !suppressed, let image=key.image else { return 0 }
        return image.index(at:uptime - key.shownAt)
    }

    private func uri(_ key: ImageKey, _ index: Int) -> String {
        let data=key.image?.frames[index].png(key.placement) ?? ImageAsset.black
        return "data:image/png;base64,"+data.base64EncodedString()
    }

    private func present(_ context: String, _ key: ImageKey, force: Bool=false) {
        let index=frameIndex(key)
        guard force || index != key.lastFrame else { return }
        guard let value=body(["event":"setImage","context":context,
                              "payload":["target":0,"image":uri(key,index)]]) else { return }
        key.lastFrame=index
        frames.submit(value,context:context,socket:socket)
    }

    private func inspector(_ context: String, _ payload: [String:Any]) {
        send(["event":"sendToPropertyInspector","action":actionID,"context":context,"payload":payload])
    }

    private func status(_ context: String, _ key: ImageKey) {
        let state: String
        if let image=key.image {
            state=image.limited ? "poster" : image.animated
                ? (suppressed ? "paused" : image.sampled == true ? "sampled" : "animated") : "still"
        } else { state=key.id==nil ? "empty" : "missing" }
        inspector(context,["imageKey":["status":state,"placement":key.placement.rawValue,"canClear":key.id != nil]])
    }

    private func preview(_ context: String, _ key: ImageKey) {
        inspector(context,["keyPreview":uri(key,frameIndex(key))])
    }

    private func startPreview(_ context: String) {
        let expires = uptime+10
        if animatedPreview?.context==context {
            animatedPreview?.expires=expires
        } else {
            if let previous=animatedPreview?.context { stopPreview(previous) }
            animatedPreview=AnimatedPreview(context:context,expires:expires)
        }
    }

    private func stopPreview(_ context: String) {
        guard animatedPreview?.context==context else { return }
        animatedPreview=nil
        previewFrames.forget(context)
    }

    private func previewTick(_ now: TimeInterval) {
        guard var watch=animatedPreview else { return }
        guard now<watch.expires, let key=keys[watch.context] else { stopPreview(watch.context); return }
        guard now>=watch.nextFrameAt, key.image?.animated==true, !previewFrames.isBusy(watch.context) else { return }
        let index=frameIndex(key)
        guard index != watch.lastFrame,
              let value=body(["event":"sendToPropertyInspector","action":actionID,"context":watch.context,
                              "payload":["keyPreview":uri(key,index)]]) else { return }
        watch.lastFrame=index; watch.nextFrameAt=now+0.10
        animatedPreview=watch
        previewFrames.submit(value,context:watch.context,socket:socket)
    }

    private func refreshPolicy() {
        schedule()
        for context in order {
            if let key=keys[context] { present(context,key) }
        }
        if let watch=animatedPreview, watch.expires>uptime, let key=keys[watch.context] {
            status(watch.context,key); preview(watch.context,key)
            animatedPreview?.lastFrame = -1
        }
    }

    private func schedule() {
        order=keys.compactMap { $0.value.image?.animated == true ? $0.key : nil }.sorted()
        let slow=ProcessInfo.processInfo.isLowPowerModeEnabled || ProcessInfo.processInfo.thermalState == .serious
        if (suppressed || order.isEmpty || slow != quiet), let timer { timer.invalidate(); self.timer=nil }
        quiet=slow
        guard !suppressed, !order.isEmpty, timer==nil else { return }
        // Millisecond periods not divisible by common GIF centisecond
        // delays traverse, rather than lock to, very short source loops.
        timer=Timer.scheduledTimer(withTimeInterval:slow ? 0.127 : 0.053,repeats:true) { [weak self] _ in self?.tick() }
        timer?.tolerance=0.006
    }

    private func tick() {
        guard !order.isEmpty, !suppressed else { return }
        // Fair, bounded motion; no more than 3 active tiles per tick, no
        // hidden tiles, and no catch-up sends on a backed-up connection.
        for _ in 0..<min(3,order.count) {
            let context=order[cursor%order.count]
            cursor=(cursor+1)%order.count
            if !frames.isBusy(context), let key=keys[context] { present(context,key) }
        }
        previewTick(uptime)
    }

    private func clearTransfer() {
        watchdog?.invalidate(); watchdog=nil; transfer=nil
    }

    private func integer(_ value: Any?) -> Int? {
        guard let n=value as? NSNumber, CFGetTypeID(n) != CFBooleanGetTypeID() else { return nil }
        return Int(exactly:n.doubleValue)
    }

    private func upload(_ request: [String:Any],context: String,key: ImageKey) {
        guard let id=request["id"] as? String, UUID(uuidString:id) != nil,
              let number=integer(request["request"]), (1...4_096).contains(number),
              let command=request["type"] as? String else { return }
        func reply(_ offset: Int?=nil, completed: Bool=false, error: String?=nil) {
            var ack: [String:Any] = ["id":id,"request":number,"completed":completed]
            if let offset { ack["offset"]=offset }
            if let error { ack["error"]=error }
            inspector(context,["imageUploadAck":ack])
        }
        if command=="begin" {
            guard transfer==nil, !decoding else { reply(error:"busy"); return }
            guard number==1, let size=integer(request["size"]), (1...ImageAsset.inputLimit).contains(size)
            else { reply(error:"size"); return }
            transfer=ImageTransfer(id:id,context:context,key:key,size:size,request:number)
            watchdog=Timer.scheduledTimer(withTimeInterval:2,repeats:true) { [weak self] _ in
                guard let self, let t=self.transfer, !t.finishing, self.uptime-t.updated>ImageTransfer.timeout else { return }
                self.clearTransfer()
            }
            reply(0); return
        }
        guard let job=transfer, job.context==context, job.key === key, job.id==id
        else { reply(error:"expired"); return }
        if command=="cancel" { clearTransfer(); reply(); return }
        guard !job.finishing, number==job.request+1 else { reply(error:"interrupted"); return }
        job.request=number; job.updated=uptime
        if command=="chunk" {
            guard let offset=integer(request["offset"]), let bytes=request["data"] as? String,
                  job.append(encoded:bytes,offset:offset) else {
                clearTransfer(); reply(error:"interrupted"); return
            }
            reply(job.bytes.count); return
        }
        guard command=="finish", job.bytes.count==job.size else {
            clearTransfer(); reply(error:"interrupted"); return
        }
        job.finishing=true; decoding=true
        let bytes=job.bytes
        job.bytes=Data()
        decoder.async { [weak self] in
            let prepared = Result {
                try autoreleasepool { () throws -> (ImageAsset,Data) in
                    let asset=try ImageAsset.prepare(bytes)
                    return (asset,try asset.encoded())
                }
            }
            DispatchQueue.main.async {
                guard let self else { return }
                self.decoding=false
                guard !self.ended, self.transfer === job, self.keys[context] === key else { return }
                self.clearTransfer()
                guard case .success(let (asset,encoded))=prepared else {
                    if case .failure(ImageKeyError.motionLimit)=prepared { reply(error:"motionLimit") }
                    else { reply(error:"decode") }
                    return
                }
                guard let id=try? self.library.save(encoded) else { reply(error:"storage"); return }
                key.id=id; key.image=asset; key.shownAt=self.uptime
                self.persist(context,key)
                self.present(context,key,force:true); self.schedule()
                reply(job.size,completed:true); self.status(context,key); self.preview(context,key)
            }
        }
    }
}

let arguments=CommandLine.arguments
func argument(_ name: String) -> String? {
    guard let i=arguments.firstIndex(of:name), arguments.indices.contains(i+1) else { return nil }
    return arguments[i+1]
}
guard let raw=argument("-port"), let port=UInt16(raw), port>0,
      let uuid=argument("-pluginUUID"), let event=argument("-registerEvent") else { exit(2) }
private let plugin=ImageKeyPlugin(port:port,uuid:uuid,event:event)
withExtendedLifetime(plugin) { RunLoop.main.run() }

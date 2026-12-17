import AppKit

private let action = "com.theandreyzakharov.fifine.spotify.track"

final class SpotifyPlugin: NSObject, URLSessionWebSocketDelegate {
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private let frames = FrameQueue()
    private lazy var motion = KeyMotion(frames,socket)
    private let uuid: String, register: String
    private var keys: [String:TrackKey] = [:]
    private let cover = CoverSlot()
    #if FIFINE_SPOTIFY_EQUALIZER_TEST
    // Compiled only into the disposable SDK test executable.
    private let fixture: (playback: Playback, cover: CGImage?)? = {
        guard let data = try? Data(contentsOf:DeckRuntime.home.appendingPathComponent("spotify-fixture.json"))
        else { return nil }
        let image = try? Data(contentsOf:DeckRuntime.home.appendingPathComponent("spotify-fixture-cover.png"))
        return (Playback.decode(data),image.flatMap(Artwork.thumbnail))
    }()
    #endif
    private var currentCover: CGImage? {
        #if FIFINE_SPOTIFY_EQUALIZER_TEST
        return fixture?.cover
        #else
        return cover.image
        #endif
    }
    private var playback = Playback(state:"disabled")
    private var timer: Timer?
    private var reading = false
    private var generation = 0

    init(port:UInt16, uuid:String, register:String) {
        self.uuid = uuid
        self.register = register
        super.init()
        session = URLSession(configuration:.ephemeral,delegate:self,delegateQueue:nil)
        socket = session.webSocketTask(with:URL(string:"ws://127.0.0.1:\(port)")!)
        socket.resume()
        receive()
    }

    func urlSession(_ session:URLSession, webSocketTask:URLSessionWebSocketTask, didOpenWithProtocol protocol:String?) {
        send(["event":register,"uuid":uuid])
    }

    private func send(_ event:[String:Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject:event),
              let text = String(data:data,encoding:.utf8) else { return }
        socket.send(.string(text)) { _ in }
    }

    private func receive() {
        socket.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let message):
                if case .string(let text) = message, let data = text.data(using:.utf8),
                   let json = try? JSONSerialization.jsonObject(with:data) as? [String:Any] {
                    DispatchQueue.main.async { self.handle(json) }
                }
                self.receive()
            case .failure: DispatchQueue.main.async { exit(0) }
            }
        }
    }

    private func status(_ context:String, _ payload:[String:Any]) {
        send(["event":"sendToPropertyInspector","action":action,"context":context,"payload":payload])
    }

    private func handle(_ message:[String:Any]) {
        guard let event = message["event"] as? String, let context = message["context"] as? String else { return }
        let payload = message["payload"] as? [String:Any] ?? [:]
        let settings = payload["settings"] as? [String:Any]
        switch event {
        case "willAppear":
            guard message["action"] as? String == action else { return }
            keys[context] = TrackKey(settings:settings ?? [:])
        case "willDisappear":
            keys.removeValue(forKey:context)
            motion.forget(context)
        case "didReceiveSettings":
            guard keys[context] != nil else { return }
            keys[context] = TrackKey(settings:settings ?? [:])
        case "sendToPlugin","keyUp":
            guard var key = keys[context] else { return }
            if payload["requestPreview"] as? Bool == true {
                if let data = key.render(playback,cover:currentCover)?.png(0) {
                    status(context,["keyPreview":"data:image/png;base64," + data.base64EncodedString()])
                }
                return
            }
            if event == "keyUp" {
                let i = TrackKey.modes.firstIndex(of:key.mode) ?? 0
                key.settings["layout"] = TrackKey.modes[(i+1)%TrackKey.modes.count]
            } else if let settings {
                key.settings.merge(settings) { _,new in new }
            }
            if settings != nil || event == "keyUp" {
                keys[context] = key
                send(["event":"setSettings","context":context,"payload":key.settings])
            }
            if key.enabled, payload["retry"] as? Bool == true || settings?["enabled"] as? Bool == true {
                playback = Playback(state:"loading")
                poll()
            }
        default: return
        }
        schedule()
        renderAll()
    }

    private func schedule() {
        #if FIFINE_SPOTIFY_EQUALIZER_TEST
        playback = fixture?.playback ?? Playback(state:"disabled")
        #else
        guard DeckRuntime.isolated == nil, keys.values.contains(where:\.enabled) else {
            generation += 1
            timer?.invalidate()
            timer = nil
            playback = Playback(state:"disabled")
            return
        }
        guard timer == nil else { return }
        playback = Playback(state:"loading")
        timer = Timer.scheduledTimer(withTimeInterval:4,repeats:true) { [weak self] _ in self?.poll() }
        timer?.tolerance = 0.35
        poll()
        #endif
    }

    private func poll() {
        guard !reading, timer != nil, playback.state != "denied" else { return }
        reading = true
        let cycle = generation
        DispatchQueue.global(qos:.utility).async {
            let next = Playback.read()
            DispatchQueue.main.async {
                self.reading = false
                guard self.generation == cycle, self.timer != nil else { return }
                self.playback = next
                self.renderAll()
            }
        }
    }

    private func renderAll() {
        #if !FIFINE_SPOTIFY_EQUALIZER_TEST
        let wantsArt = keys.values.contains { $0.mode != "text" && $0.visible(playback).hasTrack }
        cover.update(playback,wanted:wantsArt) { [weak self] in self?.renderAll() }
        #endif
        for (context,key) in keys {
            if let face = key.render(playback,cover:currentCover) { motion.show(face,on:context) }
            let visible = key.visible(playback)
            status(context,["status":visible.description,"statusCode":visible.state])
        }
    }
}

let args = ProcessInfo.processInfo.arguments
func argument(_ name: String) -> String? {
    guard let index = args.firstIndex(of:name), args.indices.contains(index+1) else { return nil }
    return args[index+1]
}
guard let raw = argument("-port"), let port = UInt16(raw), port > 0, let uuid = argument("-pluginUUID"),
      let event = argument("-registerEvent") else { exit(1) }
#if FIFINE_SPOTIFY_EQUALIZER_TEST
guard DeckRuntime.isolated != nil else { exit(1) }
#endif
let plugin = SpotifyPlugin(port:port,uuid:uuid,register:event)
withExtendedLifetime(plugin) { RunLoop.main.run() }

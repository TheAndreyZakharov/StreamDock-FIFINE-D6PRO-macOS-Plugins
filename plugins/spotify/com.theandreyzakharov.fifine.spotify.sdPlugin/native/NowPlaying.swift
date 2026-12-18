import AppKit
import ImageIO

struct Playback: Equatable {
    let state: String
    var id = ""
    var title = ""
    var artist = ""
    var artwork: URL?

    var hasTrack: Bool { state == "playing" || state == "paused" }

    var description: String {
        switch state {
        case "playing": return "Playing"
        case "paused","pausedHidden": return "Paused"
        case "disabled": return "Connect Spotify"
        case "denied": return "Access denied"
        case "closed": return "Open Spotify"
        case "stopped": return "Nothing playing"
        case "loading", "changed": return "Reading…"
        default: return "Unavailable"
        }
    }

    static func decode(_ data: Data) -> Playback {
        guard let fields = try? JSONDecoder().decode([String:String].self,from:data),
              let state = fields["state"] else { return Playback(state:"unavailable") }
        guard state == "playing" || state == "paused" else { return Playback(state:state) }
        func clean(_ key: String) -> String {
            String((fields[key] ?? "").split(whereSeparator:\.isWhitespace).joined(separator:" ").prefix(300))
        }
        let id = clean("id"), title = clean("title")
        guard !title.isEmpty, !id.isEmpty else { return Playback(state:"unavailable") }
        return Playback(state:state,id:id,title:title,artist:clean("artist"),
                        artwork:Artwork.allowed(fields["artwork"] ?? ""))
    }

    static func read() -> Playback {
        guard DeckRuntime.isolated == nil else { return Playback(state:"disabled") }
        guard !NSRunningApplication.runningApplications(withBundleIdentifier:"com.spotify.client").isEmpty
        else { return Playback(state:"closed") }
        guard let reply = SpotifyReply() else { return Playback(state:"unavailable") }
        let helper = URL(fileURLWithPath:CommandLine.arguments[0]).deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("helper/FIFINE Spotify Helper.app",isDirectory:true)
        let config = NSWorkspace.OpenConfiguration()
        config.activates = false
        config.addsToRecentItems = false
        config.createsNewApplicationInstance = true
        config.arguments = ["--reply-fifo",reply.url.path]
        // Direct subprocesses inherit the hardened host's Automation
        // responsibility. Launch the signed helper as its own app instead.
        let path = reply.url.path
        DispatchQueue.main.async {
            NSWorkspace.shared.openApplication(at:helper,configuration:config) { _, error in
                if error != nil { SpotifyReply.send(["state":"unavailable"],to:path) }
            }
        }
        // Leave time for the native permission prompt without blocking the host.
        return reply.receive(timeout:60).map(decode) ?? Playback(state:"unavailable")
    }
}

final class Artwork: NSObject, URLSessionTaskDelegate {
    static func allowed(_ raw: String) -> URL? {
        guard raw.count <= 2048, let url = URL(string:raw), url.scheme == "https",
              let host = url.host?.lowercased(),
              ["i.scdn.co","mosaic.scdn.co","image-cdn-ak.spotifycdn.com","image-cdn-fa.spotifycdn.com"].contains(host),
              url.port == nil, url.user == nil, url.password == nil else { return nil }
        return url
    }

    func urlSession(_ session:URLSession, task:URLSessionTask,
                    willPerformHTTPRedirection response:HTTPURLResponse, newRequest request:URLRequest,
                    completionHandler:@escaping (URLRequest?) -> Void) {
        completionHandler(nil)
    }

    static func thumbnail(_ data: Data) -> CGImage? {
        guard data.count <= 3_000_000,
              let source = CGImageSourceCreateWithData(data as CFData,nil), CGImageSourceGetCount(source) == 1,
              let props = CGImageSourceCopyPropertiesAtIndex(source,0,nil) as? [CFString:Any],
              let w = props[kCGImagePropertyPixelWidth] as? Int, let h = props[kCGImagePropertyPixelHeight] as? Int,
              (1...4096).contains(w), (1...4096).contains(h) else { return nil }
        let options: [CFString:Any] = [kCGImageSourceCreateThumbnailFromImageAlways:true,
            kCGImageSourceCreateThumbnailWithTransform:true,kCGImageSourceThumbnailMaxPixelSize:210]
        return CGImageSourceCreateThumbnailAtIndex(source,0,options as CFDictionary)
    }

    static func load(_ url:URL) async -> CGImage? {
        guard DeckRuntime.isolated == nil, allowed(url.absoluteString) == url else { return nil }
        let config = URLSessionConfiguration.ephemeral
        config.httpCookieStorage = nil
        config.urlCache = nil
        config.urlCredentialStorage = nil
        config.timeoutIntervalForResource = 8
        let session = URLSession(configuration:config,delegate:Artwork(),delegateQueue:nil)
        defer { session.invalidateAndCancel() }
        do {
            let (bytes, response) = try await session.bytes(from:url)
            guard (response as? HTTPURLResponse)?.statusCode == 200,
                  ["image/jpeg","image/png","image/webp"].contains(response.mimeType ?? ""),
                  response.expectedContentLength <= 3_000_000 else { return nil }
            var data = Data()
            for try await byte in bytes {
                guard !Task.isCancelled, data.count < 3_000_000 else { return nil }
                data.append(byte)
            }
            return thumbnail(data)
        } catch { return nil }
    }
}

// Only the artwork for the current track may appear, even if an older request
// finishes after cancellation. A failed request backs off without hiding text.
final class CoverSlot {
    private(set) var image: CGImage?
    private var target: URL?
    private var id = ""
    private var generation = 0
    private var task: Task<Void,Never>?
    private var retry = Date.distantPast

    func update(_ playback:Playback, wanted:Bool,
                loader:@escaping (URL) async -> CGImage? = Artwork.load,
                redraw:@escaping () -> Void) {
        let url = wanted ? playback.artwork : nil
        if id != playback.id || target != url {
            generation += 1
            task?.cancel()
            task = nil
            image = nil
            id = playback.id
            target = url
            retry = .distantPast
        }
        guard let url, image == nil, task == nil, Date() >= retry else { return }
        let revision = generation
        task = Task { @MainActor [weak self] in
            let cover = await loader(url)
            guard let self, revision == self.generation else { return }
            self.task = nil
            self.image = cover
            self.retry = Date().addingTimeInterval(45)
            redraw()
        }
    }
}

struct TrackKey {
    var settings: [String:Any]
    static let modes = ["combined","cover","text"]
    var mode: String {
        let saved = settings["layout"] as? String ?? "combined"
        return Self.modes.contains(saved) ? saved : "combined"
    }
    var enabled: Bool { settings["enabled"] as? Bool == true }
    var equalizer: Bool { settings["animateEqualizer"] as? Bool != false }

    func wantsArtwork(_ playback: Playback) -> Bool {
        KeyStyle(settings).showDecoration && mode != "text" && visible(playback).hasTrack
    }

    func visible(_ playback:Playback) -> Playback {
        guard enabled else { return Playback(state:"disabled") }
        if playback.state == "paused", settings["hidePaused"] as? Bool == true { return Playback(state:"pausedHidden") }
        return playback
    }

    private static let statusDetails = ["denied":"MACOS AUTOMATION", "disabled":"OPEN SETTINGS",
                                        "closed":"DESKTOP PLAYER", "unavailable":"RETRY IN SETTINGS"]

    func render(_ playback: Playback, cover: CGImage?) -> KeyFace? {
        let style = KeyStyle(settings)
        let track = visible(playback)
        guard let canvas = CGContext(data:nil,width:126,height:126,bitsPerComponent:8,bytesPerRow:0,
                                    space:CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        canvas.setFillColor(style.background.cgColor)
        canvas.fill(CGRect(x:0,y:0,width:126,height:126))
        style.label(canvas,"Spotify",y:110,size:11,color:.white)
        let expanded = !style.showTitle
        if !style.showDecoration {
            // The layout and equalizer choices are still saved. A plain face
            // uses the album-art area for metadata, never an empty cover tile.
            if track.hasTrack {
                style.label(canvas, track.title, y: expanded ? 67 : 60, size: expanded ? 26 : 23,
                            color: .white, minimum: 14)
                style.label(canvas, track.artist, y: expanded ? 41 : 35, size: expanded ? 17 : 16,
                            color: .white, minimum: 11)
                style.label(canvas, track.description.uppercased(), y: 14, size: 10, color: .white)
            } else {
                style.label(canvas, track.description, y: expanded ? 61 : 52, size: expanded ? 22 : 20,
                            color: .white, minimum: 13)
                let detail = Self.statusDetails[track.state] ?? ""
                style.label(canvas, detail, y: expanded ? 30 : 24, size: 11, color: .white)
            }
            guard let base = canvas.makeImage() else { return nil }
            return KeyFace(base: base, family: .spotify, action: "text", style: style, drawsGlyph: false)
        }
        var layout = track.hasTrack || track.state == "pausedHidden" ? "text" : "idle"
        if !track.hasTrack {
            style.label(canvas,track.state == "pausedHidden" ? "Paused" : track.description,
                        y:expanded ? 35 : 34,size:expanded ? 20 : 15,color:.white)
            let detail = Self.statusDetails[track.state] ?? ""
            style.label(canvas,detail,y:expanded ? 10 : 12,size:expanded ? 12 : 10,color:.white)
        } else {
            if let cover, mode != "text" {
                layout = mode
                // With the title hidden, center the large cover. Keep side
                // gutters for optional level bars; without them it can fill
                // all 126 px at its original aspect ratio.
                let full = mode == "cover"
                let side: CGFloat = expanded ? (full ? (equalizer ? 104 : 126) : 78) : (full ? 98 : 66)
                let center: CGFloat = expanded ? (full ? 63 : 78) : (full ? 55 : 73)
                let fit = side / CGFloat(max(cover.width,cover.height))
                let w = CGFloat(cover.width)*fit, h = CGFloat(cover.height)*fit
                let rect = CGRect(x:63-w/2,y:center-h/2,width:w,height:h)
                canvas.saveGState()
                if !(expanded && full && !equalizer) {
                    canvas.addPath(CGPath(roundedRect:rect,cornerWidth:4,cornerHeight:4,transform:nil))
                    canvas.clip()
                }
                canvas.interpolationQuality = .high
                canvas.draw(cover,in:rect)
                canvas.restoreGState()
            }
            // Keep long titles at a readable size and ellipsize at a grapheme
            // boundary rather than shrinking an entire track name to seven pixels.
            if layout != "cover" {
                let compact = layout == "combined"
                style.label(canvas,track.title,y:expanded ? (compact ? 22 : 38) : (compact ? 24 : 37),
                            size:expanded ? (compact ? 16 : 22) : (compact ? 14 : 18),
                            color:.white,minimum:expanded ? 14 : 12)
                style.label(canvas,track.artist,y:expanded ? (compact ? 6 : 13) : (compact ? 7 : 12),
                            size:expanded ? (compact ? 13 : 16) : (compact ? 12 : 14),
                            color:.white,minimum:expanded ? 11 : 10)
            }
        }
        guard let base = canvas.makeImage() else { return nil }
        // Move the live indicator with the art/text, not over the art.
        let glyphTransform: CGAffineTransform
        if !expanded { glyphTransform = .identity }
        else if layout == "combined" { glyphTransform = CGAffineTransform(a:1.07,b:0,c:0,d:1,tx:0,ty:5) }
        else if layout == "cover" { glyphTransform = CGAffineTransform(translationX:0,y:8) }
        else { glyphTransform = CGAffineTransform(a:1.17,b:0,c:0,d:1.17,tx:0,ty:5) }
        // On the cover layouts, the bars are the entire animated overlay.
        // Text and idle still have their own ring or record; keep those.
        return KeyFace(base:base,family:.spotify,action:layout,style:style,
                       paused:track.state == "paused" || track.state == "pausedHidden",
                       drawsGlyph:equalizer || layout == "text" || layout == "idle",
                       glyphTransform:glyphTransform,drawsEqualizer:equalizer)
    }
}

import AppKit
import CoreText
import CryptoKit
import Foundation
import ImageIO

struct CanvasConfig: Codable {
    var mediaName: String = ""
    var fit: String = "fill"
    var zoom: Double = 1
    var offsetX: Double = 0
    var offsetY: Double = 0
    var gap: Int = 0
    var speed: Double = 1
    var playing: Bool = true
    var playlist: [String]?
    var slideshow: Double?
    var fps: Int?
    var press: String?
}

final class CanvasAsset {
    let source: CGImageSource
    let delays: [Double]
    let duration: Double
    let frameCount: Int
    let width: Int
    let height: Int
    private var cachedIndex = -1
    private var cachedImage: CGImage?

    init?(url: URL) {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              (1...1000).contains(CGImageSourceGetCount(source)),
              let info = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any],
              let w = info[kCGImagePropertyPixelWidth as String] as? Int,
              let h = info[kCGImagePropertyPixelHeight as String] as? Int,
              (1...8192).contains(w), (1...8192).contains(h), w*h <= 32_000_000,
              let first = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
        self.source = source
        frameCount = min(CGImageSourceGetCount(source), 1000)
        width = first.width
        height = first.height
        guard width > 0, height > 0, width <= 8192, height <= 8192 else { return nil }
        var values: [Double] = []
        for index in 0..<frameCount {
            let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [String: Any]
            let gif = properties?[kCGImagePropertyGIFDictionary as String] as? [String: Any]
            let delay = (gif?[kCGImagePropertyGIFUnclampedDelayTime as String] as? NSNumber)?.doubleValue
                ?? (gif?[kCGImagePropertyGIFDelayTime as String] as? NSNumber)?.doubleValue ?? 0.1
            values.append(max(0.05, min(delay, 10)))
        }
        delays = values
        duration = values.reduce(0, +)
        cachedIndex = 0
        cachedImage = first
    }

    func image(elapsed: Double, speed: Double, playing: Bool) -> CGImage? {
        guard frameCount > 1, playing else { return cachedImage ?? CGImageSourceCreateImageAtIndex(source, 0, nil) }
        let chosen = index(elapsed: elapsed, speed: speed)
        if chosen != cachedIndex {
            cachedImage = CGImageSourceCreateImageAtIndex(source, chosen, nil)
            cachedIndex = chosen
        }
        return cachedImage
    }

    func index(elapsed: Double, speed: Double) -> Int {
        guard frameCount > 1 else { return 0 }
        let position = (max(0, elapsed) * max(0.1, speed)).truncatingRemainder(dividingBy: duration)
        var accumulated = 0.0
        for (index, delay) in delays.enumerated() {
            accumulated += delay
            if position < accumulated { return index }
        }
        return frameCount - 1
    }

    func reset() {
        cachedIndex = 0
        cachedImage = CGImageSourceCreateImageAtIndex(source, 0, nil)
    }
}

final class CanvasGroup {
    let id: String
    let directory: URL
    var config: CanvasConfig
    var asset: CanvasAsset?
    var video: CanvasVideo?
    var contexts: [String: (column: Int, row: Int)] = [:]
    var started = Date()
    var frozenElapsed = 0.0
    var lastFrameID = 0

    init(id: String, root: URL) {
        self.id = id
        let digest = SHA256.hash(data: Data(id.utf8)).map { String(format: "%02x", $0) }.joined()
        directory = root.appendingPathComponent(digest, isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let settingsURL = directory.appendingPathComponent("canvas.json")
        if let data = try? Data(contentsOf: settingsURL),
           let saved = try? JSONDecoder().decode(CanvasConfig.self, from: data) { config = saved }
        else { config = CanvasConfig() }
        let names = config.playlist ?? [config.mediaName]
        config.playlist = Array(names.filter { mediaURL($0) != nil }.prefix(32))
        if !playlist.contains(config.mediaName) { config.mediaName = playlist.first ?? "" }
        if !config.mediaName.isEmpty { loadCurrent() }
    }

    var playlist: [String] { config.playlist ?? [] }
    var elapsed: TimeInterval { frozenElapsed + (config.playing ? Date().timeIntervalSince(started) : 0) }
    var lastTick: TimeInterval = 0

    // Only plugin-owned files, never arbitrary paths from a modified canvas.json.
    private func mediaURL(_ name: String) -> URL? {
        let parts = name.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 2, parts[0] == "media" || UUID(uuidString: String(parts[0])) != nil,
              ["jpg","jpeg","gif","png","heic","heif","tiff","tif","webp","mp4","mov","m4v"].contains(String(parts[1])) else { return nil }
        let url = directory.appendingPathComponent(name)
        guard let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
              attrs[.type] as? FileAttributeType == .typeRegular else { return nil }
        return url
    }

    private func loadCurrent() {
        video = nil
        asset = nil
        guard let file = mediaURL(config.mediaName) else { return }
        if ["mp4","mov","m4v"].contains(file.pathExtension) { video = CanvasVideo(url: file) }
        else { asset = CanvasAsset(url: file) }
        restart()
    }

    func advance(_ step: Int = 1) {
        guard let index = playlist.firstIndex(of: config.mediaName), playlist.count > 1 else { return }
        config.mediaName = playlist[(index + (step < 0 ? -1 : 1) + playlist.count) % playlist.count]
        loadCurrent()
        save()
    }

    func removeCurrent() throws {
        let old = config.mediaName
        guard !old.isEmpty else { return }
        if let file = mediaURL(old) { try FileManager.default.removeItem(at: file) }
        config.playlist = playlist.filter { $0 != old }
        config.mediaName = playlist.first ?? ""
        loadCurrent()
        save()
    }

    func save() {
        if let data = try? JSONEncoder().encode(config) {
            try? data.write(to: directory.appendingPathComponent("canvas.json"), options: .atomic)
        }
    }

    func importFile(_ source: URL, append: Bool = false) throws {
        let attributes = try FileManager.default.attributesOfItem(atPath: source.path)
        let bytes = (attributes[.size] as? NSNumber)?.int64Value ?? 0
        let ext = source.pathExtension.lowercased()
        let isVideo = ["mp4", "mov", "m4v"].contains(ext)
        guard attributes[.type] as? FileAttributeType == .typeRegular, (!append || playlist.count < 32),
              bytes > 0, bytes <= (isVideo ? 500_000_000 : 50_000_000) else {
            throw NSError(domain: "Canvas", code: 1)
        }
        guard isVideo || ["png", "jpg", "jpeg", "gif", "tif", "tiff", "heic", "heif", "webp"].contains(ext) else {
            throw NSError(domain: "Canvas", code: 2)
        }
        let candidate = "media.\(ext)"
        let targetName = FileManager.default.fileExists(atPath: directory.appendingPathComponent(candidate).path)
            ? UUID().uuidString + "." + ext : candidate
        let target = directory.appendingPathComponent(targetName)
        try FileManager.default.copyItem(at: source, to: target)
        let newVideo = isVideo ? CanvasVideo(url: target) : nil
        let newAsset = isVideo ? nil : CanvasAsset(url: target)
        guard newVideo != nil || newAsset != nil else {
            try? FileManager.default.removeItem(at: target)
            throw NSError(domain: "Canvas", code: 3)
        }
        if append && !playlist.isEmpty {
            config.playlist = playlist + [targetName]
        } else {
            let previous = mediaURL(config.mediaName)
            let rest = playlist.filter { $0 != config.mediaName }
            config.playlist = [targetName] + rest
            config.mediaName = targetName
            asset = newAsset
            video = newVideo
            started = Date()
            frozenElapsed = 0
            if let previous { try? FileManager.default.removeItem(at: previous) }
        }
        save()
    }

    func setPlaying(_ value: Bool) {
        if value == config.playing { return }
        if value { started = Date() }
        else { frozenElapsed += Date().timeIntervalSince(started) }
        config.playing = value
        save()
    }

    func restart() {
        started = Date()
        frozenElapsed = 0
        asset?.reset()
        video?.reset()
    }

    // Two 100 ms GIF frames would alias to one frame at a 200 ms sampling
    // interval. Stretch only loops too short to display at least two samples.
    private var playbackSpeed: Double {
        guard let asset, asset.frameCount > 1 else { return config.speed }
        return min(config.speed, asset.duration * Double(max(1, min(5,config.fps ?? 5))) / 2)
    }

    func frame() -> CGImage? {
        let gap = max(0, min(24, config.gap))
        let width = 630 + 4 * gap
        let height = 378 + 2 * gap
        guard let context = CGContext(data: nil, width: width, height: height,
                                      bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.setFillColor(NSColor.black.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let elapsed = frozenElapsed + (config.playing ? Date().timeIntervalSince(started) : 0)
        let mediaImage = asset?.image(elapsed: elapsed, speed: playbackSpeed, playing: config.playing)
            ?? video?.cachedImage
        if let image = mediaImage {
                let sx = Double(width) / Double(image.width)
                let sy = Double(height) / Double(image.height)
                let base = config.fit == "fit" ? min(sx, sy) : max(sx, sy)
                let drawWidth = Double(image.width) * (config.fit == "stretch" ? sx : base * config.zoom)
                let drawHeight = Double(image.height) * (config.fit == "stretch" ? sy : base * config.zoom)
                let x = (Double(width) - drawWidth) * (0.5 + max(-1, min(1, config.offsetX)) * 0.5)
                let y = (Double(height) - drawHeight) * (0.5 + max(-1, min(1, config.offsetY)) * 0.5)
                context.interpolationQuality = .high
                context.draw(image, in: CGRect(x: x, y: y, width: drawWidth, height: drawHeight))
        } else {
            context.setStrokeColor(NSColor(calibratedRed: 0.20, green: 0.46, blue: 0.57, alpha: 1).cgColor)
            context.setLineWidth(2)
            context.move(to: CGPoint(x: 0, y: 0))
            context.addLine(to: CGPoint(x: width, y: height))
            context.move(to: CGPoint(x: width, y: 0))
            context.addLine(to: CGPoint(x: 0, y: height))
            context.strokePath()
            for row in 0..<3 { for column in 0..<5 {
                let number = row * 5 + column + 1
                let text = String(format: "%02d", number)
                let line = CTLineCreateWithAttributedString(NSAttributedString(string: text,
                    attributes: [.font: NSFont.systemFont(ofSize: 36, weight: .bold),
                                 .foregroundColor: NSColor.white]))
                context.textPosition = CGPoint(x: column * (126 + gap) + 40,
                                               y: height - row * (126 + gap) - 74)
                CTLineDraw(line, context)
            } }
        }
        lastFrameID += 1
        return context.makeImage()
    }

    func currentIndex() -> Int {
        let elapsed = frozenElapsed + (config.playing ? Date().timeIntervalSince(started) : 0)
        if let asset { return asset.index(elapsed: elapsed, speed: playbackSpeed) }
        if let video { return video.index(elapsed: elapsed, speed: config.speed) }
        return 0
    }

    func requestVideoFrame(completed: @escaping () -> Void) {
        guard let video, config.playing else { return }
        let index = currentIndex()
        video.request(index: index) { [weak self] in
            guard let self, self.video === video, self.config.playing else { return }
            completed()
        }
    }

    func tile(_ full: CGImage, column: Int, row: Int) -> Data? {
        let gap = max(0, min(24, config.gap))
        let rectangle = CGRect(x: column * (126 + gap), y: row * (126 + gap), width: 126, height: 126)
        guard let cropped = full.cropping(to: rectangle) else { return nil }
        return NSBitmapImageRep(cgImage: cropped).representation(using: .png, properties: [:])
    }

    func preview(_ full: CGImage) -> String? {
        guard let data = NSBitmapImageRep(cgImage: full).representation(using: .png, properties: [:]) else { return nil }
        return "data:image/png;base64,\(data.base64EncodedString())"
    }
}

import AppKit
import CoreText
import CryptoKit
import Foundation
import ImageIO

struct CanvasConfig: Codable {
    var mediaName: String = ""
    var mediaDisplayNames: [String:String]?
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
    var waitForAll: Bool?
    static let rates = [1, 2, 5, 10, 15, 24, 30, 60]
    var frameCap: Int { Self.rates.contains(fps ?? 5) ? fps ?? 5 : 5 }
}

// Both times are anchored once per transition. Changing speed, membership or
// pause state never reinterprets the already-played part of the timeline.
struct CanvasClock {
    private var anchor = 0.0, played = 0.0, source = 0.0, speed = 1.0
    private(set) var running = false
    func sample(_ now: Double) -> (played: Double, source: Double) {
        let dt = running ? max(0, now - anchor) : 0
        return (played + dt, source + dt * speed)
    }
    mutating func set(running: Bool, speed: Double, at now: Double) {
        guard self.running != running || self.speed != speed else { return }
        (played, source) = sample(now)
        anchor = now; self.speed = speed; self.running = running
    }
    mutating func restart(at now: Double) { anchor = now; played = 0; source = 0 }
}


final class CanvasAsset {
    let source: CGImageSource
    let delays: [Double]
    let duration: Double
    let frameCount: Int
    let width: Int
    let height: Int
    private let ends: [Double]
    private var cachedIndex = 0
    private var cachedImage: CGImage

    init?(url: URL) {
        guard let size = try? url.resourceValues(forKeys:[.fileSizeKey]).fileSize,
              (1...50_000_000).contains(size),
              let source = CGImageSourceCreateWithURL(url as CFURL,
                  [kCGImageSourceShouldCache:false] as CFDictionary),
              (1...1000).contains(CGImageSourceGetCount(source)) else { return nil }
        let count = CGImageSourceGetCount(source)
        var values = [Double](), ends = [Double](), totalPixels = 0, sum = 0.0
        var firstW = 0, firstH = 0
        // Inspect every frame before decoding pixels; multi-page TIFF frames
        // can be different sizes. Bound aggregate work for random frame seeks.
        for index in 0..<count {
            guard let info = CGImageSourceCopyPropertiesAtIndex(source,index,nil) as? [String:Any],
                  let w = info[kCGImagePropertyPixelWidth as String] as? Int,
                  let h = info[kCGImagePropertyPixelHeight as String] as? Int,
                  (1...8192).contains(w), (1...8192).contains(h), w*h <= 32_000_000 else { return nil }
            totalPixels += w*h
            guard totalPixels <= 512_000_000 else { return nil }
            if index == 0 { firstW = w; firstH = h }
            let gif = info[kCGImagePropertyGIFDictionary as String] as? [String:Any]
            let raw = (gif?[kCGImagePropertyGIFUnclampedDelayTime as String] as? NSNumber)?.doubleValue
                ?? (gif?[kCGImagePropertyGIFDelayTime as String] as? NSNumber)?.doubleValue ?? 0.1
            // GIF delays are centiseconds. Zero has no authored duration.
            let delay = raw.isFinite && raw > 0 ? max(0.01,raw) : 0.1
            values.append(delay); sum += delay; ends.append(sum)
        }
        guard let first = Self.decode(source, 0) else { return nil }
        self.source = source; frameCount = count; width = firstW; height = firstH
        delays = values; self.ends = ends; duration = sum; cachedImage = first
    }

    private static func decode(_ source: CGImageSource, _ index: Int) -> CGImage? {
        CGImageSourceCreateThumbnailAtIndex(source,index,[
            kCGImageSourceCreateThumbnailFromImageAlways:true,
            kCGImageSourceThumbnailMaxPixelSize:1536,
            kCGImageSourceCreateThumbnailWithTransform:true,
            kCGImageSourceShouldCacheImmediately:true
        ] as CFDictionary)
    }

    // Used on one serial preparation worker. The inspector never asks the
    // decoder to generate its own, potentially different, frame.
    func image(at index: Int) -> CGImage? {
        guard (0..<frameCount).contains(index) else { return nil }
        if index != cachedIndex {
            guard let image = Self.decode(source,index) else { return nil }
            cachedImage = image; cachedIndex = index
        }
        return cachedImage
    }

    func samplingPeriod(cap: Int, speed: Double) -> Double {
        let base=1/Double(cap)
        let ratio=base*speed/duration
        // If every target lands on the same point of a short loop, sample a
        // little LESS often. The source's timestamps/speed are never retimed.
        guard frameCount>1, ratio>=0.99, abs(ratio-ratio.rounded())<0.02 else { return base }
        return base + duration/Double(frameCount)/speed
    }

    func index(elapsed: Double, speed: Double = 1) -> Int {
        guard frameCount > 1 else { return 0 }
        let position = (max(0, elapsed)*speed).truncatingRemainder(dividingBy:duration)
        var lo = 0, hi = ends.count
        while lo < hi {
            let mid = (lo+hi)/2
            if position < ends[mid] { hi = mid } else { lo = mid+1 }
        }
        return min(lo,frameCount-1)
    }
}

final class CanvasGroup {
    let id: String
    let directory: URL
    var config: CanvasConfig
    var asset: CanvasAsset?
    var video: CanvasVideo?
    var contexts: [String: (column: Int, row: Int)] = [:]
    var unpositioned = Set<String>()
    var clock = CanvasClock()
    var nextTick = 0.0
    var retryAt: Double?
    var ticket = 0
    var revision = 0
    var offered: Int?
    var published: CGImage?
    var previewPNG: String?
    var sentGroups = 0, droppedGroups = 0
    var lastSendSpan = 0.0, presentedSourceSeconds = 0.0
    var ready: Bool {
        contexts.count == 15 && unpositioned.isEmpty &&
            Set(contexts.values.map { $0.row*5 + $0.column }).count == 15
    }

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
        config.mediaDisplayNames?.removeValue(forKey:old)
        config.mediaName = playlist.first ?? ""
        loadCurrent()
        save()
    }

    func save() {
        if let data = try? JSONEncoder().encode(config) {
            try? data.write(to: directory.appendingPathComponent("canvas.json"), options: .atomic)
        }
    }

    func importFile(_ source: URL, append: Bool = false, staged: Bool = false) throws {
        let attributes = try FileManager.default.attributesOfItem(atPath: source.path)
        let bytes = (attributes[.size] as? NSNumber)?.int64Value ?? 0
        let ext = source.pathExtension.lowercased()
        let isVideo = MediaImport.videos.contains(ext)
        guard attributes[.type] as? FileAttributeType == .typeRegular, (!append || playlist.count < 32),
              bytes > 0, bytes <= Int64(MediaImport.sizeLimit(ext)) else {
            throw NSError(domain: "Canvas", code: 1)
        }
        guard isVideo || MediaImport.images.contains(ext) else {
            throw NSError(domain: "Canvas", code: 2)
        }
        let candidate = "media.\(ext)"
        let targetName = FileManager.default.fileExists(atPath: directory.appendingPathComponent(candidate).path)
            ? UUID().uuidString + "." + ext : candidate
        let target = directory.appendingPathComponent(targetName)
        if staged { try FileManager.default.moveItem(at:source,to:target) }
        else { try FileManager.default.copyItem(at:source,to:target) }
        let newVideo = isVideo ? CanvasVideo(url: target) : nil
        let newAsset = isVideo ? nil : CanvasAsset(url: target)
        guard newVideo != nil || newAsset != nil else {
            try? FileManager.default.removeItem(at: target)
            throw NSError(domain: "Canvas", code: 3)
        }
        var next = config
        var displayNames = next.mediaDisplayNames ?? [:]
        displayNames[targetName] = source.lastPathComponent
        let replacing = !append || playlist.isEmpty
        let previous = replacing ? mediaURL(config.mediaName) : nil
        if replacing {
            displayNames.removeValue(forKey:config.mediaName)
            next.playlist = [targetName] + playlist.filter { $0 != config.mediaName }
            next.mediaName = targetName
        } else {
            next.playlist = playlist + [targetName]
        }
        next.mediaDisplayNames = displayNames
        do {
            // Commit the new library index before swapping out the old item.
            try JSONEncoder().encode(next).write(to:directory.appendingPathComponent("canvas.json"),options:.atomic)
        } catch {
            try? FileManager.default.removeItem(at:target)
            throw error
        }
        config = next
        if replacing {
            asset = newAsset
            video = newVideo
            restart()
            if let previous { try? FileManager.default.removeItem(at:previous) }
        }
    }

    func setPlaying(_ value: Bool) {
        if config.playing != value { config.playing = value; save() }
    }

    func restart(at now: Double = ProcessInfo.processInfo.systemUptime) {
        clock.restart(at:now); video?.reset(); offered = nil; nextTick = 0
    }

    // Pure geometry, with a captured configuration and source image. The
    // encoder can finish off the main thread without consulting a moving clock.
    static func frame(config: CanvasConfig, image mediaImage: CGImage?) -> CGImage? {
        let gap = max(0, min(24, config.gap))
        let width = 630 + 4 * gap
        let height = 378 + 2 * gap
        guard let context = CGContext(data: nil, width: width, height: height,
                                      bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.setFillColor(NSColor.black.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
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
        return context.makeImage()
    }

    static func tile(_ full: CGImage, column: Int, row: Int, gap: Int) -> Data? {
        let gap = max(0,min(24,gap))
        let rectangle = CGRect(x: column * (126 + gap), y: row * (126 + gap), width: 126, height: 126)
        guard let cropped = full.cropping(to: rectangle) else { return nil }
        return NSBitmapImageRep(cgImage: cropped).representation(using: .png, properties: [:])
    }

    func preview(_ full: CGImage) -> String? {
        guard let data = NSBitmapImageRep(cgImage: full).representation(using: .png, properties: [:]) else { return nil }
        return "data:image/png;base64,\(data.base64EncodedString())"
    }
}

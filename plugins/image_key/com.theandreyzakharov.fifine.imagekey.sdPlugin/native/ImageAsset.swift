import AppKit
import CryptoKit
import Foundation
import ImageIO

enum Placement: String {
    case fill, fit
}

enum ImageKeyError: Error { case unsupported, motionLimit, storage }

/// The local library contains only LCD-sized PNGs, never uploaded originals,
/// filenames or metadata. Two copies allow instant Fit/Fill changes.
struct ImageAsset: Codable {
    static let edge = 126
    static let inputLimit = 24 * 1024 * 1024
    static let sourceFrameLimit = 2_048
    static let frameLimit = 192
    static let sourcePixelBudget = 512_000_000
    static let renderPixelBudget = 192_000_000
    static let frameByteBudget = 8 * 1024 * 1024
    static let fileLimit = 9 * 1024 * 1024
    static let loopLimit = 600.0
    static let types: Set<String> = ["public.png","public.jpeg","public.tiff","com.compuserve.gif",
        "public.heic","public.heif","org.webmproject.webp","com.microsoft.bmp","public.avif","org.aomedia.avif"]

    let version: Int
    let frames: [Frame]
    let limited: Bool
    let sampled: Bool?

    struct Frame: Codable {
        let fill: Data
        let fit: Data?
        let delay: Double

        func png(_ placement: Placement) -> Data { placement == .fit ? (fit ?? fill) : fill }
        var byteCount: Int { fill.count + (fit?.count ?? 0) }
    }

    var animated: Bool { frames.count > 1 }
    var duration: Double { frames.reduce(0) { $0 + $1.delay } }

    func index(at elapsed: Double) -> Int {
        guard animated, elapsed.isFinite else { return 0 }
        var phase = max(elapsed, 0).truncatingRemainder(dividingBy: duration)
        for (i, frame) in frames.enumerated() {
            if phase < frame.delay { return i }
            phase -= frame.delay
        }
        return frames.count - 1
    }

    static func raster(_ image: CGImage?, _ placement: Placement = .fill) -> Data? {
        let n = CGFloat(edge)
        guard let context = CGContext(data:nil,width:edge,height:edge,bitsPerComponent:8,bytesPerRow:0,
                                      space:CGColorSpace(name:CGColorSpace.sRGB)!,
                                      bitmapInfo:CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
        context.setFillColor(NSColor.black.cgColor)
        context.fill(CGRect(x:0,y:0,width:n,height:n))
        if let image {
            let w = CGFloat(image.width), h = CGFloat(image.height)
            let scale = placement == .fit ? min(n/w,n/h) : max(n/w,n/h)
            let size = CGSize(width:w*scale,height:h*scale)
            context.interpolationQuality = .high
            context.draw(image,in:CGRect(x:(n-size.width)/2,y:(n-size.height)/2,width:size.width,height:size.height))
        }
        return context.makeImage().flatMap { NSBitmapImageRep(cgImage:$0).representation(using:.png,properties:[:]) }
    }

    static let black = raster(nil)!

    private struct AnimationProperties {
        let dictionary, unclamped, clamped: CFString
        static let gif = Self(dictionary:kCGImagePropertyGIFDictionary,
                             unclamped:kCGImagePropertyGIFUnclampedDelayTime,clamped:kCGImagePropertyGIFDelayTime)
        static let apng = Self(dictionary:kCGImagePropertyPNGDictionary,
                              unclamped:kCGImagePropertyAPNGUnclampedDelayTime,clamped:kCGImagePropertyAPNGDelayTime)
        static let webp = Self(dictionary:kCGImagePropertyWebPDictionary,
                              unclamped:kCGImagePropertyWebPUnclampedDelayTime,clamped:kCGImagePropertyWebPDelayTime)
        static func forType(_ type: String) -> Self? {
            switch type {
            case "com.compuserve.gif": return .gif
            case "public.png": return .apng
            case "org.webmproject.webp": return .webp
            default: return nil
            }
        }
    }

    static func prepare(_ data: Data) throws -> ImageAsset {
        guard (1...inputLimit).contains(data.count),
              let source = CGImageSourceCreateWithData(data as CFData, [kCGImageSourceShouldCache:false] as CFDictionary),
              let type = CGImageSourceGetType(source) as String?, types.contains(type),
              CGImageSourceGetStatus(source) == .statusComplete
        else { throw ImageKeyError.unsupported }
        let count = CGImageSourceGetCount(source)
        guard count > 0 else { throw ImageKeyError.unsupported }
        let kind = AnimationProperties.forType(type)
        let isAnimated = kind != nil && count > 1
        let readCount = isAnimated ? count : 1
        guard readCount <= sourceFrameLimit else { throw ImageKeyError.motionLimit }
        var delays: [Double] = [], sourcePixels = 0, largest = 0
        for i in 0..<readCount {
            guard let props = properties(source,i,kind) else { throw ImageKeyError.unsupported }
            sourcePixels += props.pixels
            guard sourcePixels <= sourcePixelBudget else { throw ImageKeyError.motionLimit }
            largest = max(largest,props.pixels)
            delays.append(props.delay)
        }
        let duration = delays.reduce(0,+)
        guard duration <= loopLimit else { throw ImageKeyError.motionLimit }
        // Select across the whole authored timeline instead of displaying
        // only frame zero when an everyday GIF exceeds the cache budget.
        let countBySize = renderPixelBudget / max(1,largest)
        let countByCadence = max(2,Int(ceil(duration*20)))
        let limit = min(frameLimit,countBySize,countByCadence)
        let selected = selection(delays,limit:limit)
        let options: [CFString:Any] = [kCGImageSourceCreateThumbnailFromImageAlways:true,
          kCGImageSourceCreateThumbnailWithTransform:true,kCGImageSourceShouldCacheImmediately:true,
          kCGImageSourceThumbnailMaxPixelSize:isAnimated ? 512 : 2048]
        var result: [Frame] = []
        for (i, delay) in selected {
            let frame: Frame? = autoreleasepool {
                guard let image = CGImageSourceCreateThumbnailAtIndex(source,i,options as CFDictionary),
                      let fill = raster(image,.fill) else { return nil }
                // A square image produces exactly the same pixels for both modes.
                if image.width == image.height { return Frame(fill:fill,fit:nil,delay:delay) }
                guard let fit = raster(image,.fit) else { return nil }
                return Frame(fill:fill,fit:fit == fill ? nil : fit,delay:delay)
            }
            guard let frame, isTile(frame.fill), frame.fit.map(isTile) ?? true else { throw ImageKeyError.unsupported }
            result.append(frame)
        }
        var total = result.reduce(0) { $0 + $1.byteCount }
        while total > frameByteBudget {
            guard result.count > 2 else { throw ImageKeyError.motionLimit }
            let smaller = max(2,min(result.count-1,result.count*frameByteBudget/total))
            let previous = result
            result = selection(previous.map(\.delay),limit:smaller).map { index, delay in
                Frame(fill:previous[index].fill,fit:previous[index].fit,delay:delay)
            }
            total = result.reduce(0) { $0 + $1.byteCount }
        }
        return ImageAsset(version:2,frames:result,limited:!isAnimated && count>1,
                          sampled:isAnimated && result.count < count)
    }

    // Pick time-stratified samples. Merge skipped durations into the last
    // selected frame; the loop length and order never change. Modest,
    // deterministic jitter avoids repeatedly choosing just one phase of
    // alternating equal-duration frames when reducing a long clip.
    private static func selection(_ delays: [Double],limit: Int) -> [(Int,Double)] {
        guard delays.count > limit else { return Array(delays.enumerated()) }
        var starts = [0.0]
        for delay in delays { starts.append(starts.last! + delay) }
        let duration = starts.last!, spacing = duration / Double(limit)
        var indices = [0], source = 0
        for slot in 1..<limit {
            let phase = Double((slot*7)%11-5)*0.045
            let target = (Double(slot)+phase)*spacing
            while source < delays.count-1 && starts[source+1] <= target { source += 1 }
            if indices.last != source { indices.append(source) }
        }
        if indices.count == 1 { indices.append(1) }
        return indices.enumerated().map { position, index in
            let next = position+1 < indices.count ? indices[position+1] : delays.count
            return (index,starts[next]-starts[index])
        }
    }

    private static func properties(_ source: CGImageSource,_ index: Int,_ kind: AnimationProperties?) -> (pixels: Int, delay: Double)? {
        guard let props = CGImageSourceCopyPropertiesAtIndex(source,index,nil) as? [CFString:Any],
              let w = props[kCGImagePropertyPixelWidth] as? Int, let h = props[kCGImagePropertyPixelHeight] as? Int,
              (1...8192).contains(w), (1...8192).contains(h), w*h <= 32_000_000 else { return nil }
        let timeline = kind.flatMap { props[$0.dictionary] as? [CFString:Any] }
        let raw = kind.flatMap { keys in
            (timeline?[keys.unclamped] as? NSNumber)?.doubleValue ?? (timeline?[keys.clamped] as? NSNumber)?.doubleValue
        } ?? 0.1
        return (w*h,raw.isFinite && raw > 0 ? max(0.001,raw) : 0.1)
    }

    func encoded() throws -> Data {
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .binary
        return try encoder.encode(self)
    }

    static func read(_ data: Data) -> ImageAsset? {
        guard data.count <= fileLimit,
              let asset = try? PropertyListDecoder().decode(Self.self,from:data),
              (1...2).contains(asset.version) else { return nil }
        // The 0.1.0 format allowed up to 90 ten-second frames. Do not
        // retroactively apply the new upload cap to valid existing keys.
        let legacy = asset.version==1
        let delays = legacy ? 0.05...10 : 0.000999...loopLimit
        guard (1...(legacy ? 90 : frameLimit)).contains(asset.frames.count),
              asset.duration <= (legacy ? 900 : loopLimit)+1e-6,
              asset.frames.allSatisfy({ delays.contains($0.delay) && isTile($0.fill)
                  && ($0.fit.map(isTile) ?? !legacy) })
        else { return nil }
        return asset
    }

    private static func isTile(_ bytes: Data) -> Bool {
        let signature: [UInt8] = [137,80,78,71,13,10,26,10]
        let size: [UInt8] = [0,0,0,UInt8(edge),0,0,0,UInt8(edge)]
        return bytes.count >= 33 && bytes.count <= 96*1024 && bytes.prefix(8).elementsEqual(signature)
            && bytes.dropFirst(16).prefix(8).elementsEqual(size)
    }
}

final class ImageLibrary {
    static let capacity = 96 * 1024 * 1024
    static let itemLimit = 1_024
    let root: URL
    private let fm = FileManager.default

    init() {
        root = DeckRuntime.home.appendingPathComponent("Library/Application Support/FIFINEPluginSuite/image-key",isDirectory:true)
    }

    static func valid(_ id: String) -> Bool {
        id.utf8.count == 64 && id.utf8.allSatisfy { (48...57).contains($0) || (97...102).contains($0) }
    }

    private func digest(_ data: Data) -> String {
        SHA256.hash(data:data).map { String(format:"%02x",$0) }.joined()
    }

    private func attributes(_ file: URL, _ type: FileAttributeType) -> [FileAttributeKey:Any]? {
        guard let attrs = try? fm.attributesOfItem(atPath:file.path),
              attrs[.type] as? FileAttributeType == type else { return nil }
        return attrs
    }

    func load(_ id: String) -> ImageAsset? {
        guard Self.valid(id), attributes(root,.typeDirectory) != nil else { return nil }
        let file=root.appendingPathComponent(id+".lcd")
        guard let attrs=attributes(file,.typeRegular), let length=attrs[.size] as? Int,
              (1...ImageAsset.fileLimit).contains(length),
              let data=try? Data(contentsOf:file),
              data.count==length, digest(data)==id else { return nil }
        return ImageAsset.read(data)
    }

    func save(_ bytes: Data) throws -> String {
        guard (1...ImageAsset.fileLimit).contains(bytes.count) else { throw ImageKeyError.storage }
        try fm.createDirectory(at:root,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
        guard attributes(root,.typeDirectory) != nil else { throw ImageKeyError.storage }
        let id=digest(bytes), file=root.appendingPathComponent(id+".lcd")
        if load(id) != nil { return id }
        // Do not remove an unreferenced-looking file: hidden or duplicated
        // keys in Control Deck may still point to it.
        let all=try fm.contentsOfDirectory(at:root,includingPropertiesForKeys:nil)
        var used=0, count=0
        for other in all where other.pathExtension=="lcd" && other != file {
            guard let n=attributes(other,.typeRegular)?[.size] as? Int, n>0 else { continue }
            guard used <= Self.capacity - min(n, Self.capacity+1) else { throw ImageKeyError.storage }
            used += n; count += 1
        }
        guard count < Self.itemLimit, used <= Self.capacity - bytes.count,
              !fm.fileExists(atPath:file.path) || attributes(file,.typeRegular) != nil else { throw ImageKeyError.storage }
        try bytes.write(to:file,options:.atomic)
        return id
    }
}

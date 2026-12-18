import AppKit
import CryptoKit
import Foundation
import ImageIO

enum Placement: String {
    case fill, fit
}

enum ImageKeyError: Error { case unsupported, storage }

/// The local library contains only LCD-sized PNGs, never uploaded originals,
/// filenames or metadata. Two copies allow instant Fit/Fill changes.
struct ImageAsset: Codable {
    static let edge = 126
    static let inputLimit = 12 * 1024 * 1024
    static let frameLimit = 90
    static let pixelBudget = 5 * 1024 * 1024
    static let fileLimit = 6 * 1024 * 1024
    static let types: Set<String> = ["public.png","public.jpeg","public.tiff","com.compuserve.gif",
        "public.heic","public.heif","org.webmproject.webp","com.microsoft.bmp","public.avif","org.aomedia.avif"]

    let version: Int
    let frames: [Frame]
    let limited: Bool

    struct Frame: Codable {
        let fill: Data
        let fit: Data
        let delay: Double

        func png(_ placement: Placement) -> Data { placement == .fit ? fit : fill }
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

    static func prepare(_ data: Data) throws -> ImageAsset {
        guard (1...inputLimit).contains(data.count),
              let source = CGImageSourceCreateWithData(data as CFData, [kCGImageSourceShouldCache:false] as CFDictionary),
              let type = CGImageSourceGetType(source) as String?, types.contains(type),
              CGImageSourceGetStatus(source) == .statusComplete
        else { throw ImageKeyError.unsupported }
        let count = CGImageSourceGetCount(source)
        guard count > 0, let first = properties(source,0) else { throw ImageKeyError.unsupported }
        let mayAnimate = type == "com.compuserve.gif" && count <= frameLimit && first.pixels <= 48_000_000 / count
        let frameCount = mayAnimate ? count : 1
        var result = [Frame](), byteCount = 0, totalPixels = 0, limited = frameCount != count
        for i in 0..<frameCount {
            let frame: Frame? = autoreleasepool {
                guard let props = properties(source,i) else { return nil }
                totalPixels += props.pixels
                let options: [CFString:Any] = [kCGImageSourceCreateThumbnailFromImageAlways:true,
                  kCGImageSourceCreateThumbnailWithTransform:true,kCGImageSourceShouldCacheImmediately:true,
                  kCGImageSourceThumbnailMaxPixelSize:2048]
                guard totalPixels <= 48_000_000,
                      let image = CGImageSourceCreateThumbnailAtIndex(source,i,options as CFDictionary),
                      let fill = raster(image,.fill), let fit = raster(image,.fit) else { return nil }
                let delay = props.delay.isFinite ? max(0.05,min(10,props.delay)) : 0.1
                return Frame(fill:fill,fit:fit,delay:delay)
            }
            guard let frame else { throw ImageKeyError.unsupported }
            byteCount += frame.fill.count + frame.fit.count
            if byteCount > pixelBudget {
                if let poster = result.first { result = [poster]; limited = true; break }
                throw ImageKeyError.unsupported
            }
            result.append(frame)
        }
        return ImageAsset(version:1,frames:result,limited:limited)
    }

    private static func properties(_ source: CGImageSource,_ index: Int) -> (pixels: Int, delay: Double)? {
        guard let props = CGImageSourceCopyPropertiesAtIndex(source,index,nil) as? [CFString:Any],
              let w = props[kCGImagePropertyPixelWidth] as? Int, let h = props[kCGImagePropertyPixelHeight] as? Int,
              (1...8192).contains(w), (1...8192).contains(h), w*h <= 32_000_000 else { return nil }
        let gif = props[kCGImagePropertyGIFDictionary] as? [CFString:Any]
        let delay = (gif?[kCGImagePropertyGIFUnclampedDelayTime] as? NSNumber)?.doubleValue
            ?? (gif?[kCGImagePropertyGIFDelayTime] as? NSNumber)?.doubleValue ?? 0.1
        return (w*h,delay)
    }

    func encoded() throws -> Data {
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .binary
        return try encoder.encode(self)
    }

    static func read(_ data: Data) -> ImageAsset? {
        guard data.count <= fileLimit,
              let asset = try? PropertyListDecoder().decode(Self.self,from:data),
              asset.version == 1, (1...frameLimit).contains(asset.frames.count),
              asset.frames.allSatisfy({ (0.05...10).contains($0.delay) && isTile($0.fill) && isTile($0.fit) })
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

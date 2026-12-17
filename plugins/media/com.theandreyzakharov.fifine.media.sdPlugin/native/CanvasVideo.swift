import AVFoundation
import Foundation

final class CanvasVideo {
    let generator: AVAssetImageGenerator
    let duration: Double
    let width: Int, height: Int
    let nominalFPS: Double
    private let firstImage: CGImage
    private(set) var cachedImage: CGImage
    private(set) var cachedIndex = 0
    private(set) var actualSeconds = 0.0
    private var serial = 0
    private var inFlight = false
    // A media-time coordinate, not a fabricated video frame count. Display
    // times may be nonuniform even when the track declares a nominal FPS.
    static let timescale: Int32 = 6000

    init?(url: URL) {
        guard let bytes = try? url.resourceValues(forKeys:[.fileSizeKey]).fileSize,
              (1...500_000_000).contains(bytes) else { return nil }
        let asset = AVURLAsset(url:url)
        let seconds = asset.duration.seconds
        guard seconds.isFinite, seconds > 0, seconds <= 86_400,
              let track = asset.tracks(withMediaType:.video).first else { return nil }
        let raw = track.naturalSize
        guard raw.width.isFinite, raw.height.isFinite, (1...8192).contains(raw.width),
              (1...8192).contains(raw.height), raw.width*raw.height <= 32_000_000 else { return nil }
        let gen = AVAssetImageGenerator(asset:asset)
        gen.appliesPreferredTrackTransform = true
        gen.maximumSize = CGSize(width:1024,height:1024)
        gen.requestedTimeToleranceBefore = .zero
        gen.requestedTimeToleranceAfter = .zero
        var pts = CMTime.invalid
        guard let first = try? gen.copyCGImage(at:.zero,actualTime:&pts) else { return nil }
        generator = gen; duration = seconds
        let extent = CGRect(origin:.zero,size:raw).applying(track.preferredTransform).standardized.size
        guard extent.width.isFinite, extent.height.isFinite,
              (1...16384).contains(extent.width), (1...16384).contains(extent.height) else { return nil }
        width = Int(extent.width.rounded()); height = Int(extent.height.rounded())
        nominalFPS = Double(track.nominalFrameRate)
        actualSeconds = pts.seconds.isFinite ? pts.seconds : 0
        firstImage = first; cachedImage = first
    }

    func index(elapsed: Double, speed: Double = 1) -> Int {
        let seconds = (max(0,elapsed)*speed).truncatingRemainder(dividingBy:duration)
        return Int(seconds * Double(Self.timescale))
    }

    // One outstanding extraction. A generation token, not the integer time
    // alone, protects against a late pre-seek callback for the very same index.
    func request(index: Int, completed: @escaping () -> Void) {
        guard !inFlight, index != cachedIndex else { return }
        inFlight = true; serial &+= 1
        let token = serial
        let time = CMTime(value:CMTimeValue(index),timescale:Self.timescale)
        generator.generateCGImageAsynchronously(for:time) { [weak self] image, pts, _ in
            DispatchQueue.main.async {
                guard let self, token == self.serial else { return }
                self.inFlight = false
                if let image {
                    self.cachedImage = image; self.cachedIndex = index
                    self.actualSeconds = pts.seconds.isFinite ? pts.seconds : time.seconds
                    completed()
                }
            }
        }
    }

    func cancel() {
        serial &+= 1
        if inFlight { generator.cancelAllCGImageGeneration() }
        inFlight = false
    }
    func reset() {
        cancel(); cachedIndex = 0; cachedImage = firstImage; actualSeconds = 0
    }
}

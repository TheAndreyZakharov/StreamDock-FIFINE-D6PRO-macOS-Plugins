import AppKit
import AVFoundation
import Foundation

final class CanvasVideo {
    let generator: AVAssetImageGenerator
    let duration: Double
    let width: Int
    let height: Int
    let frameCount: Int
    private let firstImage: CGImage
    private(set) var cachedImage: CGImage
    private(set) var cachedIndex = 0
    private var inFlight: Int?

    init?(url: URL) {
        let asset = AVURLAsset(url: url)
        let duration = asset.duration.seconds
        guard duration.isFinite, duration > 0.1,
              !asset.tracks(withMediaType: .video).isEmpty else { return nil }
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 1024, height: 1024)
        generator.requestedTimeToleranceBefore = CMTime(seconds: 0.04, preferredTimescale: 600)
        generator.requestedTimeToleranceAfter = CMTime(seconds: 0.04, preferredTimescale: 600)
        guard let first = try? generator.copyCGImage(at: .zero, actualTime: nil),
              first.width > 0, first.height > 0 else { return nil }
        self.generator = generator
        self.duration = duration
        width = first.width
        height = first.height
        frameCount = max(1, Int(ceil(duration * 5)))
        firstImage = first
        cachedImage = first
    }

    func index(elapsed: Double, speed: Double) -> Int {
        let seconds = (max(0, elapsed) * max(0.1, speed)).truncatingRemainder(dividingBy: duration)
        return min(frameCount - 1, max(0, Int(seconds * 5)))
    }

    func request(index: Int, completed: @escaping () -> Void) {
        guard index != cachedIndex, inFlight == nil else { return }
        inFlight = index
        let time = CMTime(seconds: Double(index) / 5, preferredTimescale: 600)
        generator.generateCGImageAsynchronously(for: time) { [weak self] image, _, _ in
            DispatchQueue.main.async {
                guard let self, self.inFlight == index else { return }
                self.inFlight = nil
                if let image {
                    self.cachedImage = image
                    self.cachedIndex = index
                    completed()
                }
            }
        }
    }

    func reset() {
        generator.cancelAllCGImageGeneration()
        inFlight = nil
        cachedIndex = 0
        cachedImage = firstImage
    }
}

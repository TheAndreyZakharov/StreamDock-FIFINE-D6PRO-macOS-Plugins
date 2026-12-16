import Foundation

@main struct VideoTest {
    static func main() throws {
        let url = URL(fileURLWithPath: CommandLine.arguments[1])
        guard let video = CanvasVideo(url: url) else { fatalError("video decode failed") }
        precondition(video.duration > 1, "duration")
        precondition(video.width > 0 && video.height > 0, "size")
        precondition(video.frameCount > 2, "frames")
        let first = video.cachedImage
        var completed = false
        video.request(index: 3) { completed = true }
        let deadline = Date().addingTimeInterval(5)
        while !completed && Date() < deadline {
            _ = RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.05))
        }
        precondition(completed && video.cachedIndex == 3, "async frame")
        precondition(video.cachedImage !== first, "new frame")
        video.reset()
        precondition(video.cachedIndex == 0, "restart")
        print("media video decode and restart: ok")
    }
}

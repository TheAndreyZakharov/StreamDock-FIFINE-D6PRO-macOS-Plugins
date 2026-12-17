import AppKit
import Foundation

@main struct RenderTest {
    static func main() throws {
        let png = URL(fileURLWithPath: CommandLine.arguments[1])
        let gif = URL(fileURLWithPath: CommandLine.arguments[2])
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("fifine-media-test-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: root) }
        let group = CanvasGroup(id: "device:canvas", root: root)
        try group.importFile(png)
        let full = group.frame()!
        let expected: [(Double, Double, Double)] = [(1, 0, 0), (0, 0.5, 0), (0, 0, 1)]
        for row in 0..<3 {
            let tile = group.tile(full, column: 0, row: row)!
            let color = NSBitmapImageRep(data: tile)!.colorAt(x: 63, y: 63)!
            let (r, g, b) = expected[row]
            precondition(abs(Double(color.redComponent) - r) < 0.02)
            precondition(abs(Double(color.greenComponent) - g) < 0.02)
            precondition(abs(Double(color.blueComponent) - b) < 0.02)
        }
        group.config.gap = 10
        precondition(group.frame()!.width == 670)
        precondition(group.tile(group.frame()!, column: 4, row: 2) != nil)
        let saved = CanvasGroup(id: "device:canvas", root: root)
        precondition(saved.config.mediaName == "media.png")
        precondition(saved.asset?.frameCount == 1)
        try group.importFile(gif)
        precondition(group.asset?.frameCount == 2)
        let first = NSBitmapImageRep(cgImage: group.asset!.image(elapsed: 0.01, speed: 1, playing: true)!)
        let second = NSBitmapImageRep(cgImage: group.asset!.image(elapsed: 0.13, speed: 1, playing: true)!)
        precondition(first.colorAt(x: 8, y: 15)!.redComponent > 0.9)
        precondition(second.colorAt(x: 8, y: 15)!.redComponent < 0.1)
        precondition(second.colorAt(x: 28, y: 15)!.redComponent > 0.9)
        try group.importFile(png, append:true)
        precondition(group.playlist.count == 2)
        group.advance()
        precondition(group.asset?.frameCount == 1)
        let restored = CanvasGroup(id:"device:canvas",root:root)
        precondition(restored.playlist.count == 2 && restored.config.mediaName == group.config.mediaName)
        try restored.removeCurrent()
        precondition(restored.playlist.count == 1 && restored.asset?.frameCount == 2)
        let sentinel = root.appendingPathComponent("keep.txt")
        try Data("unchanged".utf8).write(to: sentinel)
        restored.config.mediaName = "../keep.txt"
        try restored.removeCurrent()
        precondition(FileManager.default.fileExists(atPath:sentinel.path))
        print("media: 15-tile geometry, GIF render, playlist, safe removal OK")
    }
}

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
        func frame() -> CGImage { CanvasGroup.frame(config:group.config,image:group.asset!.image(at:0))! }
        let full=frame()
        let expected: [(Double, Double, Double)] = [(1, 0, 0), (0, 0.5, 0), (0, 0, 1)]
        for row in 0..<3 {
            let tile = CanvasGroup.tile(full,column:0,row:row,gap:group.config.gap)!
            let color = NSBitmapImageRep(data: tile)!.colorAt(x: 63, y: 63)!
            let (r, g, b) = expected[row]
            precondition(abs(Double(color.redComponent) - r) < 0.02)
            precondition(abs(Double(color.greenComponent) - g) < 0.02)
            precondition(abs(Double(color.blueComponent) - b) < 0.02)
        }
        group.config.gap = 10
        precondition(frame().width == 670)
        precondition(CanvasGroup.tile(frame(),column:4,row:2,gap:group.config.gap) != nil)
        let saved = CanvasGroup(id: "device:canvas", root: root)
        precondition(saved.config.mediaName == "media.png")
        precondition(saved.asset?.frameCount == 1)
        try group.importFile(gif)
        precondition(group.asset?.frameCount == 2)
        let antiAlias=group.asset!.samplingPeriod(cap:2,speed:1)
        precondition(antiAlias>0.5 && group.asset!.index(elapsed:antiAlias)==1)
        precondition(abs(group.asset!.duration-0.25)<0.001, "sampling must not retime the source")
        let first = NSBitmapImageRep(cgImage: group.asset!.image(at:group.asset!.index(elapsed:0.01))!)
        let second = NSBitmapImageRep(cgImage: group.asset!.image(at:group.asset!.index(elapsed:0.13))!)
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
        // The helper reads the original, the plugin consumes a temporary copy,
        // and a re-opened canvas uses its managed library after staging is gone.
        let transfer = try PickerTransfer.create()
        defer { try? FileManager.default.removeItem(at:transfer) }
        guard case .selected(let originalName) = try PickerTransfer.stage(gif,folder:transfer),
              let staged = PickerTransfer.file(name:originalName,folder:transfer) else {
            preconditionFailure("The selected media was not staged")
        }
        let newGroup = CanvasGroup(id:"device:picker",root:root)
        try newGroup.importFile(staged,staged:true)
        precondition(!FileManager.default.fileExists(atPath:staged.path))
        try FileManager.default.removeItem(at:transfer)
        let loaded = CanvasGroup(id:"device:picker",root:root)
        precondition(loaded.config.mediaName == "media.gif")
        precondition(loaded.config.mediaDisplayNames?["media.gif"] == gif.lastPathComponent)
        precondition(loaded.asset?.frameCount == 2 && FileManager.default.fileExists(atPath:gif.path))
        var clock=CanvasClock()
        clock.set(running:true,speed:1,at:100)
        clock.set(running:true,speed:2,at:101)
        clock.set(running:false,speed:2,at:102)
        precondition(clock.sample(300).source==3 && clock.sample(300).played==2)
        clock.set(running:true,speed:0.5,at:300)
        precondition(clock.sample(302).source==4)
        clock.restart(at:302)
        precondition(clock.sample(302).source==0)
        print("media: 15-tile geometry, GIF render, playlist, safe removal OK")
    }
}

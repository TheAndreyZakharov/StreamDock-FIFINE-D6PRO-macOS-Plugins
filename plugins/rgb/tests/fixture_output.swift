import Foundation

/// This implementation is linked only into the offline SDK test executable.
final class RGBFixtureOutput: RGBOutput {
    var info: RGBDeviceInfo? { RGBDeviceInfo(serial: "", product: "RGB fixture", outputReportSize: 1024) }

    private var folder: URL? {
        guard let path = DeckRuntime.isolated else { return nil }
        return URL(fileURLWithPath: path, isDirectory: true)
    }

    func open() -> Bool { folder != nil }
    func close() {}

    func send(_ colors: [(UInt8, UInt8, UInt8)]) -> Bool {
        guard let folder, let bytes = RGBHID.packet(colors) else { return false }
        let failure = folder.appendingPathComponent("fail-next-output")
        if FileManager.default.fileExists(atPath: failure.path) {
            try? FileManager.default.removeItem(at: failure)
            return false
        }
        let destination = folder.appendingPathComponent("rgb-output.txt")
        let line = Data((Data(bytes).base64EncodedString() + "\n").utf8)
        if let out = try? FileHandle(forWritingTo: destination) {
            defer { try? out.close() }
            do {
                try out.seekToEnd()
                try out.write(contentsOf: line)
                return true
            } catch { return false }
        }
        do { try line.write(to: destination, options: .atomic); return true }
        catch { return false }
    }
}

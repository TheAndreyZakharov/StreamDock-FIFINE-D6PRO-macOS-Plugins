import Foundation

@main struct PickerTransferTests {
    static func main() throws {
        let folder = try PickerTransfer.create()
        defer { try? FileManager.default.removeItem(at:folder) }
        precondition(PickerTransfer.requestFolder(folder.path)?.path == folder.path)
        precondition(PickerTransfer.requestFolder(folder.deletingLastPathComponent().path) == nil)
        let origin = folder.appendingPathComponent("Original title.GIF")
        let original = Data("fixture bytes".utf8)
        try original.write(to:origin)
        precondition(PickerTransfer.receive(folder:folder) == nil)
        try PickerTransfer.send(.cancelled,folder:folder)
        precondition(PickerTransfer.receive(folder:folder) == .cancelled)
        let result = try PickerTransfer.stage(origin,folder:folder)
        try PickerTransfer.send(result,folder:folder)
        precondition(PickerTransfer.receive(folder:folder) == .selected(origin.lastPathComponent))
        let selected = PickerTransfer.file(name:origin.lastPathComponent,folder:folder)!
        precondition(selected.lastPathComponent == origin.lastPathComponent)
        let bytes = try Data(contentsOf:selected)
        precondition(bytes == original)
        precondition(FileManager.default.fileExists(atPath:origin.path))
        for name in ["../test.png","/tmp/test.png","test.exe"] {
            precondition(PickerTransfer.file(name:name,folder:folder) == nil)
        }
        let large = folder.appendingPathComponent("oversized.gif")
        try Data().write(to:large)
        let handle = try FileHandle(forWritingTo:large)
        try handle.truncate(atOffset:50_000_001)
        try handle.close()
        do { _ = try PickerTransfer.stage(large,folder:folder); preconditionFailure("Accepted oversized GIF") }
        catch { }
        print("Picker handoff: permissions, result, original name, cancellation, limits and path validation OK.")
    }
}

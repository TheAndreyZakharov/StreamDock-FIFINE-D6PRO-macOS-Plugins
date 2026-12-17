import Foundation
import CoreFoundation

enum MediaImport {
    static let videos: Set<String> = ["mp4","mov","m4v"]
    static let images: Set<String> = ["png","jpg","jpeg","gif","tif","tiff","heic","heif","webp"]
    static let extensions = videos.union(images)
    static func sizeLimit(_ ext: String) -> Int { videos.contains(ext) ? 500_000_000 : 50_000_000 }
}

enum UploadError: Error { case invalidFile, invalidChunk, waitingForBytes }

final class MediaUpload {
    static let chunkSize = 32 * 1024
    static let encodedLimit = ((chunkSize + 2) / 3) * 4
    static let timeout: TimeInterval = 30
    let id: String, context: String, groupID: String, append: Bool
    let group: CanvasGroup
    let file: URL
    let size: Int
    private let directory: URL
    private var output: FileHandle?
    private(set) var offset = 0
    private(set) var updated = ProcessInfo.processInfo.systemUptime

    static func integer(_ value: Any?) -> Int? {
        guard let number = value as? NSNumber, CFGetTypeID(number) != CFBooleanGetTypeID()
        else { return nil }
        return Int(exactly:number.doubleValue)
    }

    init(id: String, context: String, groupID: String, group: CanvasGroup, append: Bool,
         name: String, size: Int) throws {
        let ext = (name as NSString).pathExtension.lowercased()
        guard !name.isEmpty, name.utf8.count <= 255, !name.contains("/"), !name.utf8.contains(0),
              name == (name as NSString).lastPathComponent, MediaImport.extensions.contains(ext),
              size > 0, size <= MediaImport.sizeLimit(ext) else { throw UploadError.invalidFile }
        self.id = id; self.context = context; self.groupID = groupID; self.group = group
        self.append = append; self.size = size
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("fifine-media-upload." + UUID().uuidString,isDirectory:true)
        file = directory.appendingPathComponent(name)
        let fm = FileManager.default
        do {
            try fm.createDirectory(at:directory,withIntermediateDirectories:false,
                                   attributes:[.posixPermissions:0o700])
            guard fm.createFile(atPath:file.path,contents:nil,attributes:[.posixPermissions:0o600])
            else { throw UploadError.invalidFile }
            output = try FileHandle(forWritingTo:file)
        } catch {
            try? fm.removeItem(at:directory)
            throw error
        }
    }

    func write(encoded: String, position: Int) throws {
        guard position == offset, encoded.utf8.count <= Self.encodedLimit,
              let output, let data = Data(base64Encoded:encoded), !data.isEmpty,
              data.count <= Self.chunkSize, data.count <= size - offset
        else { throw UploadError.invalidChunk }
        try output.write(contentsOf:data)
        offset += data.count
        updated = ProcessInfo.processInfo.systemUptime
    }

    func finish() throws {
        guard offset == size, let output else { throw UploadError.waitingForBytes }
        try output.close()
        self.output = nil
    }

    deinit {
        try? output?.close()
        try? FileManager.default.removeItem(at:directory)
    }
}

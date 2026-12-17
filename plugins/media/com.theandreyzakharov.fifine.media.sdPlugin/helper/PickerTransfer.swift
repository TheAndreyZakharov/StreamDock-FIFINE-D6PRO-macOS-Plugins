import Darwin
import Foundation
import UniformTypeIdentifiers

enum MediaImport {
    static let videos: Set<String> = ["mp4","mov","m4v"]
    static let images: Set<String> = ["png","jpg","jpeg","gif","tif","tiff","heic","heif","webp"]
    static let extensions = videos.union(images)
    static var contentTypes: [UTType] { extensions.sorted().compactMap { UTType(filenameExtension:$0) } }
    static func sizeLimit(_ ext: String) -> Int64 { videos.contains(ext) ? 500_000_000 : 50_000_000 }
}

enum PickerResult: Codable, Equatable {
    case selected(String), cancelled, failed
}

enum PickerTransfer {
    private static let prefix = "fifine-media-picker."
    static var root: URL {
        // Launch Services need not inherit the caller's TMPDIR override.
        let size = confstr(_CS_DARWIN_USER_TEMP_DIR,nil,0)
        var buffer = [CChar](repeating:0,count:max(size,1))
        if size > 0, confstr(_CS_DARWIN_USER_TEMP_DIR,&buffer,buffer.count) == size {
            return URL(fileURLWithPath:String(cString:buffer),isDirectory:true).resolvingSymlinksInPath()
        }
        return FileManager.default.temporaryDirectory.resolvingSymlinksInPath()
    }

    static func create() throws -> URL {
        let folder = root.appendingPathComponent(prefix + UUID().uuidString,isDirectory:true)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:false,
                                                attributes:[.posixPermissions:0o700])
        return folder
    }

    static func requestFolder(_ path: String) -> URL? {
        let folder = URL(fileURLWithPath:path,isDirectory:true).standardizedFileURL
        let name = folder.lastPathComponent
        guard folder.deletingLastPathComponent().path == root.path, name.hasPrefix(prefix),
              UUID(uuidString:String(name.dropFirst(prefix.count))) != nil else { return nil }
        var info = stat()
        guard lstat(folder.path,&info) == 0, info.st_uid == getuid(),
              info.st_mode & (S_IFMT | 0o777) == (S_IFDIR | 0o700) else { return nil }
        return folder
    }

    private static func reply(_ folder: URL) -> URL { folder.appendingPathComponent("result.json") }

    static func send(_ result: PickerResult, folder: URL) throws {
        try JSONEncoder().encode(result).write(to:reply(folder),options:.atomic)
    }

    static func receive(folder: URL) -> PickerResult? {
        guard let data = try? Data(contentsOf:reply(folder)), data.count < 1_024 else { return nil }
        return try? JSONDecoder().decode(PickerResult.self,from:data)
    }

    static func file(name: String, folder: URL) -> URL? {
        guard !name.isEmpty, name.utf8.count <= 255, !name.contains("/"),
              name == (name as NSString).lastPathComponent,
              MediaImport.extensions.contains((name as NSString).pathExtension.lowercased()) else { return nil }
        return folder.appendingPathComponent("selected",isDirectory:true).appendingPathComponent(name)
    }

    static func stage(_ source: URL, folder: URL) throws -> PickerResult {
        let ext = source.pathExtension.lowercased()
        let attributes = try FileManager.default.attributesOfItem(atPath:source.path)
        guard let destination = file(name:source.lastPathComponent,folder:folder),
              attributes[.type] as? FileAttributeType == .typeRegular,
              let bytes = (attributes[.size] as? NSNumber)?.int64Value,
              bytes > 0, bytes <= MediaImport.sizeLimit(ext) else {
            throw CocoaError(.fileReadUnsupportedScheme)
        }
        try FileManager.default.createDirectory(at:destination.deletingLastPathComponent(),withIntermediateDirectories:false,
                                                attributes:[.posixPermissions:0o700])
        try FileManager.default.copyItem(at:source,to:destination)
        return .selected(source.lastPathComponent)
    }
}

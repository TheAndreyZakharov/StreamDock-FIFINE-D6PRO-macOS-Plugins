import Darwin
import Foundation

/// A one-time private FIFO; track details live only in the kernel pipe buffer.
final class SpotifyReply {
    private static let prefix = "fifine-spotify."
    private static let maxBytes = 32_768
    private static var temp: URL {
        URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true).resolvingSymlinksInPath()
    }

    let url: URL
    private let folder: URL
    private let fd: Int32

    init?() {
        var template = Self.temp.appendingPathComponent(Self.prefix + "XXXXXX").path.utf8CString
        guard let path = template.withUnsafeMutableBufferPointer({ buffer -> String? in
            guard let raw = mkdtemp(buffer.baseAddress!) else { return nil }
            return String(cString: raw)
        }) else { return nil }
        let folder = URL(fileURLWithPath:path,isDirectory:true)
        let url = folder.appendingPathComponent("snapshot")
        guard mkfifo(url.path, 0o600) == 0 else { _ = rmdir(path); return nil }
        // Keep a writer open on the receiving end so starting/closing the
        // separate helper doesn't produce a false EOF.
        let fd = open(url.path, O_RDWR | O_NONBLOCK | O_NOFOLLOW | O_CLOEXEC)
        guard fd >= 0 else { _ = unlink(url.path); _ = rmdir(path); return nil }
        self.url = url
        self.folder = folder
        self.fd = fd
    }

    deinit {
        _ = close(fd)
        _ = unlink(url.path)
        _ = rmdir(folder.path)
    }

    func receive(timeout: TimeInterval) -> Data? {
        let deadline = ProcessInfo.processInfo.systemUptime + timeout
        var bytes = [UInt8](repeating:0,count:4096)
        var data = Data()
        while data.count < Self.maxBytes {
            let remaining = deadline - ProcessInfo.processInfo.systemUptime
            guard remaining > 0 else { return nil }
            var pollFD = pollfd(fd:fd,events:Int16(POLLIN),revents:0)
            let status = poll(&pollFD, 1, Int32(max(1, ceil(remaining * 1000))))
            if status < 0, errno == EINTR { continue }
            guard status > 0, pollFD.revents & Int16(POLLIN) != 0 else { return nil }
            let count = bytes.withUnsafeMutableBytes { read(fd, $0.baseAddress!, $0.count) }
            if count < 0, errno == EINTR || errno == EAGAIN { continue }
            guard count > 0 else { return nil }
            let chunk = bytes.prefix(count)
            if let end = chunk.firstIndex(of:10) {
                guard data.count + end < Self.maxBytes else { return nil }
                data.append(contentsOf:chunk.prefix(end))
                return data
            }
            data.append(contentsOf:chunk)
        }
        return nil
    }

    static func send(_ response: @autoclosure () -> [String:String], to path: String) {
        let url = URL(fileURLWithPath:path).standardizedFileURL
        let folder = url.deletingLastPathComponent()
        guard url.lastPathComponent == "snapshot",
              folder.lastPathComponent.hasPrefix(prefix),
              folder.deletingLastPathComponent().path == temp.path else { return }
        var info = stat()
        guard lstat(folder.path,&info) == 0, info.st_uid == getuid(),
              info.st_mode & (S_IFMT | 0o777) == S_IFDIR | 0o700 else { return }
        // Check the type before opening and again after opening; never write
        // to a regular file or symlink, even with a malformed argument.
        guard lstat(url.path,&info) == 0, info.st_uid == getuid(), info.st_mode & S_IFMT == S_IFIFO else { return }
        let fd = open(url.path,O_WRONLY | O_NONBLOCK | O_NOFOLLOW | O_CLOEXEC)
        guard fd >= 0 else { return }
        defer { _ = close(fd) }
        guard fstat(fd,&info) == 0, info.st_uid == getuid(), info.st_mode & S_IFMT == S_IFIFO else { return }
        _ = fcntl(fd,F_SETNOSIGPIPE,1)
        // Don't ask Spotify for anything unless a valid reader is waiting.
        guard var data = try? JSONEncoder().encode(response()), data.count < maxBytes else { return }
        data.append(10)
        data.withUnsafeBytes { raw in
            var sent = 0
            let deadline = ProcessInfo.processInfo.systemUptime + 1
            while sent < raw.count {
                let count = write(fd,raw.baseAddress!.advanced(by:sent),raw.count-sent)
                if count > 0 { sent += count; continue }
                guard count < 0 else { return }
                if errno == EINTR { continue }
                guard errno == EAGAIN, ProcessInfo.processInfo.systemUptime < deadline else { return }
                var p = pollfd(fd:fd,events:Int16(POLLOUT),revents:0)
                _ = poll(&p,1,25)
            }
        }
    }
}

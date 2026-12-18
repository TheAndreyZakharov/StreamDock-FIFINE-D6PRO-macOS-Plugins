import Darwin
import Foundation

// A per-request Unix socket in a mode-0700 directory. Data never goes through
// a file, network listener, command line or a console log.
enum CalendarReplySocket {
    static let limit = 8 * 1024 * 1024

    enum Failure: Error {
        case transport
        case timeout
        case launch
        case invalid
    }

    private static func address<T>(_ path: String, call: (UnsafePointer<sockaddr>, socklen_t) -> T) -> T? {
        var value = sockaddr_un()
        let bytes = Array(path.utf8CString)
        guard bytes.count <= MemoryLayout.size(ofValue: value.sun_path) else { return nil }
        value.sun_len = UInt8(MemoryLayout<sockaddr_un>.size)
        value.sun_family = sa_family_t(AF_UNIX)
        withUnsafeMutableBytes(of: &value.sun_path) { to in
            bytes.withUnsafeBytes { from in to.copyBytes(from: from) }
        }
        let length = socklen_t(value.sun_len)
        return withUnsafePointer(to: &value) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { call($0, length) }
        }
    }

    private static func descriptor() -> Int32 {
        let fd = socket(AF_UNIX, SOCK_STREAM, 0)
        if fd >= 0 { _ = fcntl(fd, F_SETFD, FD_CLOEXEC) }
        return fd
    }

    private static func peer(_ fd: Int32) -> pid_t? {
        var uid: uid_t = 0
        var gid: gid_t = 0
        var pid: pid_t = 0
        var length = socklen_t(MemoryLayout<pid_t>.size)
        guard getpeereid(fd, &uid, &gid) == 0, uid == geteuid(),
              getsockopt(fd, SOL_LOCAL, LOCAL_PEERPID, &pid, &length) == 0, pid > 0 else { return nil }
        return pid
    }

    private static func configure(_ fd: Int32) {
        _ = fcntl(fd, F_SETFD, FD_CLOEXEC)
        var one: Int32 = 1
        _ = setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &one, socklen_t(MemoryLayout<Int32>.size))
        var timeout = timeval(tv_sec: 3, tv_usec: 0)
        _ = setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, &timeout, socklen_t(MemoryLayout<timeval>.size))
    }

    private static func ready(_ fd: Int32, events: Int16, until end: Double, launchFailed: () -> Bool) throws {
        while !launchFailed() {
            let remaining = end - ProcessInfo.processInfo.systemUptime
            guard remaining > 0 else { throw Failure.timeout }
            var event = pollfd(fd: fd, events: events, revents: 0)
            switch Darwin.poll(&event, 1, Int32(min(150, ceil(remaining * 1000)))) {
            case 0: continue
            case -1 where errno == EINTR: continue
            case 1 where event.revents & (events | Int16(POLLHUP)) != 0: return
            default: throw Failure.transport
            }
        }
        throw Failure.launch
    }

    final class Listener {
        let path: String
        private let directory: String
        private let fd: Int32

        init() throws {
            var pattern = Array("/tmp/fifine-calendar.XXXXXX".utf8CString)
            guard let directory = pattern.withUnsafeMutableBufferPointer({ pointer in
                pointer.baseAddress.flatMap { mkdtemp($0) }.map { String(cString: $0) }
            }) else { throw Failure.transport }
            let path = directory + "/reply"
            let fd = CalendarReplySocket.descriptor()
            guard fd >= 0 else { _ = rmdir(directory); throw Failure.transport }
            guard CalendarReplySocket.address(path, call: { Darwin.bind(fd, $0, $1) }) == 0,
                  listen(fd, 1) == 0 else {
                Darwin.close(fd)
                _ = unlink(path)
                _ = rmdir(directory)
                throw Failure.transport
            }
            self.directory = directory
            self.path = path
            self.fd = fd
        }

        deinit {
            Darwin.close(fd)
            _ = unlink(path)
            _ = rmdir(directory)
        }

        func receive(seconds: Double, launchFailed: () -> Bool,
                     verify: (pid_t, Double) -> Bool) throws -> Data {
            let end = ProcessInfo.processInfo.systemUptime + seconds
            while true {
                try CalendarReplySocket.ready(fd, events: Int16(POLLIN), until: end, launchFailed: launchFailed)
                let client = accept(fd, nil, nil)
                if client < 0 && errno == EINTR { continue }
                guard client >= 0 else { throw Failure.transport }
                defer { Darwin.close(client) }
                CalendarReplySocket.configure(client)
                guard let pid = CalendarReplySocket.peer(client), verify(pid, end) else { continue }

                // Only the verified helper receives the handshake. On the
                // other end, the helper verifies this process before reading.
                var accepted: UInt8 = 0x43
                guard Darwin.write(client, &accepted, 1) == 1 else { throw Failure.transport }
                var data = Data()
                var buffer = [UInt8](repeating: 0, count: 32_768)
                let capacity = buffer.count
                while true {
                    try CalendarReplySocket.ready(client, events: Int16(POLLIN), until: end, launchFailed: launchFailed)
                    let count = Darwin.read(client, &buffer, capacity)
                    if count == -1 && errno == EINTR { continue }
                    guard count >= 0 else { throw Failure.transport }
                    if count == 0 { break }
                    guard count <= CalendarReplySocket.limit - data.count else { throw Failure.invalid }
                    data.append(contentsOf: buffer.prefix(count))
                }
                guard !data.isEmpty else { throw Failure.invalid }
                return data
            }
        }
    }

    final class Client {
        private let fd: Int32

        init(path: String, verify: (pid_t) -> Bool) throws {
            let prefix = "/tmp/fifine-calendar."
            let suffix = "/reply"
            guard path.hasPrefix(prefix), path.hasSuffix(suffix),
                  path.utf8.count == prefix.utf8.count + 6 + suffix.utf8.count else { throw Failure.transport }
            let dir = String(path.dropLast(suffix.count))
            guard !dir.dropFirst(prefix.count).contains("/") else { throw Failure.transport }
            var attr = stat()
            guard lstat(dir, &attr) == 0, attr.st_uid == geteuid(),
                  attr.st_mode & mode_t(S_IFMT | 0o777) == mode_t(S_IFDIR | 0o700),
                  lstat(path, &attr) == 0, attr.st_uid == geteuid(),
                  attr.st_mode & mode_t(S_IFMT) == mode_t(S_IFSOCK) else { throw Failure.transport }

            let fd = CalendarReplySocket.descriptor()
            guard fd >= 0 else { throw Failure.transport }
            do {
                CalendarReplySocket.configure(fd)
                guard CalendarReplySocket.address(path, call: { Darwin.connect(fd, $0, $1) }) == 0,
                      let pid = CalendarReplySocket.peer(fd), verify(pid) else { throw Failure.transport }
                try CalendarReplySocket.ready(fd, events: Int16(POLLIN), until: ProcessInfo.processInfo.systemUptime + 6,
                                              launchFailed: { false })
                var ack: UInt8 = 0
                guard Darwin.read(fd, &ack, 1) == 1, ack == 0x43 else { throw Failure.transport }
            } catch {
                Darwin.close(fd)
                throw error
            }
            self.fd = fd
        }

        deinit { Darwin.close(fd) }

        func send(_ data: Data) -> Bool {
            guard !data.isEmpty, data.count <= CalendarReplySocket.limit else { return false }
            return data.withUnsafeBytes {
                guard let buffer = $0.baseAddress else { return false }
                let stop = ProcessInfo.processInfo.systemUptime + 5
                var sent = 0
                while sent < $0.count && ProcessInfo.processInfo.systemUptime < stop {
                    let size = Darwin.write(fd, buffer.advanced(by: sent), $0.count - sent)
                    if size == -1 && errno == EINTR { continue }
                    guard size > 0 else { return false }
                    sent += size
                }
                return sent == $0.count
            }
        }
    }
}

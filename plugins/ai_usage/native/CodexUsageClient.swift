import Foundation

final class CodexUsageClient {
    private(set) var snapshot: UsageSnapshot?
    private(set) var status = "Connecting"
    private(set) var accountPresent = false
    private(set) var executable: String?
    var onUpdate: (() -> Void)?

    private var process: Process?
    private var input: FileHandle?
    private var output: FileHandle?
    private var buffer = Data()
    private var nextID = 3
    private var pendingRateLimitID: Int?
    private var pendingAccountID: Int?
    private var accountKey: String?
    private var reconnectDelay = 2.0
    private var reconnectScheduled = false

    init(executablePath: String? = nil) {
        executable = executablePath ?? Self.discover()
        connect()
        Timer.scheduledTimer(withTimeInterval: 120, repeats: true) { [weak self] _ in self?.refresh() }
    }

    deinit { stop() }

    static func discover() -> String? {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let paths = ["/opt/homebrew/bin/codex", "/usr/local/bin/codex", "\(home)/.local/bin/codex",
                     "\(home)/.npm-global/bin/codex"]
        if let path = paths.first(where: { FileManager.default.isExecutableFile(atPath: $0) }) { return path }
        let extensions = URL(fileURLWithPath: "\(home)/.vscode/extensions", isDirectory: true)
        if let names = try? FileManager.default.contentsOfDirectory(atPath: extensions.path) {
            for name in names.filter({ $0.hasPrefix("openai.chatgpt-") }).sorted().reversed() {
                let path = extensions.appendingPathComponent(name).appendingPathComponent("bin/macos-aarch64/codex").path
                if FileManager.default.isExecutableFile(atPath: path) { return path }
            }
        }
        return nil
    }

    func useExecutable(_ path: String) {
        guard FileManager.default.isExecutableFile(atPath: path) else {
            status = "Codex executable unavailable"; onUpdate?(); return
        }
        stop()
        executable = path
        snapshot = nil
        reconnectDelay = 2
        connect()
    }

    func refresh() {
        guard process?.isRunning == true else { connect(); return }
        guard pendingRateLimitID == nil else { return }
        if pendingAccountID == nil {
            nextID += 1
            pendingAccountID = nextID
            send(["id": nextID, "method": "account/read", "params": ["refreshToken": false]])
        }
        nextID += 1
        pendingRateLimitID = nextID
        send(["id": nextID, "method": "account/rateLimits/read",
              "params": ["excludeResetCreditDetails": true]])
    }

    private func connect() {
        guard process == nil else { return }
        guard let executable else { status = "Codex CLI not found"; onUpdate?(); return }
        let server = Process()
        server.executableURL = URL(fileURLWithPath: executable)
        server.arguments = ["app-server", "--stdio"]
        let stdin = Pipe(), stdout = Pipe(), stderr = Pipe()
        server.standardInput = stdin
        server.standardOutput = stdout
        server.standardError = stderr
        do { try server.run() }
        catch { status = "Could not start Codex"; onUpdate?(); scheduleReconnect(); return }
        process = server
        input = stdin.fileHandleForWriting
        output = stdout.fileHandleForReading
        status = "Connecting"
        onUpdate?()
        stdout.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            DispatchQueue.main.async { self?.receive(data) }
        }
        server.terminationHandler = { [weak self] _ in
            DispatchQueue.main.async { self?.disconnected() }
        }
        send(["id": 1, "method": "initialize",
              "params": ["clientInfo": ["name": "fifine-ai-usage", "version": "0.1.0"]]])
    }

    private func send(_ value: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: value),
              let input else { return }
        var line = data
        line.append(10)
        do { try input.write(contentsOf: line) }
        catch { status = "Codex connection lost"; onUpdate?() }
    }

    private func receive(_ data: Data) {
        if data.isEmpty { disconnected(); return }
        buffer.append(data)
        while let newline = buffer.firstIndex(of: 10) {
            let line = buffer.prefix(upTo: newline)
            buffer.removeSubrange(...newline)
            guard let message = try? JSONSerialization.jsonObject(with: line) as? [String: Any] else { continue }
            handle(message)
        }
        if buffer.count > 1_000_000 { buffer.removeAll(); status = "Codex protocol error"; onUpdate?() }
    }

    private func handle(_ message: [String: Any]) {
        if let method = message["method"] as? String, method == "account/rateLimits/updated" {
            refresh() // Notifications can be sparse; fetch a full snapshot.
            return
        }
        guard let id = message["id"] as? Int else { return }
        if id == 1 {
            guard message["result"] != nil else { status = "Codex protocol error"; onUpdate?(); return }
            send(["method": "initialized"])
            pendingAccountID = 2
            send(["id": 2, "method": "account/read", "params": ["refreshToken": false]])
            refresh()
        } else if id == pendingAccountID {
            pendingAccountID = nil
            let result = message["result"] as? [String: Any]
            let account = result?["account"] as? [String: Any]
            accountPresent = account?["type"] as? String == "chatgpt"
            let identity = (result?["userId"] as? String) ?? (account?["email"] as? String)
            if !accountPresent || (accountKey != nil && identity != accountKey) {
                snapshot = nil
            }
            accountKey = accountPresent ? identity : nil
            if !accountPresent { status = "Sign in to Codex CLI" }
            else if snapshot == nil { status = "Loading usage" }
            onUpdate?()
            if accountPresent && snapshot == nil && pendingRateLimitID == nil { refresh() }
        } else if id == pendingRateLimitID {
            pendingRateLimitID = nil
            if let result = message["result"] as? [String: Any],
               let parsed = UsageSnapshot(result: result), accountPresent {
                if let previous = snapshot?.accountId, let current = parsed.accountId,
                   previous != current { snapshot = nil }
                snapshot = parsed
                status = "Connected"
                reconnectDelay = 2
            } else {
                if !accountPresent { snapshot = nil }
                status = pendingAccountID != nil ? "Loading account" :
                    (accountPresent ? "Usage unavailable" : "Sign in to Codex CLI")
            }
            onUpdate?()
        }
    }

    private func disconnected() {
        guard process != nil else { return }
        output?.readabilityHandler = nil
        input = nil
        output = nil
        process = nil
        pendingRateLimitID = nil
        pendingAccountID = nil
        accountPresent = false
        accountKey = nil
        snapshot = nil
        status = "Codex disconnected"
        onUpdate?()
        scheduleReconnect()
    }

    private func scheduleReconnect() {
        guard !reconnectScheduled else { return }
        reconnectScheduled = true
        let delay = reconnectDelay
        reconnectDelay = min(120, reconnectDelay * 2)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self else { return }
            self.reconnectScheduled = false
            self.connect()
        }
    }

    private func stop() {
        output?.readabilityHandler = nil
        input = nil
        output = nil
        process?.terminationHandler = nil
        if process?.isRunning == true { process?.terminate() }
        process = nil
    }
}

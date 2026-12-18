import Foundation

final class CodexUsageClient {
    private(set) var snapshot: UsageSnapshot?
    private(set) var resetCountdown: ResetCountdownSnapshot?
    private(set) var resetCountdownStale = false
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
    private var generation = 0
    private var initialized = false
    private var deadline: Timer?

    private func watchReply() {
        deadline?.invalidate()
        deadline = Timer.scheduledTimer(withTimeInterval: 25, repeats: false) { [weak self] _ in
            self?.disconnected()
        }
    }

    init(executablePath: String? = nil, enabled: Bool = true) {
        guard enabled else { status = "Offline mode"; return }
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
        guard initialized, pendingRateLimitID == nil, pendingAccountID == nil else { return }
        nextID += 1
        pendingAccountID = nextID
        watchReply()
        send(["id": nextID, "method": "account/read", "params": ["refreshToken": false]])
    }

    private func connect() {
        guard process == nil else { return }
        guard let executable else { status = "Codex CLI not found"; onUpdate?(); return }
        let server = Process()
        server.executableURL = URL(fileURLWithPath: executable)
        server.arguments = ["app-server", "--stdio"]
        let stdin = Pipe(), stdout = Pipe()
        server.standardInput = stdin
        server.standardOutput = stdout
        server.standardError = FileHandle.nullDevice
        do { try server.run() }
        catch { status = "Could not start Codex"; onUpdate?(); scheduleReconnect(); return }
        process = server
        let session = generation
        watchReply()
        input = stdin.fileHandleForWriting
        output = stdout.fileHandleForReading
        status = "Connecting"
        onUpdate?()
        stdout.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            if data.isEmpty { handle.readabilityHandler = nil }
            DispatchQueue.main.async { if self?.generation == session { self?.receive(data) } }
        }
        server.terminationHandler = { [weak self] _ in
            DispatchQueue.main.async { if self?.generation == session { self?.disconnected() } }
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
        catch { disconnected() }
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
            guard !initialized, message["result"] != nil else { disconnected(); return }
            initialized = true
            send(["method": "initialized"])
            refresh()
        } else if id == pendingAccountID {
            deadline?.invalidate()
            pendingAccountID = nil
            let result = message["result"] as? [String: Any]
            let account = result?["account"] as? [String: Any]
            accountPresent = account?["type"] as? String == "chatgpt"
            let identity = (result?["userId"] as? String) ?? (account?["email"] as? String)
            if !accountPresent || (accountKey != nil && identity != accountKey) {
                snapshot = nil
            }
            // A cached deadline may outlive a failed limits read only if
            // this is a positively matched account, never an unknown one.
            if !accountPresent || identity == nil || accountKey != identity {
                resetCountdown = nil; resetCountdownStale = false
            }
            accountKey = accountPresent ? identity : nil
            if !accountPresent { status = "Sign in to Codex CLI" }
            else if snapshot == nil { status = "Loading usage" }
            onUpdate?()
            if accountPresent {
                nextID += 1
                pendingRateLimitID = nextID
                watchReply()
                send(["id": nextID, "method": "account/rateLimits/read",
                      "params": ["excludeResetCreditDetails": true]])
            }
        } else if id == pendingRateLimitID {
            deadline?.invalidate()
            pendingRateLimitID = nil
            let result = message["result"] as? [String: Any]
            if !accountPresent { resetCountdown = nil; resetCountdownStale = false }
            else if let result, let timing = ResetCountdownSnapshot(result:result) {
                resetCountdown = timing; resetCountdownStale = false
            } else if resetCountdown != nil { resetCountdownStale = true }
            if let result, let parsed = UsageSnapshot(result: result), accountPresent {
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
        stop()
        status = "Codex disconnected"
        onUpdate?()
        scheduleReconnect()
    }

    private func scheduleReconnect() {
        guard !reconnectScheduled else { return }
        reconnectScheduled = true
        let session = generation
        let delay = reconnectDelay
        reconnectDelay = min(120, reconnectDelay * 2)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self, self.generation == session else { return }
            self.reconnectScheduled = false
            self.connect()
        }
    }

    func stop() {
        generation += 1
        initialized = false
        reconnectScheduled = false
        deadline?.invalidate()
        deadline = nil
        buffer.removeAll()
        pendingRateLimitID = nil
        pendingAccountID = nil
        accountPresent = false
        accountKey = nil
        snapshot = nil; resetCountdown = nil; resetCountdownStale = false
        output?.readabilityHandler = nil
        input = nil
        output = nil
        process?.terminationHandler = nil
        if process?.isRunning == true { process?.terminate() }
        process = nil
    }
}

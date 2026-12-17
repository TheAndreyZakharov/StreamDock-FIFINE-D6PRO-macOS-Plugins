import AppKit

/// One dialog per Media Canvas process; repeats raise the existing app.
final class PickerJob {
    private let folder: URL
    private var running: NSRunningApplication?
    private var poll: Timer?
    private var complete: ((PickerResult,URL?) -> Void)?
    private var launchPending = true

    init() throws { folder = try PickerTransfer.create() }
    deinit {
        poll?.invalidate()
        try? FileManager.default.removeItem(at:folder)
    }

    func open(at helper: URL, completion: @escaping (PickerResult,URL?) -> Void) {
        complete = completion
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        configuration.addsToRecentItems = false
        configuration.createsNewApplicationInstance = true
        configuration.arguments = [folder.path,String(ProcessInfo.processInfo.processIdentifier)]
        NSWorkspace.shared.openApplication(at:helper,configuration:configuration) { [weak self] app, error in
            DispatchQueue.main.async {
                guard let self, self.complete != nil else { return }
                self.launchPending = false
                if error != nil || app == nil { self.finish(.failed); return }
                self.running = app
            }
        }
        let start = ProcessInfo.processInfo.systemUptime
        poll = Timer.scheduledTimer(withTimeInterval:0.12,repeats:true) { [weak self] _ in
            guard let self else { return }
            if let result = PickerTransfer.receive(folder:self.folder) { self.finish(result); return }
            let elapsed = ProcessInfo.processInfo.systemUptime - start
            if (self.launchPending && elapsed > 15) || self.running?.isTerminated == true || elapsed > 600 {
                self.running?.terminate()
                self.finish(.failed)
            }
        }
        poll?.tolerance = 0.08
    }

    func raise() { running?.activate(options:[.activateAllWindows]) }

    func abandon() {
        poll?.invalidate()
        poll = nil
        complete = nil
        try? FileManager.default.removeItem(at:folder)
    }

    private func finish(_ result: PickerResult) {
        poll?.invalidate()
        poll = nil
        let then = complete
        complete = nil
        let file: URL?
        if case .selected(let name) = result { file = PickerTransfer.file(name:name,folder:folder) }
        else { file = nil }
        then?(result,file)
    }
}

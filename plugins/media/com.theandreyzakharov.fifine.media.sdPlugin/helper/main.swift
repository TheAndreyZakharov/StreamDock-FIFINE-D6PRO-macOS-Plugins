import AppKit
import Darwin

final class PickerApp: NSObject, NSApplicationDelegate {
    private var panel: NSOpenPanel?
    private var folder: URL?
    private var health: Timer?
    private var owner: pid_t?
    private var started = false
    private var finished = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        let arguments = CommandLine.arguments
        guard arguments.count == 3, let owner = Int32(arguments[2]), owner > 1,
              let folder = PickerTransfer.requestFolder(arguments[1]), ownerAlive(owner) else {
            NSApp.terminate(nil)
            return
        }
        self.folder = folder
        self.owner = owner
        let panel = NSOpenPanel()
        self.panel = panel
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = MediaImport.contentTypes
        panel.title = "Open Media for FIFINE"
        panel.prompt = "Open"
        panel.message = "Choose one image, GIF, or video for the whole canvas."
        if let downloads = FileManager.default.urls(for:.downloadsDirectory,in:.userDomainMask).first {
            panel.directoryURL = downloads
        }

        // This is a foreground Launch Services app. A background executable
        // launched by another app cannot reliably activate its own panel.
        NSApp.activate()
        presentIfActive()
        health = Timer.scheduledTimer(withTimeInterval:1,repeats:true) { [weak self] _ in
            guard let self, !self.ownerAlive(owner) || PickerTransfer.requestFolder(folder.path) == nil else { return }
            if !self.ownerAlive(owner) { try? FileManager.default.removeItem(at:folder) }
            self.finished = true
            self.health?.invalidate()
            NSApp.terminate(nil)
        }
    }

    func applicationDidBecomeActive(_ notification: Notification) { presentIfActive() }

    private func presentIfActive() {
        guard NSApp.isActive, !started, let panel, let folder else { return }
        started = true
        panel.begin { [weak self] response in
            guard let self, response == .OK, let url = panel.url else {
                self?.finish(.cancelled)
                return
            }
            let access = url.startAccessingSecurityScopedResource()
            defer { if access { url.stopAccessingSecurityScopedResource() } }
            let result = (try? PickerTransfer.stage(url,folder:folder)) ?? .failed
            self.finish(result)
        }
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        if !finished, let folder { try? PickerTransfer.send(.cancelled,folder:folder) }
        return .terminateNow
    }

    private func ownerAlive(_ pid: pid_t) -> Bool { kill(pid,0) == 0 || errno == EPERM }

    private func finish(_ result: PickerResult) {
        guard !finished else { return }
        finished = true
        health?.invalidate()
        if let folder { try? PickerTransfer.send(result,folder:folder) }
        if case .selected = result {
            // Release focus now, but cover the short handoff window if the
            // deck goes away before its consumer can remove the private copy.
            NSApp.setActivationPolicy(.prohibited)
            DispatchQueue.main.asyncAfter(deadline:.now()+0.5) { [weak self] in
                if let self, let owner = self.owner, let folder = self.folder, !self.ownerAlive(owner) {
                    try? FileManager.default.removeItem(at:folder)
                }
                NSApp.terminate(nil)
            }
        } else { NSApp.terminate(nil) }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let picker = PickerApp()
app.delegate = picker
withExtendedLifetime(picker) { app.run() }

import AppKit

// A fixed read-only script. No settings, track fields or URLs are ever interpolated.
func snapshot() -> [String:String] {
    guard ProcessInfo.processInfo.environment["FIFINE_ISOLATED_HOME"] == nil,
          !NSRunningApplication.runningApplications(withBundleIdentifier:"com.spotify.client").isEmpty else {
        return ["state":"closed"]
    }
    let source = """
    with timeout of 3 seconds
      if application id "com.spotify.client" is not running then return {"closed"}
      tell application id "com.spotify.client"
        if player state is stopped then return {"stopped"}
        set playback to "playing"
        if player state is paused then set playback to "paused"
        set song to current track
        set trackToken to id of song
        set trackTitle to name of song
        set musician to artist of song
        set coverURL to ""
        try
          set coverURL to artwork url of song
        end try
        if (id of current track) is not trackToken then return {"changed"}
        return {playback, trackToken, trackTitle, musician, coverURL}
      end tell
    end timeout
    """
    var error: NSDictionary?
    guard let reply = NSAppleScript(source:source)?.executeAndReturnError(&error), error == nil else {
        let number = error?[NSAppleScript.errorNumber] as? Int
        return ["state":number == -1743 ? "denied" : "unavailable"]
    }
    let state = reply.atIndex(1)?.stringValue?.lowercased() ?? "unavailable"
    guard reply.numberOfItems == 5 else { return ["state":state] }
    return ["state":state, "id":reply.atIndex(2)?.stringValue ?? "",
            "title":reply.atIndex(3)?.stringValue ?? "", "artist":reply.atIndex(4)?.stringValue ?? "",
            "artwork":reply.atIndex(5)?.stringValue ?? ""]
}

final class SpotifyHelper: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of:"--reply-fifo"), args.indices.contains(index+1) else {
            NSApp.terminate(nil)
            return
        }
        let path = args[index+1]
        DispatchQueue.main.async {
            SpotifyReply.send(snapshot(),to:path)
            NSApp.terminate(nil)
        }
    }
}

let app = NSApplication.shared
let delegate = SpotifyHelper()
app.delegate = delegate
withExtendedLifetime(delegate) { app.run() }

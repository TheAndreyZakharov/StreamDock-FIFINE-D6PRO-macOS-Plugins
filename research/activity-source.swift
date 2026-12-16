import AppKit
import CoreGraphics

// Use the event token for any keyboard, mouse, or tablet input. `.null` is not
// an idle-time query and can return a plausible but unrelated duration.
let anyInput = CGEventType(rawValue: UInt32.max)!
let seconds = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: anyInput)
print("idleSeconds=\(seconds)")
print("frontmostBundle=\(NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "unavailable")")

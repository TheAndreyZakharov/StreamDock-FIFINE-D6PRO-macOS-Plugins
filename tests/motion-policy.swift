import AppKit

if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion || ProcessInfo.processInfo.thermalState == .critical {
    print("--reduced")
} else if ProcessInfo.processInfo.isLowPowerModeEnabled || ProcessInfo.processInfo.thermalState == .serious {
    print("--slow")
}

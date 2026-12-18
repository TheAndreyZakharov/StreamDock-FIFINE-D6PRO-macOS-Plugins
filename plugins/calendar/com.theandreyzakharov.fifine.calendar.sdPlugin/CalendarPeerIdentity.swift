import Foundation
import Security

enum CalendarPeerIdentity {
    static func signature(at app: URL) -> String? {
        var staticCode: SecStaticCode?
        let flags = SecCSFlags()
        guard SecStaticCodeCreateWithPath(app as CFURL, flags, &staticCode) == errSecSuccess,
              let staticCode, SecStaticCodeCheckValidity(staticCode, flags, nil) == errSecSuccess else { return nil }
        var details: CFDictionary?
        guard SecCodeCopySigningInformation(staticCode, SecCSFlags(rawValue: kSecCSSigningInformation), &details) == errSecSuccess,
              let values = details as? [String: Any], let hash = values[kSecCodeInfoUnique as String] as? Data else { return nil }
        return hash.map { String(format: "%02x", $0) }.joined()
    }

    static func matches(_ pid: pid_t, executable: URL, cdHash: String) -> Bool {
        var live: SecCode?
        let attributes = [kSecGuestAttributePid as String: NSNumber(value: pid)] as CFDictionary
        let flags = SecCSFlags()
        let expression = "cdhash H\"\(cdHash)\""
        var requirement: SecRequirement?
        guard SecRequirementCreateWithString(expression as CFString, flags, &requirement) == errSecSuccess,
              let requirement,
              SecCodeCopyGuestWithAttributes(nil, attributes, flags, &live) == errSecSuccess, let live,
              SecCodeCheckValidity(live, flags, requirement) == errSecSuccess else { return false }
        var identity: SecStaticCode?
        var path: CFURL?
        guard SecCodeCopyStaticCode(live, flags, &identity) == errSecSuccess, let identity,
              SecCodeCopyPath(identity, flags, &path) == errSecSuccess, let path else { return false }
        return (path as URL).standardizedFileURL.resolvingSymlinksInPath().path ==
            executable.standardizedFileURL.resolvingSymlinksInPath().path
    }
}

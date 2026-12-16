import AppKit
import Foundation
import Security

private let service = "com.theandreyzakharov.fifine.github.token"
private let account = "primary"

func readToken() -> String? {
    var result: CFTypeRef?
    let status = SecItemCopyMatching([
        kSecClass: kSecClassGenericPassword,
        kSecAttrService: service,
        kSecAttrAccount: account,
        kSecReturnData: true,
        kSecMatchLimit: kSecMatchLimitOne
    ] as CFDictionary, &result)
    guard status == errSecSuccess, let data = result as? Data else { return nil }
    return String(data: data, encoding: .utf8)
}

func saveToken(_ token: String) -> Bool {
    let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: service, kSecAttrAccount as String: account]
    let data = Data(token.utf8)
    let update = SecItemUpdate(query as CFDictionary, [kSecValueData: data] as CFDictionary)
    if update == errSecSuccess { return true }
    guard update == errSecItemNotFound else { return false }
    var add = query
    add[kSecValueData as String] = data
    return SecItemAdd(add as CFDictionary, nil) == errSecSuccess
}

func setup() {
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    app.activate(ignoringOtherApps: true)
    let alert = NSAlert()
    alert.messageText = "Connect GitHub Contributions"
    alert.informativeText = "Paste a GitHub personal access token. It is saved in macOS Keychain and sent only to api.github.com. Use a token with read:user only if private contribution counts are needed."
    let field = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 340, height: 26))
    field.placeholderString = "Personal access token"
    alert.accessoryView = field
    alert.addButton(withTitle: "Save Token")
    alert.addButton(withTitle: "Cancel")
    guard alert.runModal() == .alertFirstButtonReturn else { print("{\"status\":\"cancelled\"}"); return }
    let token = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !token.isEmpty else { print("{\"status\":\"empty\"}"); return }
    print(saveToken(token) ? "{\"status\":\"saved\"}" : "{\"status\":\"keychainError\"}")
}

func testKeychain() {
    let testService = service + ".selftest"
    let testAccount = UUID().uuidString
    let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: testService, kSecAttrAccount as String: testAccount]
    var add = query
    add[kSecValueData as String] = Data("temporary-test".utf8)
    let added = SecItemAdd(add as CFDictionary, nil) == errSecSuccess
    var match = query
    match[kSecReturnData as String] = true
    match[kSecMatchLimit as String] = kSecMatchLimitOne
    var result: CFTypeRef?
    let read = SecItemCopyMatching(match as CFDictionary, &result) == errSecSuccess
        && result as? Data == Data("temporary-test".utf8)
    let removed = SecItemDelete(query as CFDictionary) == errSecSuccess
    print(added && read && removed ? "{\"status\":\"ok\"}" : "{\"status\":\"keychainError\"}")
}

let args = ProcessInfo.processInfo.arguments
if args.contains("--setup") { setup() }
else if args.contains("--keychain-test") { testKeychain() }
else if args.contains("--snapshot") {
    if let token = readToken(), !token.isEmpty {
        let snapshot = GitHubClient(token: token).snapshot()
        if let data = try? JSONSerialization.data(withJSONObject: snapshot, options: [.sortedKeys]),
           let value = String(data: data, encoding: .utf8) { print(value) }
    } else { print("{\"status\":\"needsAuth\"}") }
} else { print(readToken() == nil ? "{\"status\":\"needsAuth\"}" : "{\"status\":\"ready\"}") }

import AppKit
import Foundation
import Security

private let service = "com.theandreyzakharov.fifine.github.token"
private let account = "primary"

func readToken() -> (value: String, scope: String?)? {
    var result: CFTypeRef?
    let status = SecItemCopyMatching([
        kSecClass: kSecClassGenericPassword,
        kSecAttrService: service,
        kSecAttrAccount: account,
        kSecReturnData: true, kSecReturnAttributes: true,
        kSecMatchLimit: kSecMatchLimitOne
    ] as CFDictionary, &result)
    guard status == errSecSuccess, let item = result as? [String: Any],
          let data = item[kSecValueData as String] as? Data,
          let token = String(data: data, encoding: .utf8) else { return nil }
    let scope = (item[kSecAttrGeneric as String] as? Data).flatMap { String(data: $0, encoding: .utf8) }
    return (token, scope)
}

func saveToken(_ token: String) -> Bool {
    let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: service, kSecAttrAccount as String: account]
    let data = Data(token.utf8)
    // Rotate an independent cache ID atomically with the token; never store a token fingerprint on disk.
    let scope = Data(UUID().uuidString.utf8)
    let update = SecItemUpdate(query as CFDictionary, [kSecValueData: data, kSecAttrGeneric: scope] as CFDictionary)
    if update == errSecSuccess { return true }
    guard update == errSecItemNotFound else { return false }
    var add = query
    add[kSecValueData as String] = data
    add[kSecAttrGeneric as String] = scope
    return SecItemAdd(add as CFDictionary, nil) == errSecSuccess
}

func disconnect() {
    NSApplication.shared.setActivationPolicy(.accessory)
    NSApplication.shared.activate(ignoringOtherApps: true)
    let prompt = NSAlert()
    prompt.messageText = "Disconnect GitHub Contributions?"
    prompt.informativeText = "Delete this plugin’s token from macOS Keychain and remove its local contribution cache. This does not revoke the token on GitHub."
    prompt.addButton(withTitle: "Cancel")
    prompt.addButton(withTitle: "Disconnect")
    guard prompt.runModal() == .alertSecondButtonReturn else { print("{\"status\":\"cancelled\"}"); return }
    let status = SecItemDelete([kSecClass: kSecClassGenericPassword, kSecAttrService: service,
                                kSecAttrAccount: account] as CFDictionary)
    guard status == errSecSuccess || status == errSecItemNotFound else { print("{\"status\":\"keychainError\"}"); return }
    let cache = GitHubClient.defaultCache
    if FileManager.default.fileExists(atPath: cache.path) {
        do { try FileManager.default.removeItem(at: cache) }
        catch { print("{\"status\":\"cacheError\"}"); return }
    }
    print("{\"status\":\"needsAuth\"}")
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
else if args.contains("--disconnect") { disconnect() }
else if args.contains("--keychain-test") { testKeychain() }
else if args.contains("--snapshot") {
    if let token = readToken(), !token.value.isEmpty {
        let snapshot = GitHubClient(token: token.value, scope: token.scope).snapshot(includeCommits:args.contains("--commits"))
        if let data = try? JSONSerialization.data(withJSONObject: snapshot, options: [.sortedKeys]),
           let value = String(data: data, encoding: .utf8) { print(value) }
    } else { print("{\"status\":\"needsAuth\"}") }
} else { print(readToken() == nil ? "{\"status\":\"needsAuth\"}" : "{\"status\":\"ready\"}") }

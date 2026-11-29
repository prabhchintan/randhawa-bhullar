import Foundation
import Security

// The house address, kept off disk in plain form: the one thing this app
// stores about where it talks to. Not in this repository, never synced.
enum Keychain {
    private static let service = "Prabhchintan.Chintan.house"
    private static let account = "houseAddress"

    // Set from the command line (--house) for the house's own screenshots in
    // the simulator; wins over the Keychain and never persists.
    static var override: String?

    // On the Mac an ad hoc build has no data protection keychain (no team, no
    // entitlement), so the address lives in the app's defaults there; the
    // house writes it once (`defaults write Prabhchintan.Chintan houseAddress`)
    // and a --house launch remembers it (Prab, 2026-09-27 13:37: "it says no
    // house address add in settings but i don't see a settings things").
    private static let defaultsKey = "houseAddress"

    static func loadHouseAddress() -> String? {
        if let override, !override.isEmpty {
            #if targetEnvironment(macCatalyst)
            UserDefaults.standard.set(override, forKey: defaultsKey)
            #endif
            return override
        }
        #if targetEnvironment(macCatalyst)
        if let kept = UserDefaults.standard.string(forKey: defaultsKey), !kept.isEmpty { return kept }
        #endif
        return typed() ?? House.address
    }

    // The address typed in settings, which wins over the build's own. Kept
    // in a Keychain group the widget shares, so the wall on the home screen
    // asks the same house the app does; read with no group named, so an
    // item from before the group is found too.
    static func typed() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data, let address = String(data: data, encoding: .utf8),
              !address.isEmpty else { return nil }
        return address
    }

    static func saveHouseAddress(_ address: String) {
        #if targetEnvironment(macCatalyst)
        UserDefaults.standard.set(address, forKey: defaultsKey)
        #endif
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
        SecItemDelete(query as CFDictionary)
        var attributes = query
        attributes[kSecValueData as String] = Data(address.utf8)
        // After the first unlock, so a widget refresh on a locked phone and a
        // wake for a move can both read it.
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        if let sharedGroup {
            var shared = attributes
            shared[kSecAttrAccessGroup as String] = sharedGroup
            if SecItemAdd(shared as CFDictionary, nil) == errSecSuccess { return }
        }
        // A build without the entitlement keeps it to the app alone.
        SecItemAdd(attributes as CFDictionary, nil)
    }

    // The group the app and its widget both hold (keychain-access-groups in
    // each target's entitlements), lettered into the app's Info.plist with
    // the team's prefix. Nil in a build given no team.
    private static let sharedGroup: String? = {
        let word = Bundle.main.object(forInfoDictionaryKey: "ChintanKeychainGroup") as? String ?? ""
        return word.isEmpty || word.hasPrefix(".") || word.contains("$(") ? nil : word
    }()

    // The road: where the feed is read while the house is out of reach, its
    // door for marks, and the phone's own key for both, as the house named
    // them (GET /v1/feed/away). Kept here only, never in defaults, never said.
    struct Road: Codable, Equatable {
        let url: String
        let mark: String
        let token: String
    }

    private static let roadAccount = "road"

    static func loadRoad() -> Road? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: roadAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data else { return nil }
        return try? JSONDecoder().decode(Road.self, from: data)
    }

    static func saveRoad(_ road: Road) {
        guard let data = try? JSONEncoder().encode(road) else { return }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: roadAccount,
        ]
        SecItemDelete(query as CFDictionary)
        var attributes = query
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(attributes as CFDictionary, nil)
    }

    // A wake for a move comes with the phone locked more often than not, so
    // the address is readable after the first unlock, as the house's fixes
    // need; an address kept before this is moved over once, while unlocked.
    // So too into the group the widget shares: an address typed before the
    // group is saved again inside it, so it is never typed twice.
    static func keepAfterFirstUnlock() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnAttributes as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let found = item as? [String: Any] else { return }
        let group = found[kSecAttrAccessGroup as String] as? String
        let kept = found[kSecAttrAccessible as String] as? String
        let after = kSecAttrAccessibleAfterFirstUnlock as String
        guard (sharedGroup != nil && group != sharedGroup) || kept != after,
              let address = typed() else { return }
        saveHouseAddress(address)
    }
}

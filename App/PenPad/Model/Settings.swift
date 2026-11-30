import Foundation
import Security

enum ClaudeModel: String, CaseIterable, Identifiable {
    case opus = "claude-opus-5-5"
    case sonnet = "claude-sonnet-5-5"
    case haiku = "claude-haiku-5-5"

    var id: String { rawValue }
    var label: String {
        switch self {
        case .opus: return "Opus 5.5 (best teacher)"
        case .sonnet: return "Sonnet 5.5 (faster)"
        case .haiku: return "Haiku 5.5 (fastest, cheapest)"
        }
    }
    /// Server-side fallbacks exist for Opus 5.5 and Sonnet 5.5, not Haiku 5.5.
    var hasServerFallback: Bool { self != .haiku }
}

/// The handwriting styles offered in Settings: PenGPT writers that read clearly.
struct Hand: Identifiable {
    let id: String
    let label: String

    static let all = [
        Hand(id: "ip5mm", label: "Clean print"),
        Hand(id: "wsqyb", label: "Clear cursive"),
        Hand(id: "xi7dy", label: "Neat print"),
        Hand(id: "sam", label: "Sam (PenGPT's author)"),
        Hand(id: "g6h4k", label: "Round print"),
        Hand(id: "zzuj8", label: "Wide print"),
    ]
}

/// Settings keys. Views use @AppStorage with the same keys.
enum Prefs {
    static let modelKey = "model"
    static let handKey = "hand"
    static let inkSizeKey = "inkSize"
    static let autoSendKey = "autoSend"
    static let autoSendDelayKey = "autoSendDelay"
    static let speakKey = "speakReplies"
    static let fingerDrawsKey = "fingerDraws"
    static let typedKey = "typedReplies"
    static let soundsKey = "sounds"

    static func registerDefaults() {
        UserDefaults.standard.register(defaults: [
            modelKey: ClaudeModel.opus.rawValue,
            handKey: "ip5mm",
            inkSizeKey: 34.0,
            autoSendKey: true,
            autoSendDelayKey: 1.5,
            speakKey: false,
            fingerDrawsKey: false,
            typedKey: false,
            soundsKey: true,
        ])
    }

    static var d: UserDefaults { .standard }
    static var model: ClaudeModel { ClaudeModel(rawValue: d.string(forKey: modelKey) ?? "") ?? .opus }
    static var hand: String { d.string(forKey: handKey) ?? "ip5mm" }
    /// Height of one written line on screen, in points.
    static var inkSize: Double { d.double(forKey: inkSizeKey) }
    static var autoSend: Bool { d.bool(forKey: autoSendKey) }
    static var autoSendDelay: Double { d.double(forKey: autoSendDelayKey) }
    static var speak: Bool { d.bool(forKey: speakKey) }
    static var fingerDraws: Bool { d.bool(forKey: fingerDrawsKey) }
    static var typed: Bool { d.bool(forKey: typedKey) }

    static var isUITest: Bool { ProcessInfo.processInfo.arguments.contains("-uitest") }
    static var forceMock: Bool { ProcessInfo.processInfo.arguments.contains("-mockClaude") }
    /// A scripted demo for recording footage, set with the launch argument `-scene <name>`.
    static var scene: String? { isUITest ? d.string(forKey: "scene") : nil }
}

/// The API key lives in the Keychain, never in UserDefaults, files or logs.
enum Keychain {
    private static let service = "PenPad"
    private static let account = "anthropic-api-key"

    static var apiKey: String? {
        get {
            var item: CFTypeRef?
            let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service,
                                        kSecAttrAccount as String: account, kSecReturnData as String: true]
            guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess, let data = item as? Data,
                  let s = String(data: data, encoding: .utf8), !s.isEmpty else { return nil }
            return s
        }
        set {
            let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service,
                                        kSecAttrAccount as String: account]
            SecItemDelete(query as CFDictionary)
            guard let v = newValue?.trimmingCharacters(in: .whitespacesAndNewlines), !v.isEmpty else { return }
            var add = query
            add[kSecValueData as String] = Data(v.utf8)
            add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            SecItemAdd(add as CFDictionary, nil)
        }
    }
}

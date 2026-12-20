import Foundation
import Observation

enum AppLanguage: String, CaseIterable, Identifiable {
    case system, portuguese = "pt-PT", english = "en"
    var id: String { rawValue }

    /// The language actually used: the system's when it is English, otherwise Portuguese.
    var resolved: String {
        switch self {
        case .portuguese: return "pt-PT"
        case .english: return "en"
        case .system:
            let preferred = Locale.preferredLanguages.first ?? "pt-PT"
            return preferred.hasPrefix("en") ? "en" : "pt-PT"
        }
    }
}

/// Looks up interface strings in the language chosen in Settings, without restarting the app.
/// The child's content does not come through here: it is always European Portuguese.
@Observable
final class Localizer {
    /// Used only where no localizer was put in the environment, such as previews.
    static let fallback = Localizer(language: .system)

    private(set) var code: String
    @ObservationIgnored private var bundle: Bundle

    init(language: AppLanguage) {
        code = language.resolved
        bundle = Self.bundle(for: language.resolved)
    }

    func update(_ language: AppLanguage) {
        guard language.resolved != code else { return }
        code = language.resolved
        bundle = Self.bundle(for: code)
    }

    var isEnglish: Bool { code == "en" }
    var locale: Locale { Locale(identifier: isEnglish ? "en_GB" : "pt_PT") }

    func callAsFunction(_ key: String) -> String {
        _ = code
        return bundle.localizedString(forKey: key, value: key, table: nil)
    }

    func callAsFunction(_ key: String, _ arguments: CVarArg...) -> String {
        String(format: self(key), locale: locale, arguments: arguments)
    }

    private static func bundle(for code: String) -> Bundle {
        guard let path = Bundle.main.path(forResource: code, ofType: "lproj"), let bundle = Bundle(path: path) else {
            return .main
        }
        return bundle
    }
}

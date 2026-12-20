import Foundation
import LearningCore
import Observation
import SwiftUI

enum AppearanceMode: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

/// Everything the parents can change, kept in UserDefaults.
@Observable
final class AppSettings {
    @ObservationIgnored private let defaults: UserDefaults

    var language: AppLanguage { didSet { defaults.set(language.rawValue, forKey: "language") } }
    var appearance: AppearanceMode { didSet { defaults.set(appearance.rawValue, forKey: "appearance") } }
    /// The child's area stays light unless the parents let it follow the appearance above.
    var childAreaFollowsAppearance: Bool { didSet { defaults.set(childAreaFollowsAppearance, forKey: "childFollows") } }
    var letterStyle: LetterStyle { didSet { defaults.set(letterStyle.rawValue, forKey: "letterStyle") } }
    var consonantOrder: [String]? { didSet { defaults.set(consonantOrder, forKey: "consonantOrder") } }
    var activeWorlds: Set<String> { didSet { defaults.set(Array(activeWorlds).sorted(), forKey: "activeWorlds") } }
    var slowVoice: Bool { didSet { defaults.set(slowVoice, forKey: "slowVoice") } }
    var voiceVolume: Double { didSet { defaults.set(voiceVolume, forKey: "voiceVolume") } }
    var effectsVolume: Double { didSet { defaults.set(effectsVolume, forKey: "effectsVolume") } }
    /// Minutes per day, or 0 for no limit.
    var dailyLimitMinutes: Int { didSet { defaults.set(dailyLimitMinutes, forKey: "dailyLimit") } }
    var unlockAll: Bool { didSet { defaults.set(unlockAll, forKey: "unlockAll") } }
    var dyslexiaFont: Bool { didSet { defaults.set(dyslexiaFont, forKey: "dyslexiaFont") } }
    var wideSpacing: Bool { didSet { defaults.set(wideSpacing, forKey: "wideSpacing") } }
    var highContrast: Bool { didSet { defaults.set(highContrast, forKey: "highContrast") } }
    var haptics: Bool { didSet { defaults.set(haptics, forKey: "haptics") } }
    var iCloudSync: Bool { didSet { defaults.set(iCloudSync, forKey: "iCloudSync") } }
    var lastProfileID: String? { didSet { defaults.set(lastProfileID, forKey: "lastProfile") } }

    static let allWorlds: Set<String> = ["letters", "words", "stories", "maths"]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        language = AppLanguage(rawValue: defaults.string(forKey: "language") ?? "") ?? .system
        appearance = AppearanceMode(rawValue: defaults.string(forKey: "appearance") ?? "") ?? .system
        childAreaFollowsAppearance = defaults.bool(forKey: "childFollows")
        letterStyle = LetterStyle(rawValue: defaults.string(forKey: "letterStyle") ?? "") ?? .print
        consonantOrder = defaults.stringArray(forKey: "consonantOrder")
        let worlds = defaults.stringArray(forKey: "activeWorlds").map(Set.init) ?? Self.allWorlds
        activeWorlds = worlds.isEmpty ? Self.allWorlds : worlds
        slowVoice = defaults.bool(forKey: "slowVoice")
        voiceVolume = defaults.object(forKey: "voiceVolume") as? Double ?? 1
        effectsVolume = defaults.object(forKey: "effectsVolume") as? Double ?? 0.7
        dailyLimitMinutes = defaults.object(forKey: "dailyLimit") as? Int ?? 20
        unlockAll = defaults.bool(forKey: "unlockAll")
        dyslexiaFont = defaults.bool(forKey: "dyslexiaFont")
        wideSpacing = defaults.bool(forKey: "wideSpacing")
        highContrast = defaults.bool(forKey: "highContrast")
        haptics = defaults.object(forKey: "haptics") as? Bool ?? true
        iCloudSync = defaults.bool(forKey: "iCloudSync")
        lastProfileID = defaults.string(forKey: "lastProfile")
    }

    var dailyLimit: DailyLimit { DailyLimit(minutes: dailyLimitMinutes > 0 ? dailyLimitMinutes : nil) }

    /// The colour scheme of the parents' area.
    var parentScheme: ColorScheme? { appearance.colorScheme }

    /// The colour scheme of the child's area: light, unless the parents chose otherwise.
    var childScheme: ColorScheme? { childAreaFollowsAppearance ? appearance.colorScheme : .light }

    func theme(for scheme: ColorScheme) -> Theme {
        Theme(isDark: scheme == .dark, highContrast: highContrast, dyslexiaFont: dyslexiaFont, wideSpacing: wideSpacing)
    }
}

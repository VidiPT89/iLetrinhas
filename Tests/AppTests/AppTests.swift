import ContentKit
import Foundation
@testable import iLetrinhas
import LearningCore
import SwiftData
import SwiftUI
import Testing
import UIKit

/// Builds an app model on an empty in-memory database with its own settings.
func makeApp(clock: ManualClock = ManualClock()) -> AppModel {
    let suite = "tests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite) ?? .standard
    defaults.removePersistentDomain(forName: suite)
    let container = Database.makeContainer(inMemory: true).container
    return AppModel(container: container, databaseFailed: false, options: LaunchOptions(arguments: ["-uiTesting", "-skipSplash"]),
                    settings: AppSettings(defaults: defaults), clock: clock)
}

/// The answer that is right for an exercise.
func rightAnswer(for interaction: Interaction) -> Answer {
    switch interaction {
    case .acknowledge: return .acknowledged
    case let .choice(_, correct): return .choice(correct)
    case let .order(_, solution, _): return .order(solution)
    case .trace: return .traced(accurate: true)
    case let .tapCount(target, _, _): return .count(target)
    case let .pay(target, wallet): return .paid(PayAnswerView.exactChange(for: target, from: wallet).map { wallet[$0] })
    case .pairs: return .pairs(mistakes: 0)
    case let .numberPad(answer): return .number(answer)
    case .story: return .storyFinished
    }
}

@Suite struct SettingsTests {
    @Test func defaultsAreSafeForChildren() {
        let app = makeApp()
        #expect(app.settings.language == .system)
        #expect(app.settings.appearance == .system)
        #expect(app.settings.childScheme == .light)
        #expect(app.settings.parentScheme == nil)
        #expect(app.settings.dailyLimitMinutes == 20)
        #expect(app.settings.letterStyle == .print)
        #expect(!app.settings.iCloudSync)
        #expect(!app.settings.unlockAll)
        #expect(app.settings.activeWorlds == AppSettings.allWorlds)
    }

    @Test func settingsSurviveARestart() {
        let suite = "tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        let first = AppSettings(defaults: defaults)
        first.language = .english
        first.appearance = .dark
        first.letterStyle = .cursive
        first.dailyLimitMinutes = 0
        first.consonantOrder = ["m", "p"]
        let second = AppSettings(defaults: defaults)
        #expect(second.language == .english)
        #expect(second.appearance == .dark)
        #expect(second.parentScheme == .dark)
        #expect(second.childScheme == .light)
        #expect(second.letterStyle == .cursive)
        #expect(second.dailyLimit.minutes == nil)
        #expect(second.consonantOrder == ["m", "p"])
        defaults.removePersistentDomain(forName: suite)
    }

    @Test func childAreaFollowsAppearanceOnlyWhenAsked() {
        let app = makeApp()
        app.settings.appearance = .dark
        #expect(app.settings.childScheme == .light)
        app.settings.childAreaFollowsAppearance = true
        #expect(app.settings.childScheme == .dark)
    }

    @Test func languageSwitchesWithoutRestart() {
        let localizer = Localizer(language: .portuguese)
        #expect(localizer("parents.title") == "Área dos pais")
        #expect(localizer("settings.limit.minutes", 20) == "20 minutos")
        localizer.update(.english)
        #expect(localizer("parents.title") == "Parents' area")
        #expect(localizer("gate.question", "seven", "eight") == "What is seven times eight?")
        #expect(localizer.isEnglish)
    }

    @Test func everyInterfaceKeyExistsInBothLanguages() {
        let keys = ["common.cancel", "gate.title", "gate.hint", "gate.wrong", "parents.tab.progress", "parents.tab.settings",
                    "parents.tab.about", "settings.language", "settings.appearance", "settings.dark", "settings.light",
                    "settings.system", "about.privacy.body", "insight.nothing", "progress.reset", "settings.noVoice"]
        for language in [AppLanguage.portuguese, .english] {
            let localizer = Localizer(language: language)
            for key in keys { #expect(localizer(key) != key, "\(key) is missing in \(language.rawValue)") }
        }
    }

    @Test func letterOrderChosenByParentsReachesTheCurriculum() {
        let app = makeApp()
        let standard = app.curriculum.consonantOrder
        app.settings.consonantOrder = Array(standard.reversed())
        app.applySettings()
        #expect(app.curriculum.consonantOrder == Array(standard.reversed()))
        app.settings.consonantOrder = nil
        app.applySettings()
        #expect(app.curriculum.consonantOrder == standard)
    }
}

@Suite struct DesignTests {
    private func luminance(_ color: Color) -> Double {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        func linear(_ value: CGFloat) -> Double {
            let v = Double(value)
            return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }

    private func contrast(_ a: Color, _ b: Color) -> Double {
        let first = luminance(a), second = luminance(b)
        return (max(first, second) + 0.05) / (min(first, second) + 0.05)
    }

    @Test(arguments: [false, true], [false, true])
    func textMeetsContrastAA(dark: Bool, highContrast: Bool) {
        let theme = Theme(isDark: dark, highContrast: highContrast, dyslexiaFont: false, wideSpacing: false)
        #expect(contrast(theme.ink, theme.background) >= 7)
        #expect(contrast(theme.ink, theme.surface) >= 7)
        #expect(contrast(theme.inkSoft, theme.surface) >= 4.5)
        #expect(contrast(theme.inkSoft, theme.background) >= 4.5)
        #expect(contrast(.white, theme.brandDeep) >= 4.5)
        #expect(contrast(theme.success, theme.successSoft) >= 3)
        #expect(contrast(theme.retry, theme.retrySoft) >= 3)
    }

    @Test func bundledFontsAreRegistered() {
        for name in ["Andika", "Andika-Bold", "OpenDyslexic-Regular", "OpenDyslexic-Bold"] {
            #expect(UIFont(name: name, size: 20) != nil, "\(name) is not registered")
        }
    }

    @Test func contentIsBundledWithTheApp() throws {
        let directory = try #require(ContentLoader.bundledDirectory(in: .main))
        let library = try ContentLoader.load(from: directory)
        #expect(library.words.count >= 300)
        #expect(library.stories.count >= 12)
        #expect(library.glyphSets[.print] != nil)
        #expect(library.glyphSets[.cursive] != nil)
    }

    @Test func voiceIsEuropeanPortugueseOrSilent() {
        #expect(SpeechAudioProvider.language == "pt-PT")
        if let voice = SpeechAudioProvider.voice { #expect(voice.language == "pt-PT") }
    }
}

@Suite struct ProgressStoreTests {
    @Test func atMostFourProfiles() {
        let app = makeApp()
        for index in 0 ..< 6 { app.store.createProfile(nickname: "C\(index)", avatar: "🦊") }
        #expect(app.store.profiles().count == Database.maxProfiles)
    }

    @Test func nicknameIsTrimmedAndShort() {
        let app = makeApp()
        app.createProfile(nickname: "   Maria Francisca Antónia   ", avatar: "🐰")
        #expect(app.profile?.nickname == "Maria Franci")
        #expect(app.route == .map)
    }

    @Test func aFullSessionIsRecordedAndRewarded() throws {
        let clock = ManualClock()
        let app = makeApp(clock: clock)
        app.createProfile(nickname: "Rita", avatar: "🦊")
        let unit = try #require(app.nextUnit)
        app.start(unit)
        let session = try #require(app.session)
        var guardCount = 0
        while session.phase != .finished, guardCount < 60 {
            guardCount += 1
            let exercise = try #require(session.exercise)
            clock.advance(seconds: 20)
            session.submit(rightAnswer(for: exercise.interaction))
            if session.phase == .correct { session.next() }
        }
        #expect(session.phase == .finished)
        #expect(session.summary.stars == 3)
        #expect(session.sticker != nil)
        #expect(app.ownedStickers.count == 1)
        let profile = try #require(app.profile)
        #expect(profile.sessions.count == 1)
        #expect(app.secondsPlayedToday >= 200)
        #expect(!profile.mastery.isEmpty)
        #expect(profile.lastWorld == unit.worldID)
        app.endSession()
        #expect(app.session == nil)
        // The progress is still there when the profile is opened again.
        app.showProfiles()
        app.select(profile)
        #expect(app.book.records.count == profile.mastery.count)
    }

    @Test func mistakesGiveAHintThenTheAnswer() throws {
        let app = makeApp()
        app.createProfile(nickname: "Rui", avatar: "🐻")
        app.start(try #require(app.nextUnit))
        let session = try #require(app.session)
        while session.exercise?.interaction.isOpenEnded == true {
            session.submit(rightAnswer(for: try #require(session.exercise).interaction))
        }
        session.askForHelp()
        #expect(session.phase == .asking)
        #expect(session.hinted)
        session.askForHelp()
        #expect(session.phase == .revealed)
        let item = try #require(session.exercise).item
        #expect(app.book[item].wrongCount == 1)
    }

    @Test func dailyLimitStopsNewSessions() throws {
        let clock = ManualClock()
        let app = makeApp(clock: clock)
        app.createProfile(nickname: "Rita", avatar: "🦊")
        let profile = try #require(app.profile)
        let unit = try #require(app.nextUnit)
        let summary = SessionSummary(total: 12, firstTry: 12, hinted: 0, revealed: 0)
        clock.advance(seconds: 11 * 60)
        app.store.logSession(for: profile, started: clock.now.addingTimeInterval(-11 * 60), summary: summary, unit: unit)
        app.reloadProgress()
        #expect(!app.dailyLimitReached)
        clock.advance(seconds: 11 * 60)
        app.store.logSession(for: profile, started: clock.now.addingTimeInterval(-10 * 60), summary: summary, unit: unit)
        app.reloadProgress()
        #expect(app.dailyLimitReached)
        #expect(abs(app.secondsPlayedToday - 21 * 60) < 1)
        app.start(unit)
        #expect(app.session == nil)
        app.settings.dailyLimitMinutes = 0
        #expect(!app.dailyLimitReached)
        clock.advance(days: 1)
        app.settings.dailyLimitMinutes = 20
        app.reloadProgress()
        #expect(!app.dailyLimitReached)
        #expect(app.store.minutesPerDay(for: profile, days: 7).count == 7)
    }

    @Test func anAppLeftOpenDoesNotUseUpTheDay() throws {
        let clock = ManualClock()
        let app = makeApp(clock: clock)
        app.createProfile(nickname: "Rita", avatar: "🦊")
        let profile = try #require(app.profile)
        let started = clock.now
        clock.advance(seconds: 3 * 3600)
        app.store.logSession(for: profile, started: started, summary: SessionSummary(total: 3, firstTry: 3, hinted: 0, revealed: 0),
                             unit: try #require(app.nextUnit))
        #expect(app.store.secondsPlayed(by: profile, on: started) == ProgressStore.longestSession)
    }

    @Test func leavingTheAppLocksTheParentsAreaAgain() {
        let app = makeApp()
        app.askForParents()
        app.gatePassed()
        #expect(app.parentsOpen)
        app.leftTheApp()
        #expect(!app.parentsOpen)
        app.askForParents()
        app.leftTheApp()
        #expect(!app.gateOpen)
    }

    @Test func resetClearsProgressButKeepsTheProfile() throws {
        let app = makeApp()
        app.createProfile(nickname: "Rita", avatar: "🦊")
        let profile = try #require(app.profile)
        let scheduler = LeitnerScheduler(clock: app.clock)
        app.store.write(scheduler.apply(.correct, to: MasteryRecord(item: ItemID("letter:a"))), for: profile)
        app.store.award("s1", to: profile)
        #expect(!app.store.award("s1", to: profile))
        app.store.save()
        app.resetProgress(of: profile)
        #expect(profile.mastery.isEmpty)
        #expect(profile.stickers.isEmpty)
        #expect(app.store.profiles().count == 1)
        #expect(app.book.records.isEmpty)
    }

    @Test func parentalGateGuardsTheParentsArea() {
        let app = makeApp()
        app.askForParents()
        #expect(app.gateOpen)
        #expect(!app.parentsOpen)
        app.gatePassed()
        #expect(app.parentsOpen)
        #expect(!app.gateOpen)
        app.closeParents()
        app.gatePassed()
        #expect(!app.parentsOpen)
    }
}

@Suite struct HelperTests {
    @Test func storyWordsKeepTheirPlaceInTheText() {
        let text = "A Rita viu o mar. O mar é azul!"
        let words = StoryWords(text: text)
        #expect(words.words.map(\.text) == ["A", "Rita", "viu", "o", "mar.", "O", "mar", "é", "azul!"])
        #expect(words.words[4].spoken == "mar")
        #expect(words.words[6].range.location > words.words[4].range.location)
        for word in words.words { #expect((text as NSString).substring(with: word.range) == word.text) }
    }

    @Test func exactChangeAddsUp() {
        let wallet = [200, 100, 50, 20, 20, 10, 5]
        for target in [5, 70, 135, 385] {
            let picked = PayAnswerView.exactChange(for: target, from: wallet)
            #expect(picked.reduce(0) { $0 + wallet[$1] } == target)
        }
        #expect(PayAnswerView.exactChange(for: 3, from: wallet).isEmpty)
    }

    @Test(arguments: [CGSize(width: 320, height: 240), CGSize(width: 900, height: 500), CGSize(width: 300, height: 700)])
    func tracingMapsTheFingerOntoTheLetter(size: CGSize) {
        let frame = TraceFrame(size: size, glyphWidth: 48)
        for point in [TracePoint(x: 0, y: 15), TracePoint(x: 48, y: 95), TracePoint(x: 24, y: 45)] {
            let screen = frame.viewPoint(point)
            #expect(screen.x >= 0 && screen.x <= size.width)
            #expect(screen.y >= 0 && screen.y <= size.height)
            let back = frame.glyphPoint(screen)
            #expect(abs(back.x - point.x) < 0.001 && abs(back.y - point.y) < 0.001)
        }
    }

    @Test func numbersWithTwoDigitsAreTracedSideBySide() throws {
        let app = makeApp()
        let one = try #require(app.library.glyph("1", style: .print))
        let two = try #require(app.library.glyph("2", style: .print))
        let both = TraceGlyph.make("12", library: app.library, style: .cursive)
        #expect(both.strokes.count == one.strokes.count + two.strokes.count)
        #expect(both.width == one.width + two.width)
        #expect(TraceTracker(glyph: both).strokes.count == both.strokes.count)
        #expect(TraceGlyph.make("a", library: app.library, style: .cursive) == app.library.glyph("a", style: .cursive))
    }
}

/// A stand-in for iCloud that lives in memory.
final class FakeCloud: KeyValueCloud {
    var storage: [String: Data] = [:]
    func data(forKey key: String) -> Data? { storage[key] }
    func set(_ value: Data?, forKey key: String) { storage[key] = value }
    var allKeys: [String] { Array(storage.keys) }
    func synchronize() -> Bool { true }
}

@Suite struct CloudSyncTests {
    @Test func theMostRecentPracticeWins() {
        let old = Date(timeIntervalSince1970: 1000), new = Date(timeIntervalSince1970: 2000)
        let id = UUID()
        let local = CloudProfile(id: id, nickname: "Rita", avatar: "🦊", createdAt: old, records: [
            MasteryRecord(item: ItemID("letter:a"), box: 1, lastSeen: old),
            MasteryRecord(item: ItemID("letter:e"), box: 4, lastSeen: new),
        ], stickers: ["s1"])
        let remote = CloudProfile(id: id, nickname: "Rita", avatar: "🦊", createdAt: old, records: [
            MasteryRecord(item: ItemID("letter:a"), box: 3, lastSeen: new),
            MasteryRecord(item: ItemID("letter:e"), box: 1, lastSeen: old),
            MasteryRecord(item: ItemID("letter:i"), box: 2, lastSeen: old),
        ], stickers: ["s2"])
        let merged = CloudSync.merge(local, remote)
        #expect(merged.records.map(\.box) == [3, 4, 2])
        #expect(merged.stickers == ["s1", "s2"])
    }

    @Test func progressTravelsThroughTheCloudOnlyWhenTurnedOn() throws {
        let cloud = FakeCloud()
        let first = makeApp()
        first.createProfile(nickname: "Rita", avatar: "🦊")
        let profile = try #require(first.profile)
        first.store.write(LeitnerScheduler(clock: first.clock).apply(.correct, to: MasteryRecord(item: ItemID("letter:a"))), for: profile)
        first.store.save()

        let sync = CloudSync(cloud: cloud)
        #expect(sync.pull().isEmpty)
        sync.push(first.store.profiles().map(first.store.snapshot(of:)))
        #expect(cloud.storage.count == 1)

        let second = makeApp()
        second.store.absorb(sync.pull())
        let arrived = try #require(second.store.profiles().first)
        #expect(arrived.id == profile.id)
        #expect(arrived.nickname == "Rita")
        #expect(second.store.book(for: arrived)[ItemID("letter:a")].box == first.store.book(for: profile)[ItemID("letter:a")].box)

        // Off by default: nothing is written without the parents' consent.
        let untouched = FakeCloud()
        first.syncWithCloud(untouched)
        #expect(untouched.storage.isEmpty)
        first.settings.iCloudSync = true
        first.syncWithCloud(untouched)
        #expect(untouched.storage.count == 1)
    }
}

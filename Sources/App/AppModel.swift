import ContentKit
import Foundation
import LearningCore
import Observation
import SwiftData
import SwiftUI

/// How the app was launched. Interface tests pass arguments to start from a known state.
struct LaunchOptions {
    var uiTesting = false
    /// True while the unit tests are hosted by the app.
    var hostingTests = false
    var skipSplash = false
    /// Keeps the opening on screen until it is tapped.
    var holdSplash = false
    /// Opens this unit as soon as the map is reached.
    var unitToOpen: String?
    var seededProfile = false
    var fixedSeed: UInt64?

    init(arguments: [String] = ProcessInfo.processInfo.arguments) {
        uiTesting = arguments.contains("-uiTesting")
        skipSplash = arguments.contains("-skipSplash")
        seededProfile = arguments.contains("-seedProfile")
        holdSplash = arguments.contains("-holdSplash")
        if let index = arguments.firstIndex(of: "-unit"), arguments.indices.contains(index + 1) {
            unitToOpen = arguments[index + 1]
        }
        hostingTests = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
        if uiTesting { fixedSeed = 7 }
    }
}

enum AppRoute: Equatable {
    case splash, profiles, map
}

/// The state of the whole app.
@Observable
final class AppModel {
    let library: ContentLibrary
    let settings: AppSettings
    let localizer: Localizer
    let audio: AudioDirector
    let effects = SoundEffects()
    let haptics = Haptics()
    let store: ProgressStore
    let clock: any LearningClock
    let options: LaunchOptions
    let databaseFailed: Bool

    private(set) var curriculum: Curriculum
    private(set) var profile: ChildProfile?
    private(set) var book = MasteryBook()
    var route: AppRoute
    /// The session on screen, if any.
    var session: SessionModel?
    /// True while the parental gate is on screen, waiting for an adult.
    var gateOpen = false
    var parentsOpen = false
    var albumOpen = false
    /// Bumped whenever progress changes, so screens that read the database refresh.
    private(set) var progressVersion = 0

    init(container: ModelContainer, databaseFailed: Bool, options: LaunchOptions = LaunchOptions(),
         settings: AppSettings = AppSettings(), clock: any LearningClock = SystemClock()) {
        guard let directory = ContentLoader.bundledDirectory(in: .main),
              let library = try? ContentLoader.load(from: directory) else {
            fatalError("The content bundled with the app could not be read.")
        }
        self.library = library
        self.settings = settings
        self.clock = clock
        self.options = options
        self.databaseFailed = databaseFailed
        localizer = Localizer(language: settings.language)
        audio = AudioDirector(library: library)
        store = ProgressStore(container: container, clock: clock)
        curriculum = Curriculum(library: library, consonantOrder: settings.consonantOrder)
        route = options.skipSplash ? .profiles : .splash
        audio.muted = options.uiTesting
        effects.muted = options.uiTesting
        applySettings()

        if options.seededProfile, store.profiles().isEmpty {
            store.createProfile(nickname: "Rita", avatar: "🦊")
        }
        syncWithCloud()
        if options.skipSplash { enterAfterSplash() }
        if let wanted = options.unitToOpen, let unit = curriculum.unit(wanted), profile != nil { start(unit) }
    }

    // MARK: Settings

    /// Pushes the settings into the services that depend on them.
    func applySettings() {
        localizer.update(settings.language)
        audio.slow = settings.slowVoice
        audio.volume = Float(settings.voiceVolume)
        effects.volume = Float(settings.effectsVolume)
        haptics.enabled = settings.haptics
        if curriculum.consonantOrder != Curriculum.sanitised(settings.consonantOrder, default: library.curriculum.consonantOrder) {
            curriculum = Curriculum(library: library, consonantOrder: settings.consonantOrder)
        }
    }

    /// Child-facing interface text, always European Portuguese, from the content files.
    func childText(_ key: String) -> String {
        library.prompts.prompts[key] ?? key
    }

    // MARK: Profiles

    func enterAfterSplash() {
        let profiles = store.profiles()
        if profiles.count == 1, let only = profiles.first {
            select(only)
        } else if let last = settings.lastProfileID, let known = profiles.first(where: { $0.id.uuidString == last }) {
            select(known)
        } else {
            route = .profiles
        }
    }

    func select(_ profile: ChildProfile) {
        self.profile = profile
        book = store.book(for: profile)
        settings.lastProfileID = profile.id.uuidString
        route = .map
        progressVersion += 1
    }

    func showProfiles() {
        audio.stop()
        route = .profiles
    }

    func createProfile(nickname: String, avatar: String) {
        let trimmed = String(nickname.trimmingCharacters(in: .whitespacesAndNewlines).prefix(12))
        guard let profile = store.createProfile(nickname: trimmed.isEmpty ? avatar : trimmed, avatar: avatar) else { return }
        select(profile)
    }

    func delete(_ profile: ChildProfile) {
        if profile.id == self.profile?.id {
            self.profile = nil
            book = MasteryBook()
            settings.lastProfileID = nil
        }
        store.delete(profile)
        progressVersion += 1
    }

    func resetProgress(of profile: ChildProfile) {
        store.resetProgress(of: profile)
        if profile.id == self.profile?.id { book = MasteryBook() }
        progressVersion += 1
    }

    // MARK: Parents

    /// Asks for the parental gate before opening the parents' area.
    func askForParents() {
        audio.stop()
        gateOpen = true
    }

    /// Called when an adult solved the gate.
    func gatePassed() {
        guard gateOpen else { return }
        gateOpen = false
        parentsOpen = true
    }

    /// The app went to the background: stop talking and lock the parents' area again.
    func leftTheApp() {
        audio.stop()
        gateOpen = false
        if parentsOpen { closeParents() }
        store.save()
    }

    func closeParents() {
        parentsOpen = false
        applySettings()
        reloadProgress()
    }

    /// Reads the current child's progress again, after something changed it from outside a session.
    func reloadProgress() {
        if let profile { book = store.book(for: profile) }
        progressVersion += 1
    }

    // MARK: Path

    var activeWorlds: [LearningWorld] {
        curriculum.worlds.filter { settings.activeWorlds.contains($0.id) }
    }

    /// Where the big "Continue" button leads.
    var nextUnit: LearningUnit? {
        curriculum.nextStep(book: book, activeWorlds: settings.activeWorlds, lastWorld: profile?.lastWorld)
    }

    func isUnlocked(_ unit: LearningUnit) -> Bool {
        curriculum.isUnlocked(unit, in: book, unlockAll: settings.unlockAll)
    }

    var secondsPlayedToday: TimeInterval {
        _ = progressVersion
        guard let profile else { return 0 }
        return store.secondsPlayed(by: profile, on: clock.now)
    }

    var dailyLimitReached: Bool {
        settings.dailyLimit.isReached(secondsPlayedToday: secondsPlayedToday)
    }

    // MARK: Sessions

    /// Starts a session on a unit, unless today's time is used up.
    func start(_ unit: LearningUnit) {
        guard session == nil, !dailyLimitReached, let model = makeSession(for: unit) else { return }
        effects.play(.pop)
        session = model
        model.speakPrompt()
    }

    func endSession() {
        session?.leave()
        session = nil
        progressVersion += 1
    }

    func makeSession(for unit: LearningUnit) -> SessionModel? {
        guard let profile else { return nil }
        var rng = options.fixedSeed.map { SeededGenerator(seed: $0) } ?? SeededGenerator()
        let planner = SessionPlanner(library: library, curriculum: curriculum, clock: clock)
        let plan = planner.plan(unit: unit, book: book, difficulty: profile.difficulty,
                                activeWorlds: settings.activeWorlds, using: &rng)
        guard !plan.exercises.isEmpty else { return nil }
        return SessionModel(app: self, unit: unit, plan: plan)
    }

    /// Records the result of one exercise as soon as it is known, so nothing is lost if the app is closed.
    func record(_ result: SessionEngine.Result) {
        guard let profile else { return }
        let scheduler = LeitnerScheduler(clock: clock)
        let updated = scheduler.apply(result.outcome, to: book[result.exercise.item], kind: result.exercise.kind.rawValue)
        book.update(updated)
        store.write(updated, for: profile)
        store.save()
        if result.outcome != .seen {
            var tracker = profile.difficulty
            tracker.record(firstTry: result.outcome == .correct)
            profile.difficulty = tracker
        }
    }

    /// Closes a session: logs the time, and hands out a sticker for the album.
    func finishSession(_ session: SessionModel) -> StickerEntry? {
        guard let profile else { return nil }
        store.logSession(for: profile, started: session.started, summary: session.summary, unit: session.unit)
        let owned = store.ownedStickers(of: profile)
        let sticker = nextSticker(owned: owned)
        if let sticker { store.award(sticker.id, to: profile) }
        progressVersion += 1
        syncWithCloud()
        return sticker
    }

    /// Stickers come one from each group in turn, so the album fills evenly.
    private func nextSticker(owned: Set<String>) -> StickerEntry? {
        let groups = library.stickers.groups.map(\.id)
        let missing = library.stickers.stickers.filter { !owned.contains($0.id) }
        guard !missing.isEmpty, !groups.isEmpty else { return nil }
        for offset in 0 ..< groups.count {
            let group = groups[(owned.count + offset) % groups.count]
            if let sticker = missing.first(where: { $0.group == group }) { return sticker }
        }
        return missing.first
    }

    var ownedStickers: Set<String> {
        _ = progressVersion
        return profile.map(store.ownedStickers(of:)) ?? []
    }
}

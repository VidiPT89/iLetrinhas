import Foundation
import LearningCore
import SwiftData

@Model
final class ChildProfile {
    @Attribute(.unique) var id: UUID
    var nickname: String
    var avatar: String
    var createdAt: Date
    var lastWorld: String?
    var difficultyLevel: Int
    var difficultyRecent: [Bool]
    @Relationship(deleteRule: .cascade, inverse: \MasteryEntry.profile) var mastery: [MasteryEntry] = []
    @Relationship(deleteRule: .cascade, inverse: \SessionLog.profile) var sessions: [SessionLog] = []
    @Relationship(deleteRule: .cascade, inverse: \StickerAward.profile) var stickers: [StickerAward] = []

    init(nickname: String, avatar: String, createdAt: Date = Date()) {
        id = UUID()
        self.nickname = nickname
        self.avatar = avatar
        self.createdAt = createdAt
        difficultyLevel = 2
        difficultyRecent = []
    }

    var difficulty: DifficultyTracker {
        get { DifficultyTracker(level: difficultyLevel, recent: difficultyRecent) }
        set {
            difficultyLevel = newValue.level
            difficultyRecent = newValue.recent
        }
    }
}

@Model
final class MasteryEntry {
    var item: String
    var box: Int
    var due: Date
    var lastSeen: Date?
    var correctCount: Int
    var wrongCount: Int
    var lastKind: String?
    var profile: ChildProfile?

    init(record: MasteryRecord, profile: ChildProfile) {
        item = record.item.raw
        box = record.box
        due = record.due
        lastSeen = record.lastSeen
        correctCount = record.correctCount
        wrongCount = record.wrongCount
        lastKind = record.lastKind
        self.profile = profile
    }

    var record: MasteryRecord {
        MasteryRecord(item: ItemID(item), box: box, due: due, lastSeen: lastSeen, correctCount: correctCount,
                      wrongCount: wrongCount, lastKind: lastKind)
    }

    func update(from record: MasteryRecord) {
        box = record.box
        due = record.due
        lastSeen = record.lastSeen
        correctCount = record.correctCount
        wrongCount = record.wrongCount
        lastKind = record.lastKind
    }
}

@Model
final class SessionLog {
    var date: Date
    var seconds: Double
    var total: Int
    var firstTry: Int
    var world: String
    var unit: String
    var profile: ChildProfile?

    init(date: Date, seconds: Double, total: Int, firstTry: Int, world: String, unit: String, profile: ChildProfile) {
        self.date = date
        self.seconds = seconds
        self.total = total
        self.firstTry = firstTry
        self.world = world
        self.unit = unit
        self.profile = profile
    }
}

@Model
final class StickerAward {
    var stickerID: String
    var date: Date
    var profile: ChildProfile?

    init(stickerID: String, date: Date, profile: ChildProfile) {
        self.stickerID = stickerID
        self.date = date
        self.profile = profile
    }
}

/// Opens the database. If the file cannot be opened the app still runs, with a store in memory,
/// and the original file is left untouched.
enum Database {
    static let maxProfiles = 4
    static let schema = Schema([ChildProfile.self, MasteryEntry.self, SessionLog.self, StickerAward.self])

    static func makeContainer(inMemory: Bool) -> (container: ModelContainer, failed: Bool) {
        if !inMemory, let container = try? ModelContainer(
            for: schema, configurations: ModelConfiguration("iLetrinhas", schema: schema, cloudKitDatabase: .none)) {
            return (container, false)
        }
        do {
            let memory = ModelConfiguration("iLetrinhas-memory", schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
            return (try ModelContainer(for: schema, configurations: memory), !inMemory)
        } catch {
            fatalError("No store could be created: \(error)")
        }
    }
}

/// All reads and writes of a child's progress.
final class ProgressStore {
    /// Kept alive here: a context stops working once its container is gone.
    private let container: ModelContainer
    let context: ModelContext
    let clock: any LearningClock

    init(container: ModelContainer, clock: any LearningClock) {
        self.container = container
        context = container.mainContext
        self.clock = clock
    }

    /// No session of a dozen exercises lasts longer than this.
    static let longestSession: TimeInterval = 15 * 60

    func profiles() -> [ChildProfile] {
        (try? context.fetch(FetchDescriptor<ChildProfile>(sortBy: [SortDescriptor(\.createdAt)]))) ?? []
    }

    @discardableResult
    func createProfile(nickname: String, avatar: String) -> ChildProfile? {
        guard profiles().count < Database.maxProfiles else { return nil }
        let profile = ChildProfile(nickname: nickname, avatar: avatar, createdAt: clock.now)
        context.insert(profile)
        save()
        return profile
    }

    func delete(_ profile: ChildProfile) {
        context.delete(profile)
        save()
    }

    func book(for profile: ChildProfile) -> MasteryBook {
        MasteryBook(records: profile.mastery.map(\.record))
    }

    func write(_ record: MasteryRecord, for profile: ChildProfile) {
        if let entry = profile.mastery.first(where: { $0.item == record.item.raw }) {
            entry.update(from: record)
        } else {
            context.insert(MasteryEntry(record: record, profile: profile))
        }
    }

    func logSession(for profile: ChildProfile, started: Date, summary: SessionSummary, unit: LearningUnit) {
        // Time with the app left open and nobody playing does not count against the daily limit.
        let seconds = Swift.min(Swift.max(0, clock.now.timeIntervalSince(started)), Self.longestSession)
        context.insert(SessionLog(date: started, seconds: seconds, total: summary.total, firstTry: summary.firstTry,
                                  world: unit.worldID, unit: unit.id, profile: profile))
        profile.lastWorld = unit.worldID
        save()
    }

    func secondsPlayed(by profile: ChildProfile, on day: Date) -> TimeInterval {
        let start = DailyLimit.day(of: day)
        let end = start.addingTimeInterval(86_400)
        return profile.sessions.filter { $0.date >= start && $0.date < end }.reduce(0) { $0 + $1.seconds }
    }

    /// Minutes played on each of the last `days` days, oldest first.
    func minutesPerDay(for profile: ChildProfile, days: Int) -> [(day: Date, minutes: Double)] {
        let today = DailyLimit.day(of: clock.now)
        return (0 ..< days).reversed().compactMap { offset in
            guard let day = Calendar.current.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return (day, secondsPlayed(by: profile, on: day) / 60)
        }
    }

    func ownedStickers(of profile: ChildProfile) -> Set<String> {
        Set(profile.stickers.map(\.stickerID))
    }

    @discardableResult
    func award(_ stickerID: String, to profile: ChildProfile) -> Bool {
        guard !ownedStickers(of: profile).contains(stickerID) else { return false }
        context.insert(StickerAward(stickerID: stickerID, date: clock.now, profile: profile))
        save()
        return true
    }

    func resetProgress(of profile: ChildProfile) {
        for entry in profile.mastery { context.delete(entry) }
        for session in profile.sessions { context.delete(session) }
        for sticker in profile.stickers { context.delete(sticker) }
        profile.lastWorld = nil
        profile.difficulty = DifficultyTracker()
        save()
    }

    func save() {
        try? context.save()
    }
}

import Foundation

/// How an exercise ended for the item it was about.
public enum Outcome: String, Codable, Sendable {
    /// Right at the first attempt.
    case correct
    /// Right after one hint.
    case hinted
    /// The answer had to be shown.
    case revealed
    /// Only listened or looked, nothing to get right or wrong.
    case seen
}

/// What is known about one item for one child.
public struct MasteryRecord: Codable, Sendable, Hashable {
    public var item: ItemID
    /// Leitner box: 0 is new, 1 to 5 are the five levels.
    public var box: Int
    public var due: Date
    public var lastSeen: Date?
    public var correctCount: Int
    public var wrongCount: Int
    public var lastKind: String?

    public init(item: ItemID, box: Int = 0, due: Date = .distantPast, lastSeen: Date? = nil,
                correctCount: Int = 0, wrongCount: Int = 0, lastKind: String? = nil) {
        self.item = item
        self.box = box
        self.due = due
        self.lastSeen = lastSeen
        self.correctCount = correctCount
        self.wrongCount = wrongCount
        self.lastKind = lastKind
    }

    public var isNew: Bool { lastSeen == nil }
    /// Still being learned: can be practised again right away.
    public var isInProgress: Bool { box < LeitnerScheduler.learnedBox }
    public var isLearned: Bool { box >= LeitnerScheduler.learnedBox }
    public var isStrong: Bool { box >= LeitnerScheduler.strongBox }

    public func isDue(at date: Date) -> Bool { due <= date }

    /// Share of wrong answers, used to find what a child finds hardest.
    public var struggle: Double {
        let total = correctCount + wrongCount
        return total == 0 ? 0 : Double(wrongCount) / Double(total)
    }
}

/// Simple spaced repetition with five boxes. Mistakes never punish: an item only steps back one box.
public struct LeitnerScheduler: Sendable {
    public static let maxBox = 5
    /// From this box on an item counts as learned and is only shown again when it is due.
    public static let learnedBox = 2
    public static let strongBox = 4

    /// Days to wait before an item in each box comes back.
    public static let intervalDays: [Int] = [0, 0, 1, 3, 7, 21]

    public let clock: any LearningClock

    public init(clock: any LearningClock = SystemClock()) {
        self.clock = clock
    }

    public func interval(forBox box: Int) -> TimeInterval {
        let index = Swift.min(Swift.max(box, 0), Self.maxBox)
        return TimeInterval(Self.intervalDays[index]) * 86_400
    }

    /// Applies the result of one exercise to the record of its item.
    public func apply(_ outcome: Outcome, to record: MasteryRecord, kind: String? = nil) -> MasteryRecord {
        var updated = record
        let now = clock.now
        switch outcome {
        case .correct:
            // Items being learned climb at once; learned items only climb when their time has come,
            // so answering the same thing ten times in a row does not fake long-term memory.
            if record.isInProgress || record.isDue(at: now) {
                updated.box = Swift.min(record.box + 1, Self.maxBox)
            }
            updated.correctCount += 1
            updated.due = now.addingTimeInterval(interval(forBox: updated.box))
        case .hinted:
            updated.box = Swift.max(record.box, 1)
            updated.correctCount += 1
            updated.due = now.addingTimeInterval(interval(forBox: Swift.min(updated.box, 1)))
        case .revealed:
            updated.box = Swift.max(record.box - 1, 1)
            updated.wrongCount += 1
            updated.due = now
        case .seen:
            break
        }
        updated.lastSeen = now
        if let kind { updated.lastKind = kind }
        return updated
    }
}

/// The mastery of every item of one child. A plain value, so the rules can be tested without a database.
public struct MasteryBook: Sendable, Equatable {
    public private(set) var records: [ItemID: MasteryRecord]

    public init(records: [MasteryRecord] = []) {
        self.records = Dictionary(records.map { ($0.item, $0) }, uniquingKeysWith: { first, _ in first })
    }

    public subscript(item: ItemID) -> MasteryRecord {
        records[item] ?? MasteryRecord(item: item)
    }

    public mutating func update(_ record: MasteryRecord) {
        records[record.item] = record
    }


    public func box(of item: ItemID) -> Int { self[item].box }

    /// Share of the items that are learned, from 0 to 1.
    public func learnedShare(of items: [ItemID]) -> Double {
        guard !items.isEmpty else { return 0 }
        return Double(items.filter { self[$0].isLearned }.count) / Double(items.count)
    }

    public func strongShare(of items: [ItemID]) -> Double {
        guard !items.isEmpty else { return 0 }
        return Double(items.filter { self[$0].isStrong }.count) / Double(items.count)
    }

    /// Learned items whose review date has arrived, the most overdue first.
    public func dueForReview(at date: Date, among items: Set<ItemID>? = nil) -> [ItemID] {
        records.values
            .filter { $0.isLearned && $0.isDue(at: date) && (items?.contains($0.item) ?? true) }
            .sorted { ($0.due, $0.item) < ($1.due, $1.item) }
            .map(\.item)
    }
}

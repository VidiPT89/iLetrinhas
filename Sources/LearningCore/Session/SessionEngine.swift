import Foundation

/// Runs one session, one exercise at a time. A mistake never punishes:
/// the first one gives a hint, the second shows the answer and brings the item back later.
public struct SessionEngine: Sendable {
    public enum Feedback: Sendable, Equatable {
        case correct(firstTry: Bool)
        /// First mistake: try again with a hint.
        case hint
        /// Second mistake: the answer is shown.
        case reveal
    }

    public struct Result: Sendable, Equatable {
        public let exercise: Exercise
        public let outcome: Outcome
    }

    public private(set) var queue: [Exercise]
    public private(set) var index = 0
    public private(set) var mistakes = 0
    public private(set) var results: [Result] = []
    private var requeued: Set<ItemID> = []
    private let plannedCount: Int

    public init(exercises: [Exercise]) {
        queue = exercises
        plannedCount = exercises.count
    }

    public var current: Exercise? {
        queue.indices.contains(index) ? queue[index] : nil
    }

    public var isFinished: Bool { index >= queue.count }

    /// From 0 to 1, counting the exercises that came back.
    public var progress: Double {
        queue.isEmpty ? 1 : Double(Swift.min(index, queue.count)) / Double(queue.count)
    }

    public var total: Int { queue.count }

    /// Checks an answer. After `.correct` or `.reveal` the exercise is over: call `advance()`.
    public mutating func submit(_ answer: Answer) -> Feedback {
        guard let exercise = current else { return .correct(firstTry: true) }
        if exercise.interaction.accepts(answer) {
            let outcome: Outcome = exercise.interaction.isOpenEnded ? .seen : (mistakes == 0 ? .correct : .hinted)
            results.append(Result(exercise: exercise, outcome: outcome))
            return .correct(firstTry: mistakes == 0)
        }
        mistakes += 1
        if mistakes == 1 { return .hint }
        results.append(Result(exercise: exercise, outcome: .revealed))
        // The item comes back once, a few exercises later, so the child gets to succeed at it.
        if requeued.insert(exercise.item).inserted, queue.count < plannedCount + 4 {
            let retry = Exercise(id: exercise.id + "|retry", kind: exercise.kind, item: exercise.item,
                                 prompt: exercise.prompt, stimulus: exercise.stimulus, interaction: exercise.interaction,
                                 hint: exercise.hint, reveal: exercise.reveal)
            queue.insert(retry, at: Swift.min(index + 4, queue.count))
        }
        return .reveal
    }

    /// Moves to the next exercise and returns it, or nil when the session is over.
    @discardableResult
    public mutating func advance() -> Exercise? {
        index += 1
        mistakes = 0
        return current
    }

    public var summary: SessionSummary {
        let graded = results.filter { $0.outcome != .seen }
        return SessionSummary(total: graded.count, firstTry: graded.filter { $0.outcome == .correct }.count,
                              hinted: graded.filter { $0.outcome == .hinted }.count,
                              revealed: graded.filter { $0.outcome == .revealed }.count)
    }
}

public struct SessionSummary: Sendable, Equatable, Codable {
    public let total: Int
    public let firstTry: Int
    public let hinted: Int
    public let revealed: Int

    public init(total: Int, firstTry: Int, hinted: Int, revealed: Int) {
        self.total = total
        self.firstTry = firstTry
        self.hinted = hinted
        self.revealed = revealed
    }

    /// One to three stars for the party at the end. Finishing always earns at least one.
    public var stars: Int {
        guard total > 0 else { return 1 }
        let share = Double(firstTry) / Double(total)
        return share >= 0.85 ? 3 : (share >= 0.5 ? 2 : 1)
    }
}

/// Daily screen time: how long the child has played today and whether the limit set by the parents was reached.
public struct DailyLimit: Sendable, Equatable {
    /// Minutes allowed per day. Nil means no limit.
    public let minutes: Int?

    public init(minutes: Int?) {
        self.minutes = minutes
    }

    public func isReached(secondsPlayedToday: TimeInterval) -> Bool {
        guard let minutes else { return false }
        return secondsPlayedToday >= TimeInterval(minutes * 60)
    }

    public func remaining(secondsPlayedToday: TimeInterval) -> TimeInterval? {
        guard let minutes else { return nil }
        return Swift.max(0, TimeInterval(minutes * 60) - secondsPlayedToday)
    }

    /// The start of the local day a date belongs to, used to add up the time of each day.
    public static func day(of date: Date, calendar: Calendar = .current) -> Date {
        calendar.startOfDay(for: date)
    }
}

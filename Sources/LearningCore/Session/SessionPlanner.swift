import Foundation

/// Chooses what goes into a short session: about 70% of the unit being learned and 30% of review.
public struct SessionPlanner: Sendable {
    public static let reviewShare = 0.3

    public let library: ContentLibrary
    public let curriculum: Curriculum
    public let clock: any LearningClock

    public init(library: ContentLibrary, curriculum: Curriculum, clock: any LearningClock = SystemClock()) {
        self.library = library
        self.curriculum = curriculum
        self.clock = clock
    }

    public struct Plan: Sendable, Equatable {
        public let unitID: String
        public let exercises: [Exercise]
        /// Items that came from review rather than from the unit.
        public let reviewItems: Set<ItemID>
    }

    /// - Parameter length: number of exercises, 8 to 16. Twelve is about seven minutes.
    public func plan(unit: LearningUnit, book: MasteryBook, difficulty: DifficultyTracker, length: Int = 12,
                     activeWorlds: Set<String> = [], using rng: inout SeededGenerator) -> Plan {
        let factory = ExerciseFactory(library: library)
        let now = clock.now
        var serial = 0
        var exercises: [Exercise] = []
        var lastKind: ExerciseKind?

        func build(_ item: ItemID, kinds: [ExerciseKind], introduce: Bool, rng: inout SeededGenerator) -> Exercise? {
            let record = book[item]
            var candidates = factory.applicableKinds(kinds, for: item)
            let introductions = candidates.filter(\.isIntroduction)
            if introduce, record.isNew, !introductions.isEmpty {
                candidates = introductions
            } else {
                candidates.removeAll(where: \.isIntroduction)
                // Tracing and building come after the child has met the item at least once.
                candidates.shuffle(using: &rng)
                candidates.sort { lhs, rhs in
                    let lhsRepeat = lhs.rawValue == record.lastKind || lhs == lastKind
                    let rhsRepeat = rhs.rawValue == record.lastKind || rhs == lastKind
                    return !lhsRepeat && rhsRepeat
                }
            }
            for kind in candidates {
                serial += 1
                let context = ExerciseFactory.Context(level: difficulty.level, box: record.box, serial: serial)
                if let exercise = factory.make(kind, item: item, context: context, using: &rng) {
                    lastKind = kind
                    return exercise
                }
            }
            return nil
        }

        // Stories are read from start to finish: the story, then its questions, in order.
        if unit.storyID != nil {
            for item in unit.items {
                if let exercise = build(item, kinds: unit.kinds, introduce: true, rng: &rng) { exercises.append(exercise) }
            }
            return Plan(unitID: unit.id, exercises: exercises, reviewItems: [])
        }

        let total = Swift.min(Swift.max(length, 4), 20)
        let reviewTarget = Int((Double(total) * Self.reviewShare).rounded())

        // Review: learned items that are due, from anywhere the child has been, never from this unit.
        let unitItems = Set(unit.items)
        let allowed = Set(curriculum.worlds
            .filter { activeWorlds.isEmpty || activeWorlds.contains($0.id) }
            .flatMap(\.units).flatMap(\.items)).subtracting(unitItems)
        let due = book.dueForReview(at: now, among: allowed)
        var reviews: [Exercise] = []
        for item in due where reviews.count < reviewTarget {
            guard item.family != .story, item.family != .storyQuestion, let home = curriculum.homeUnit(of: item),
                  let exercise = build(item, kinds: home.kinds, introduce: false, rng: &rng) else { continue }
            reviews.append(exercise)
        }

        // The unit: items still being learned first (new ones a few at a time), then the weakest learned ones.
        let learning = unit.items.filter { book[$0].isInProgress }
        let started = learning.filter { !book[$0].isNew }.sorted { book[$0].box < book[$1].box }
        let fresh = learning.filter { book[$0].isNew }
        let rest = unit.items.filter { !book[$0].isInProgress }.sorted { (book[$0].box, book[$0].due) < (book[$1].box, book[$1].due) }
        let focusTarget = total - reviews.count
        let newLimit = Swift.max(2, focusTarget / 3)
        var focusItems = Array(fresh.prefix(newLimit)) + started
        if focusItems.count < 3 { focusItems += fresh.dropFirst(newLimit).prefix(3 - focusItems.count) }
        if focusItems.isEmpty { focusItems = Array(rest.prefix(6)) }
        guard !focusItems.isEmpty else { return Plan(unitID: unit.id, exercises: reviews, reviewItems: Set(reviews.map(\.item))) }

        var focus: [Exercise] = []
        var introduced: Set<ItemID> = []
        var round = 0
        while focus.count < focusTarget, round < 6 {
            var added = false
            for item in focusItems where focus.count < focusTarget {
                let introduce = !introduced.contains(item)
                if let exercise = build(item, kinds: unit.kinds, introduce: introduce, rng: &rng) {
                    introduced.insert(item)
                    // An introduction is immediately followed by a real question about the same item.
                    focus.append(exercise)
                    added = true
                    if exercise.kind.isIntroduction, focus.count < focusTarget,
                       let follow = build(item, kinds: unit.kinds, introduce: false, rng: &rng) {
                        focus.append(follow)
                    }
                }
            }
            if !added { break }
            round += 1
        }

        // Review is spread through the session instead of piled at the end.
        exercises = focus
        let gap = Swift.max(focus.count / Swift.max(reviews.count + 1, 1), 1)
        for (index, review) in reviews.enumerated() {
            let position = Swift.min((index + 1) * gap + index, exercises.count)
            exercises.insert(review, at: position)
        }
        return Plan(unitID: unit.id, exercises: exercises, reviewItems: Set(reviews.map(\.item)))
    }
}

import Foundation
import LearningCore
import Testing

@Suite struct SessionTests {
    let library = Fixtures.library
    let curriculum = Fixtures.curriculum
    let clock = ManualClock()

    private func exercise(_ kind: ExerciseKind, _ item: ItemID, seed: UInt64 = 1) -> Exercise {
        var rng = SeededGenerator(seed: seed)
        return ExerciseFactory(library: library).make(kind, item: item, context: .init(), using: &rng)!
    }

    private func wrongAnswer(for exercise: Exercise) -> Answer {
        guard case let .choice(options, correct) = exercise.interaction else { return .number(-1) }
        return .choice(options.first { $0.id != correct }!.id)
    }

    private func rightAnswer(for exercise: Exercise) -> Answer {
        switch exercise.interaction {
        case .acknowledge: return .acknowledged
        case let .choice(_, correct): return .choice(correct)
        case let .order(_, solution, _): return .order(solution)
        case .trace: return .traced(accurate: true)
        case let .tapCount(target, _, _): return .count(target)
        case let .pay(target, wallet): return .paid(Self.pay(target, from: wallet))
        case .pairs: return .pairs(mistakes: 0)
        case let .numberPad(answer): return .number(answer)
        case .story: return .storyFinished
        }
    }

    /// Some coins of the wallet that add up to the price, or none if it cannot be paid.
    static func pay(_ target: Int, from wallet: [Int]) -> [Int] {
        var reachable: [Int: [Int]] = [0: []]
        for coin in wallet {
            for (sum, used) in reachable where sum + coin <= target && reachable[sum + coin] == nil {
                reachable[sum + coin] = used + [coin]
            }
        }
        return reachable[target] ?? []
    }

    @Test func firstMistakeGivesAHintSecondShowsTheAnswer() {
        let first = exercise(.letterFind, .letter("p"))
        var engine = SessionEngine(exercises: [first, exercise(.letterFind, .letter("t")),
                                               exercise(.letterFind, .letter("l")), exercise(.letterFind, .letter("d")),
                                               exercise(.letterFind, .letter("m")), exercise(.letterFind, .letter("v"))])
        #expect(engine.submit(wrongAnswer(for: first)) == .hint)
        #expect(engine.results.isEmpty)
        #expect(engine.submit(wrongAnswer(for: first)) == .reveal)
        #expect(engine.results.last?.outcome == .revealed)
        // The item comes back later in the same session, exactly once.
        #expect(engine.total == 7)
        #expect(engine.queue[4].item == .letter("p"))
        engine.advance()
        #expect(engine.current?.item == .letter("t"))
    }

    @Test func rightAfterAHintIsHinted() {
        let first = exercise(.letterFind, .letter("p"))
        var engine = SessionEngine(exercises: [first])
        _ = engine.submit(wrongAnswer(for: first))
        #expect(engine.submit(rightAnswer(for: first)) == .correct(firstTry: false))
        #expect(engine.results.last?.outcome == .hinted)
        #expect(engine.advance() == nil)
        #expect(engine.isFinished)
    }

    @Test func introductionsAreSeenNotGraded() {
        let intro = exercise(.letterListen, .letter("a"))
        var engine = SessionEngine(exercises: [intro])
        #expect(engine.submit(.acknowledged) == .correct(firstTry: true))
        #expect(engine.results.last?.outcome == .seen)
        #expect(engine.summary.total == 0)
        #expect(engine.summary.stars == 1)
    }

    @Test func summaryStars() {
        #expect(SessionSummary(total: 10, firstTry: 9, hinted: 1, revealed: 0).stars == 3)
        #expect(SessionSummary(total: 10, firstTry: 6, hinted: 2, revealed: 2).stars == 2)
        #expect(SessionSummary(total: 10, firstTry: 2, hinted: 2, revealed: 6).stars == 1)
    }

    @Test func aWholeSessionCanBePlayedToTheEnd() {
        var rng = SeededGenerator(seed: 11)
        let planner = SessionPlanner(library: library, curriculum: curriculum, clock: clock)
        var book = MasteryBook()
        let scheduler = LeitnerScheduler(clock: clock)
        let unit = curriculum.worlds[0].units[0]
        var sessions = 0
        while !curriculum.isComplete(unit, in: book), sessions < 12 {
            let plan = planner.plan(unit: unit, book: book, difficulty: DifficultyTracker(), using: &rng)
            #expect(!plan.exercises.isEmpty)
            var engine = SessionEngine(exercises: plan.exercises)
            while let current = engine.current {
                #expect(engine.submit(rightAnswer(for: current)) == .correct(firstTry: true))
                engine.advance()
            }
            for result in engine.results {
                book.update(scheduler.apply(result.outcome, to: book[result.exercise.item], kind: result.exercise.kind.rawValue))
            }
            sessions += 1
        }
        #expect(curriculum.isComplete(unit, in: book))
        #expect(sessions <= 3, "five vowels should not take more than three sessions when everything is right")
        #expect(curriculum.isUnlocked(curriculum.worlds[0].units[1], in: book))
    }

    @Test func planMixesNewContentWithReview() {
        var rng = SeededGenerator(seed: 5)
        let planner = SessionPlanner(library: library, curriculum: curriculum, clock: clock)
        var book = MasteryBook()
        // Vowels learned yesterday and due today.
        for vowel in ["a", "e", "i", "o", "u"] {
            book.update(MasteryRecord(item: .letter(vowel), box: 2, due: clock.now.addingTimeInterval(-60), lastSeen: clock.now))
        }
        let unit = curriculum.worlds[0].units[1]
        let plan = planner.plan(unit: unit, book: book, difficulty: DifficultyTracker(), length: 10, using: &rng)
        let review = plan.exercises.filter { plan.reviewItems.contains($0.item) }
        #expect(plan.exercises.count == 10)
        #expect(review.count == 3, "30% of a session of ten is review")
        #expect(plan.exercises.filter { unit.items.contains($0.item) }.count == 7)
        #expect(!review.contains { $0.kind.isIntroduction })
        // Review is spread, not piled at the end.
        #expect(plan.reviewItems.contains(plan.exercises.last!.item) == false || review.count < 3
            || plan.exercises.prefix(7).contains { plan.reviewItems.contains($0.item) })
    }

    @Test func withoutAnythingDueTheSessionIsAllUnit() {
        var rng = SeededGenerator(seed: 5)
        let planner = SessionPlanner(library: library, curriculum: curriculum, clock: clock)
        let unit = curriculum.worlds[0].units[0]
        let plan = planner.plan(unit: unit, book: MasteryBook(), difficulty: DifficultyTracker(), using: &rng)
        #expect(plan.reviewItems.isEmpty)
        #expect(plan.exercises.count == 12)
        #expect(plan.exercises.first?.kind == .letterListen, "a new letter is introduced before it is asked")
    }

    @Test func plansAreReproducibleWithTheSameSeed() {
        let planner = SessionPlanner(library: library, curriculum: curriculum, clock: clock)
        let unit = curriculum.worlds[1].units[2]
        var first = SeededGenerator(seed: 99), second = SeededGenerator(seed: 99)
        let a = planner.plan(unit: unit, book: MasteryBook(), difficulty: DifficultyTracker(), using: &first)
        let b = planner.plan(unit: unit, book: MasteryBook(), difficulty: DifficultyTracker(), using: &second)
        #expect(a == b)
    }

    @Test func storyUnitsReadFirstThenAsk() throws {
        var rng = SeededGenerator(seed: 3)
        let planner = SessionPlanner(library: library, curriculum: curriculum, clock: clock)
        let unit = try #require(curriculum.allUnits.first { $0.storyID != nil })
        let plan = planner.plan(unit: unit, book: MasteryBook(), difficulty: DifficultyTracker(), using: &rng)
        #expect(plan.exercises.first?.kind == .storyRead)
        #expect(plan.exercises.dropFirst().allSatisfy { $0.kind == .storyQuestion })
        #expect(plan.exercises.count == unit.items.count)
    }

    @Test func everyUnitYieldsAPlayableSession() {
        let planner = SessionPlanner(library: library, curriculum: curriculum, clock: clock)
        for unit in curriculum.allUnits {
            var rng = SeededGenerator(seed: unit.id.stableHash)
            let plan = planner.plan(unit: unit, book: MasteryBook(), difficulty: DifficultyTracker(), using: &rng)
            #expect(plan.exercises.count >= Swift.min(4, unit.items.count), "\(unit.id) gives \(plan.exercises.count) exercises")
            var engine = SessionEngine(exercises: plan.exercises)
            while let current = engine.current {
                #expect(engine.submit(rightAnswer(for: current)) == .correct(firstTry: true), "\(current.id) rejects its own answer")
                engine.advance()
            }
        }
    }
}

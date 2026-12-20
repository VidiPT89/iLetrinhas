import Foundation
@testable import LearningCore
import Testing

@Suite struct ExerciseTests {
    let library = Fixtures.library
    let curriculum = Fixtures.curriculum
    var factory: ExerciseFactory { ExerciseFactory(library: library) }

    /// Builds every exercise type for every item of every unit, at every difficulty, and checks it is sound.
    @Test func everyExerciseIsWellFormed() {
        var produced: [ExerciseKind: Int] = [:]
        for unit in curriculum.allUnits {
            for item in unit.items {
                for kind in factory.applicableKinds(unit.kinds, for: item) {
                    for level in 1 ... 3 {
                        for box in [0, 2, 4] {
                            var rng = SeededGenerator(seed: UInt64(level * 31 + box) &+ item.raw.stableHash)
                            guard let exercise = factory.make(kind, item: item, context: .init(level: level, box: box),
                                                              using: &rng) else { continue }
                            produced[kind, default: 0] += 1
                            check(exercise)
                        }
                    }
                }
            }
        }
        for kind in ExerciseKind.allCases {
            #expect(produced[kind, default: 0] > 0, "no exercise of type \(kind.rawValue) could be built")
        }
        #expect(ExerciseKind.allCases.count >= 40)
    }

    private func check(_ exercise: Exercise) {
        let label = exercise.id
        #expect(!exercise.prompt.cues.isEmpty, "\(label) says nothing")
        #expect(!exercise.prompt.text.contains("{"), "\(label) has an unfilled prompt: \(exercise.prompt.text)")
        #expect(library.prompts.prompts[exercise.prompt.text] == nil, "\(label) shows a prompt key")
        switch exercise.interaction {
        case let .choice(options, correct):
            #expect(options.count >= 2, "\(label) has nothing to choose from")
            #expect(options.contains { $0.id == correct }, "\(label): right answer not among the options")
            #expect(Set(options.map(\.content)).count == options.count, "\(label): repeated option")
            #expect(Set(options.map(\.id)).count == options.count)
        case let .order(pool, solution, _):
            #expect(solution.count >= 2, "\(label)")
            var remaining = pool
            for piece in solution {
                guard let index = remaining.firstIndex(of: piece) else {
                    Issue.record("\(label): piece \(piece) missing from the pool")
                    continue
                }
                remaining.remove(at: index)
            }
            #expect(Array(pool.prefix(solution.count)) != solution, "\(label) is already solved")
        case let .trace(character):
            #expect(library.glyph(character, style: .print) != nil, "\(label)")
            #expect(library.glyph(character, style: .cursive) != nil, "\(label)")
        case let .tapCount(target, _, mode):
            #expect(target >= 1, "\(label)")
            if case let .objects(total) = mode { #expect(total > target, "\(label)") }
        case let .pay(target, wallet):
            #expect(!SessionTests.pay(target, from: wallet).isEmpty, "\(label): the wallet cannot pay \(target)")
        case let .pairs(pairs):
            #expect(pairs.count >= 3, "\(label)")
        case let .numberPad(answer):
            #expect(answer >= 0, "\(label)")
        case let .story(id):
            #expect(library.story(id) != nil, "\(label)")
        case .acknowledge:
            break
        }
    }

    @Test func arithmeticIsRight() {
        var rng = SeededGenerator(seed: 2)
        func value(_ exercise: Exercise?) -> String? {
            guard case let .choice(options, correct)? = exercise?.interaction,
                  case let .text(text)? = options.first(where: { $0.id == correct })?.content else { return nil }
            return text
        }
        #expect(value(factory.make(.addition, item: .addition(7, 8), context: .init(), using: &rng)) == "15")
        #expect(value(factory.make(.subtraction, item: .subtraction(12, 5), context: .init(), using: &rng)) == "7")
        #expect(value(factory.make(.multiplication, item: .multiplication(5, 6), context: .init(), using: &rng)) == "30")
        #expect(value(factory.make(.moneyCount, item: .money(150), context: .init(), using: &rng)) == "1,50 €")
        #expect(value(factory.make(.clockRead, item: .clock(3, 45), context: .init(), using: &rng)) == "um quarto para as quatro")
        #expect(value(factory.make(.numberParity, item: .parity(7), context: .init(), using: &rng)) == "ímpar")
        #expect(value(factory.make(.numberParity, item: .parity(12), context: .init(), using: &rng)) == "par")
        #expect(value(factory.make(.shapeSides, item: .shape("hexagono"), context: .init(), using: &rng)) == "6")
    }

    @Test func visualHelpFadesWithMastery() {
        var rng = SeededGenerator(seed: 2)
        func stimulus(box: Int) -> Stimulus? {
            factory.make(.addition, item: .addition(3, 4), context: .init(level: 2, box: box), using: &rng)?.stimulus
        }
        let early = stimulus(box: 0)
        #expect(early == .equationObjects(a: 3, b: 4, minus: false, emoji: stimulusEmoji(early)))
        #expect(stimulus(box: 2) == .numberLine(max: 10, start: 3, jump: 4))
        #expect(stimulus(box: 4) == .equation("3 + 4 = ?"))
        let mastered = factory.make(.addition, item: .addition(3, 4), context: .init(level: 3, box: 4), using: &rng)
        #expect(mastered?.interaction == .numberPad(answer: 7))
    }

    private func stimulusEmoji(_ stimulus: Stimulus?) -> String {
        if case let .equationObjects(_, _, _, emoji)? = stimulus { return emoji }
        return ""
    }

    @Test func coinsAlwaysAddUp() {
        var rng = SeededGenerator(seed: 8)
        for cents in [1, 5, 7, 15, 30, 80, 120, 150, 350, 700, 1000, 1995] {
            for _ in 0 ..< 20 {
                let coins = ExerciseFactory.coins(for: cents, denominations: library.maths.coins + library.maths.notes, using: &rng)
                #expect(coins.reduce(0, +) == cents)
                #expect(coins.count <= 14)
            }
        }
    }

    @Test func difficultyChangesTheNumberOfOptions() {
        var rng = SeededGenerator(seed: 2)
        func options(level: Int) -> Int {
            guard case let .choice(options, _)? = factory.make(.letterFind, item: .letter("b"),
                                                               context: .init(level: level), using: &rng)?.interaction
            else { return 0 }
            return options.count
        }
        #expect(options(level: 1) == 2)
        #expect(options(level: 2) == 3)
        #expect(options(level: 3) == 4)
    }

    @Test func hardLettersAreAskedAgainstLookAlikes() {
        var rng = SeededGenerator(seed: 2)
        let distractors = factory.letterDistractors(for: "b", level: 3, using: &rng)
        #expect(Set(distractors.prefix(3)) == ["d", "p", "q"])
    }

    @Test func readingCasesAreCutInTheRightPlace() throws {
        func split(_ word: String, _ id: String) -> [String]? {
            guard let readingCase = library.readingCase(id), let parts = ExerciseFactory.split(word, at: readingCase)
            else { return nil }
            return [parts.before, parts.spelling, parts.after]
        }
        #expect(split("ninho", "nh") == ["ni", "nh", "o"])
        #expect(split("carro", "rr") == ["ca", "rr", "o"])
        #expect(split("rato", "r-brando") == nil, "an r at the start is not between vowels")
        #expect(split("pera", "r-brando") == ["pe", "r", "a"])
        #expect(split("casa", "s-z") == ["ca", "s", "a"])
        #expect(split("campo", "nasal-mn") == ["c", "am", "po"])
        #expect(split("ponte", "nasal-mn") == ["p", "on", "te"])
        #expect(split("cebola", "ce-ci") == ["", "ce", "bola"])
        #expect(split("pão", "til") == ["p", "ão", ""])
        let nasal = try #require(library.readingCase("nasal-mn"))
        #expect(ExerciseFactory.rivals(of: "am", in: nasal) == ["an", "a"])
        let soft = try #require(library.readingCase("ce-ci"))
        #expect(ExerciseFactory.rivals(of: "ce", in: soft).allSatisfy { $0.hasSuffix("e") })
    }

    @Test func promptsSpeakTheItemSeparately() {
        let prompt = factory.prompt("letter.find", .letterName("p"))
        #expect(prompt.text == "Toca na letra P.")
        #expect(prompt.cues == [.phrase("Toca na letra"), .letterName("p")])
    }
}

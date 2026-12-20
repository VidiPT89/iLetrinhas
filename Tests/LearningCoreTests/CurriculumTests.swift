import Foundation
@testable import LearningCore
import Testing

@Suite struct CurriculumTests {
    let library = Fixtures.library
    let curriculum = Fixtures.curriculum

    private func book(learning items: [ItemID], box: Int = 2) -> MasteryBook {
        MasteryBook(records: items.map { MasteryRecord(item: $0, box: box, lastSeen: Date()) })
    }

    @Test func fourWorlds() {
        #expect(curriculum.worlds.map(\.id) == ["letters", "words", "stories", "maths"])
        #expect(curriculum.worlds.allSatisfy { $0.units.count >= 10 })
    }

    @Test func consonantsFollowTheDefaultOrder() {
        let letters = curriculum.worlds[0].units.flatMap(\.items).filter { $0.family == .letter }.map(\.value)
        let consonants = letters.filter { !["a", "e", "i", "o", "u", "k", "w", "y"].contains($0) }
        #expect(consonants == "ptldmvcnrbgjfszhxq".map(String.init))
        #expect(Set(letters).count == 26)
    }

    @Test func parentsCanReorderTheConsonants() {
        let custom = "mptldvcnrbgjfszhxq".map(String.init)
        let reordered = Curriculum(library: library, consonantOrder: custom)
        #expect(reordered.consonantOrder == custom)
        let firstConsonantUnit = reordered.worlds[0].units.first { $0.id.hasPrefix("l-cons") }
        #expect(firstConsonantUnit?.items == [.letter("m"), .letter("p")])
        // A broken order is ignored rather than losing letters.
        #expect(Curriculum(library: library, consonantOrder: ["p", "t"]).consonantOrder == curriculum.consonantOrder)
    }

    @Test func aUnitUnlocksTheNextAtEightyPercent() {
        let world = curriculum.worlds[0]
        let first = world.units[0], second = world.units[1]
        #expect(curriculum.isUnlocked(first, in: MasteryBook()))
        #expect(!curriculum.isUnlocked(second, in: MasteryBook()))
        #expect(!curriculum.isUnlocked(second, in: book(learning: Array(first.items.prefix(3)))), "60% is not enough")
        #expect(curriculum.isUnlocked(second, in: book(learning: Array(first.items.prefix(4)))), "80% opens the next unit")
        #expect(curriculum.isUnlocked(world.units[5], in: MasteryBook(), unlockAll: true))
    }

    @Test func stars() {
        let unit = curriculum.worlds[0].units[0]
        #expect(curriculum.stars(for: unit, in: MasteryBook()) == 0)
        #expect(curriculum.stars(for: unit, in: book(learning: Array(unit.items.prefix(4)))) == 1)
        #expect(curriculum.stars(for: unit, in: book(learning: unit.items)) == 2)
        #expect(curriculum.stars(for: unit, in: book(learning: unit.items, box: 4)) == 3)
    }

    @Test func continueLeadsToTheRightStep() {
        let all = Set(curriculum.worlds.map(\.id))
        #expect(curriculum.nextStep(book: MasteryBook(), activeWorlds: all)?.id == curriculum.worlds[0].units[0].id)
        let vowels = curriculum.worlds[0].units[0]
        let after = curriculum.nextStep(book: book(learning: vowels.items), activeWorlds: ["letters"])
        #expect(after?.id == curriculum.worlds[0].units[1].id)
        #expect(curriculum.nextStep(book: MasteryBook(), activeWorlds: ["maths"])?.worldID == "maths")
        // A unit already started is finished before moving elsewhere.
        let started = book(learning: Array(curriculum.worlds[3].units[0].items.prefix(1)))
        #expect(curriculum.nextStep(book: started, activeWorlds: all, lastWorld: "maths")?.worldID == "maths")
    }

    @Test func additionFacts() {
        func pairs(_ items: [ItemID]) -> [(Int, Int)] { items.compactMap(\.operands) }
        let upToFive = Curriculum.facts(minus: false, range: 2 ... 5, mode: "basic")
        #expect(upToFive.contains(.addition(2, 3)))
        #expect(!upToFive.contains(.addition(3, 2)), "3 + 2 and 2 + 3 are one fact")
        for (a, b) in pairs(upToFive) { #expect(a + b <= 5) }
        let minus = pairs(Curriculum.facts(minus: true, range: 6 ... 10, mode: "basic"))
        #expect(!minus.isEmpty)
        for (a, b) in minus { #expect(a - b >= 0 && a <= 10) }
        let tens = pairs(Curriculum.facts(minus: false, range: 20 ... 100, mode: "tens"))
        #expect(!tens.isEmpty)
        for (a, b) in tens { #expect(a % 10 == 0 && b % 10 == 0 && a + b <= 100) }
        let noCarry = pairs(Curriculum.facts(minus: false, range: 20 ... 100, mode: "noCarry"))
        #expect(!noCarry.isEmpty)
        for (a, b) in noCarry { #expect(a % 10 + b < 10) }
    }

    @Test func everyItemHasAHomeUnit() {
        for unit in curriculum.allUnits {
            for item in unit.items { #expect(curriculum.homeUnit(of: item) != nil) }
        }
    }

    @Test func insightsInPlainWords() {
        let builder = InsightBuilder(library: library, curriculum: curriculum)
        #expect(builder.insights(for: MasteryBook()) == [.nothingYet])
        var learned = book(learning: [.letter("a"), .letter("p"), .addition(3, 4)])
        learned.update(MasteryRecord(item: .addition(7, 8), box: 1, lastSeen: Date(), correctCount: 1, wrongCount: 3))
        let insights = builder.insights(for: learned)
        #expect(insights.contains(.lettersKnown(count: 2, total: 26)))
        #expect(insights.contains(.sumsUpTo(10)))
        #expect(insights.contains(.hesitates(["7 + 8"])))
    }
}

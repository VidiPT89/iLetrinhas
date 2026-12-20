import Foundation
import LearningCore
import Testing

@Suite struct MasteryTests {
    let clock = ManualClock()
    var scheduler: LeitnerScheduler { LeitnerScheduler(clock: clock) }

    @Test func newItemClimbsWhileBeingLearned() {
        var record = MasteryRecord(item: .letter("p"))
        record = scheduler.apply(.correct, to: record)
        #expect(record.box == 1)
        record = scheduler.apply(.correct, to: record)
        #expect(record.box == 2)
        #expect(record.isLearned)
    }

    @Test func learnedItemOnlyClimbsWhenDue() {
        var record = MasteryRecord(item: .letter("p"), box: 2, due: clock.now.addingTimeInterval(86_400))
        record = scheduler.apply(.correct, to: record)
        #expect(record.box == 2, "answering again on the same day must not fake long-term memory")
        clock.advance(days: 1.1)
        record = scheduler.apply(.correct, to: record)
        #expect(record.box == 3)
        #expect(record.due.timeIntervalSince(clock.now) == 3 * 86_400)
    }

    @Test func intervalsGrowWithTheBox() {
        let days = (1 ... 5).map { scheduler.interval(forBox: $0) / 86_400 }
        #expect(days == [0, 1, 3, 7, 21])
    }

    @Test func revealedStepsBackOneBoxAndNeverBelowOne() {
        var record = MasteryRecord(item: .word("gato"), box: 4)
        record = scheduler.apply(.revealed, to: record)
        #expect(record.box == 3)
        #expect(record.wrongCount == 1)
        #expect(record.isDue(at: clock.now))
        record = scheduler.apply(.revealed, to: MasteryRecord(item: .word("gato"), box: 0))
        #expect(record.box == 1)
    }

    @Test func hintedKeepsTheBox() {
        let record = scheduler.apply(.hinted, to: MasteryRecord(item: .word("gato"), box: 3))
        #expect(record.box == 3)
        #expect(scheduler.apply(.hinted, to: MasteryRecord(item: .word("gato"))).box == 1)
    }

    @Test func seenDoesNotChangeTheBox() {
        let record = scheduler.apply(.seen, to: MasteryRecord(item: .letter("a")))
        #expect(record.box == 0)
        #expect(!record.isNew)
    }

    @Test func boxNeverPassesFive() {
        var record = MasteryRecord(item: .letter("a"), box: 5)
        record = scheduler.apply(.correct, to: record)
        #expect(record.box == 5)
    }

    @Test func dueForReviewListsOnlyLearnedAndDue() {
        var book = MasteryBook()
        book.update(MasteryRecord(item: .letter("a"), box: 3, due: clock.now.addingTimeInterval(-10)))
        book.update(MasteryRecord(item: .letter("e"), box: 3, due: clock.now.addingTimeInterval(1_000)))
        book.update(MasteryRecord(item: .letter("i"), box: 1, due: clock.now.addingTimeInterval(-10)))
        #expect(book.dueForReview(at: clock.now) == [.letter("a")])
        clock.advance(seconds: 2_000)
        #expect(Set(book.dueForReview(at: clock.now)) == [.letter("a"), .letter("e")])
    }

    @Test func difficultyRisesAndFalls() {
        var tracker = DifficultyTracker(level: 2)
        for _ in 0 ..< 5 { tracker.record(firstTry: true) }
        #expect(tracker.level == 3)
        for _ in 0 ..< 5 { tracker.record(firstTry: false) }
        #expect(tracker.level == 2)
        for _ in 0 ..< 5 { tracker.record(firstTry: false) }
        #expect(tracker.level == 1)
        for _ in 0 ..< 8 { tracker.record(firstTry: false) }
        #expect(tracker.level == 1)
    }

    @Test func visualSupportFades() {
        #expect(VisualSupport.forBox(0) == .objects)
        #expect(VisualSupport.forBox(2) == .numberLine)
        #expect(VisualSupport.forBox(4) == .none)
    }

    @Test func dailyLimit() {
        let limit = DailyLimit(minutes: 20)
        #expect(!limit.isReached(secondsPlayedToday: 19 * 60))
        #expect(limit.isReached(secondsPlayedToday: 20 * 60))
        #expect(limit.remaining(secondsPlayedToday: 15 * 60) == 300)
        #expect(!DailyLimit(minutes: nil).isReached(secondsPlayedToday: 99_999))
    }
}

@Suite struct LanguageTests {
    @Test func numbersInWords() {
        #expect(PortugueseNumbers.words(0) == "zero")
        #expect(PortugueseNumbers.words(16) == "dezasseis")
        #expect(PortugueseNumbers.words(17) == "dezassete")
        #expect(PortugueseNumbers.words(19) == "dezanove")
        #expect(PortugueseNumbers.words(14) == "catorze")
        #expect(PortugueseNumbers.words(21) == "vinte e um")
        #expect(PortugueseNumbers.words(100) == "cem")
        #expect(PortugueseNumbers.words(116) == "cento e dezasseis")
        #expect(PortugueseNumbers.words(2, feminine: true) == "duas")
        #expect(PortugueseNumbers.words(200, feminine: true) == "duzentas")
    }

    @Test func timesTheEverydayWay() {
        #expect(PortugueseNumbers.spokenTime(hour: 3, minute: 0) == "três horas")
        #expect(PortugueseNumbers.spokenTime(hour: 1, minute: 0) == "uma hora")
        #expect(PortugueseNumbers.spokenTime(hour: 15, minute: 15) == "três e um quarto")
        #expect(PortugueseNumbers.spokenTime(hour: 2, minute: 30) == "duas e meia")
        #expect(PortugueseNumbers.spokenTime(hour: 3, minute: 45) == "um quarto para as quatro")
        #expect(PortugueseNumbers.spokenTime(hour: 12, minute: 45) == "um quarto para a uma")
        #expect(PortugueseNumbers.digitalTime(hour: 15, minute: 5) == "15:05")
    }

    @Test func moneyWithDecimalComma() {
        #expect(PortugueseNumbers.money(cents: 150) == "1,50 €")
        #expect(PortugueseNumbers.money(cents: 200) == "2 €")
        #expect(PortugueseNumbers.money(cents: 20) == "20 cêntimos")
        #expect(PortugueseNumbers.money(cents: 105) == "1,05 €")
        #expect(PortugueseNumbers.spokenMoney(cents: 150) == "um euro e cinquenta cêntimos")
        #expect(PortugueseNumbers.spokenMoney(cents: 200) == "dois euros")
    }

    @Test func itemIDs() {
        #expect(ItemID.addition(3, 4).operands! == (3, 4))
        #expect(ItemID.subtraction(12, 5).operands! == (12, 5))
        #expect(ItemID.multiplication(2, 7).operands! == (2, 7))
        #expect(ItemID.clock(3, 15).operands! == (3, 15))
        #expect(ItemID.storyQuestion("a-praia", 2).storyQuestion! == ("a-praia", 2))
        #expect(ItemID.word("gato").family == .word)
        #expect(ItemID.number(7).intValue == 7)
    }

    @Test func parentalGate() {
        var rng = SeededGenerator(seed: 4)
        for _ in 0 ..< 50 {
            let gate = ParentalGate(using: &rng)
            #expect((36 ... 81).contains(gate.answer))
            #expect(gate.accepts(" \(gate.answer) "))
            #expect(!gate.accepts("\(gate.answer + 1)"))
            #expect(!gate.accepts(""))
        }
        #expect(ParentalGate(a: 7, b: 8).operands(english: false) == ("sete", "oito"))
        #expect(ParentalGate(a: 7, b: 8).operands(english: true) == ("seven", "eight"))
    }
}

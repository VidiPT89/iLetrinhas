import Foundation

/// A question a six year old cannot answer: a multiplication written out in words, with the answer typed in.
public struct ParentalGate: Sendable, Equatable {
    public let a: Int
    public let b: Int

    public init<G: RandomNumberGenerator>(using generator: inout G) {
        a = Int.random(in: 6 ... 9, using: &generator)
        b = Int.random(in: 6 ... 9, using: &generator)
    }

    public init(a: Int, b: Int) {
        self.a = a
        self.b = b
    }

    public var answer: Int { a * b }

    /// The two numbers in words, in Portuguese or English, to be placed in the localised question.
    public func operands(english: Bool) -> (String, String) {
        english ? (Self.english[a] ?? String(a), Self.english[b] ?? String(b))
            : (PortugueseNumbers.words(a), PortugueseNumbers.words(b))
    }

    public func accepts(_ typed: String) -> Bool {
        Int(typed.trimmingCharacters(in: .whitespaces)) == answer
    }

    private static let english = [6: "six", 7: "seven", 8: "eight", 9: "nine"]
}

/// What the parents read about a child, in plain words. The app turns each case into a sentence in their language.
public enum Insight: Sendable, Hashable {
    /// "Already knows 12 of 26 letters."
    case lettersKnown(count: Int, total: Int)
    /// "Already reads words with nh and lh."
    case readsCases([String])
    /// "Still hesitates on 7 + 8."
    case hesitates([String])
    /// "Finished 3 stories."
    case storiesRead(Int)
    /// "Knows the 2 and 5 times tables."
    case tablesKnown([Int])
    /// "Adds and subtracts up to 20."
    case sumsUpTo(Int)
    case wordsRead(Int)
    case nothingYet
}

public struct InsightBuilder: Sendable {
    public let library: ContentLibrary
    public let curriculum: Curriculum

    public init(library: ContentLibrary, curriculum: Curriculum) {
        self.library = library
        self.curriculum = curriculum
    }

    public func insights(for book: MasteryBook) -> [Insight] {
        var result: [Insight] = []
        let records = Array(book.records.values)
        let learned = records.filter(\.isLearned)

        let letters = learned.filter { $0.item.family == .letter }
        if !letters.isEmpty { result.append(.lettersKnown(count: letters.count, total: library.alphabet.count)) }

        let words = learned.filter { $0.item.family == .word }
        if !words.isEmpty { result.append(.wordsRead(words.count)) }

        let learnedWords = Set(words.map(\.item.value))
        let cases = library.curriculum.cases.filter { readingCase in
            let holders = library.words(withCase: readingCase.id).prefix(10)
            let known = holders.filter { learnedWords.contains($0.id) }.count
            return !holders.isEmpty && known >= Swift.min(4, holders.count)
        }
        if !cases.isEmpty { result.append(.readsCases(cases.map(\.label))) }

        let stories = records.filter { $0.item.family == .story && $0.lastSeen != nil }
        if !stories.isEmpty { result.append(.storiesRead(stories.count)) }

        let sums = learned.filter { $0.item.family == .addition || $0.item.family == .subtraction }
        let topSum = sums.compactMap { record -> Int? in
            guard let (a, b) = record.item.operands else { return nil }
            return record.item.family == .addition ? a + b : a
        }.max()
        if let topSum { result.append(.sumsUpTo(topSum <= 10 ? 10 : (topSum <= 20 ? 20 : 100))) }

        let tables = [2, 3, 4, 5, 10].filter { table in
            (1 ... 10).filter { book[.multiplication(table, $0)].isLearned }.count >= 8
        }
        if !tables.isEmpty { result.append(.tablesKnown(tables)) }

        let hard = hardest(in: book, limit: 3)
        if !hard.isEmpty { result.append(.hesitates(hard.map(describe))) }

        return result.isEmpty ? [.nothingYet] : result
    }

    /// The items with most mistakes, among those tried at least twice.
    public func hardest(in book: MasteryBook, limit: Int, since: Date? = nil,
                        families: Set<ItemID.Family>? = nil) -> [ItemID] {
        book.records.values
            .filter { $0.wrongCount >= 1 && $0.correctCount + $0.wrongCount >= 2 && $0.struggle >= 0.3 }
            .filter { record in since.map { (record.lastSeen ?? .distantPast) >= $0 } ?? true }
            .filter { record in families.map { set in record.item.family.map(set.contains) ?? false } ?? true }
            .sorted { ($0.struggle, Double($0.wrongCount), $0.item.raw) > ($1.struggle, Double($1.wrongCount), $1.item.raw) }
            .prefix(limit).map(\.item)
    }

    /// An item the way a parent reads it: "7 + 8", "the letter b", "ninho".
    public func describe(_ item: ItemID) -> String {
        switch item.family {
        case .addition: return item.operands.map { "\($0.0) + \($0.1)" } ?? item.value
        case .subtraction: return item.operands.map { "\($0.0) − \($0.1)" } ?? item.value
        case .multiplication: return item.operands.map { "\($0.1) × \($0.0)" } ?? item.value
        case .word: return library.word(item.value)?.text ?? item.value
        case .letter: return item.value.uppercased() + " " + item.value
        case .sentence: return library.sentence(item.value)?.text ?? item.value
        case .clock: return item.operands.map { PortugueseNumbers.digitalTime(hour: $0.0, minute: $0.1) } ?? item.value
        case .money: return item.intValue.map(PortugueseNumbers.money(cents:)) ?? item.value
        case .shape: return library.shape(item.value)?.name ?? item.value
        default: return item.value
        }
    }
}

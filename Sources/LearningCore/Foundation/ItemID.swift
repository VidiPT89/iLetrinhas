import Foundation

/// One thing a child can master: a letter, a syllable, a word, a number fact.
/// The raw value is "family:value", for example "letter:p", "word:gato", "add:3+4".
public struct ItemID: Hashable, Codable, Sendable, CustomStringConvertible, Comparable {
    public enum Family: String, Sendable, CaseIterable {
        case letter, diphthong = "diph", syllable = "syl", word, sentence = "sent"
        case story, storyQuestion = "storyq"
        case number = "num", comparison = "cmp", sequence = "seq", parity = "par", tens
        case addition = "add", subtraction = "sub", multiplication = "mul"
        case money, clock, shape, pattern, problem
    }

    public let raw: String

    public init(_ raw: String) {
        self.raw = raw
    }

    public init(_ family: Family, _ value: String) {
        raw = family.rawValue + ":" + value
    }

    public init(from decoder: Decoder) throws {
        raw = try decoder.singleValueContainer().decode(String.self)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(raw)
    }

    public var family: Family? {
        guard let separator = raw.firstIndex(of: ":") else { return nil }
        return Family(rawValue: String(raw[..<separator]))
    }

    public var value: String {
        guard let separator = raw.firstIndex(of: ":") else { return raw }
        return String(raw[raw.index(after: separator)...])
    }

    public var description: String { raw }

    public static func < (lhs: ItemID, rhs: ItemID) -> Bool { lhs.raw < rhs.raw }

    // MARK: Builders

    public static func letter(_ letter: String) -> ItemID { ItemID(.letter, letter) }
    public static func diphthong(_ text: String) -> ItemID { ItemID(.diphthong, text) }
    public static func syllable(_ text: String) -> ItemID { ItemID(.syllable, text) }
    public static func word(_ id: String) -> ItemID { ItemID(.word, id) }
    public static func sentence(_ id: String) -> ItemID { ItemID(.sentence, id) }
    public static func story(_ id: String) -> ItemID { ItemID(.story, id) }
    public static func storyQuestion(_ story: String, _ index: Int) -> ItemID { ItemID(.storyQuestion, "\(story)#\(index)") }
    public static func number(_ value: Int) -> ItemID { ItemID(.number, String(value)) }
    public static func comparison(_ value: Int) -> ItemID { ItemID(.comparison, String(value)) }
    public static func sequence(_ value: Int) -> ItemID { ItemID(.sequence, String(value)) }
    public static func parity(_ value: Int) -> ItemID { ItemID(.parity, String(value)) }
    public static func tens(_ value: Int) -> ItemID { ItemID(.tens, String(value)) }
    public static func addition(_ a: Int, _ b: Int) -> ItemID { ItemID(.addition, "\(a)+\(b)") }
    public static func subtraction(_ a: Int, _ b: Int) -> ItemID { ItemID(.subtraction, "\(a)-\(b)") }
    public static func multiplication(_ a: Int, _ b: Int) -> ItemID { ItemID(.multiplication, "\(a)x\(b)") }
    public static func money(_ cents: Int) -> ItemID { ItemID(.money, String(cents)) }
    public static func clock(_ hour: Int, _ minute: Int) -> ItemID { ItemID(.clock, "\(hour).\(minute)") }
    public static func shape(_ id: String) -> ItemID { ItemID(.shape, id) }
    public static func pattern(_ id: String) -> ItemID { ItemID(.pattern, id) }
    public static func problem(_ id: String) -> ItemID { ItemID(.problem, id) }

    // MARK: Parsing

    /// The single integer of number-like items.
    public var intValue: Int? { Int(value) }

    /// The two operands of "3+4", "9-4", "2x7" or "3.15".
    public var operands: (Int, Int)? {
        let separators: Set<Character> = ["+", "-", "x", ".", "#"]
        let text = value
        guard let index = text.dropFirst().firstIndex(where: { separators.contains($0) }),
              let a = Int(text[..<index]), let b = Int(text[text.index(after: index)...]) else { return nil }
        return (a, b)
    }

    /// The story identifier and question index of "storyq:a-praia#1".
    public var storyQuestion: (story: String, index: Int)? {
        guard family == .storyQuestion, let hash = value.lastIndex(of: "#"),
              let index = Int(value[value.index(after: hash)...]) else { return nil }
        return (String(value[..<hash]), index)
    }
}

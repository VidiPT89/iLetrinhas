import Foundation

// Everything the child reads or hears lives in JSON files under Resources/Content/pt-PT.
// These types mirror those files. Nothing here is written in the views.

public struct WordEntry: Codable, Sendable, Hashable, Identifiable {
    public let id: String
    public let text: String
    public let syllables: [String]
    public let emoji: String
    public let article: String
    public let category: String
    public let level: Int
    public let cases: [String]

    public init(id: String, text: String, syllables: [String], emoji: String, article: String,
                category: String, level: Int, cases: [String] = []) {
        self.id = id
        self.text = text
        self.syllables = syllables
        self.emoji = emoji
        self.article = article
        self.category = category
        self.level = level
        self.cases = cases
    }

    /// First letter without accent: "água" starts with "a".
    public var initialLetter: String {
        String(text.foldedForMatching.prefix(1))
    }

    /// The letters used by the movable letters dictation ("pão" gives p, ã, o).
    public var letters: [String] {
        text.filter { $0 != "-" }.map(String.init)
    }

    /// Syllables as the child hears them, without the hyphen of compound words.
    public var spokenSyllables: [String] {
        syllables.map { $0.replacingOccurrences(of: "-", with: "") }
    }
}

public struct LetterEntry: Codable, Sendable, Hashable {
    public let letter: String
    public let name: String
    public let example: String?

    public init(letter: String, name: String, example: String? = nil) {
        self.letter = letter
        self.name = name
        self.example = example
    }
}

public struct LettersFile: Codable, Sendable {
    public let letters: [LetterEntry]
    /// Groups of letters children mix up (b, d, p, q), used for harder choices.
    public let confusables: [[String]]

    public init(letters: [LetterEntry], confusables: [[String]]) {
        self.letters = letters
        self.confusables = confusables
    }
}

public struct ReadingCase: Codable, Sendable, Hashable, Identifiable {
    public let id: String
    /// What is shown to the child, for example "nh" or "ce ci".
    public let label: String
    /// The spellings that mark the case inside a word, in order of preference.
    public let spellings: [String]
    /// Spellings offered as wrong answers when completing a word.
    public let rivals: [String]

    public init(id: String, label: String, spellings: [String], rivals: [String]) {
        self.id = id
        self.label = label
        self.spellings = spellings
        self.rivals = rivals
    }
}

public struct SentenceEntry: Codable, Sendable, Hashable, Identifiable {
    public let id: String
    public let text: String
    public let emoji: String
    public let blankIndex: Int
    public let distractors: [String]
    public let level: Int

    public init(id: String, text: String, emoji: String, blankIndex: Int, distractors: [String], level: Int) {
        self.id = id
        self.text = text
        self.emoji = emoji
        self.blankIndex = blankIndex
        self.distractors = distractors
        self.level = level
    }

    /// Words as written, with the final punctuation kept on the last word.
    public var tokens: [String] {
        text.split(separator: " ").map(String.init)
    }

    /// Words without the punctuation at the end of the sentence.
    public var words: [String] {
        tokens.map { $0.trimmingCharacters(in: CharacterSet(charactersIn: ".!?,;:«»")) }
    }

    public var endPunctuation: String {
        guard let last = text.last, ".!?".contains(last) else { return "" }
        return String(last)
    }
}

public struct StoryPage: Codable, Sendable, Hashable {
    public let text: String
    public let emoji: String

    public init(text: String, emoji: String) {
        self.text = text
        self.emoji = emoji
    }
}

public struct StoryQuestion: Codable, Sendable, Hashable {
    public let text: String
    public let options: [String]
    public let answer: Int

    public init(text: String, options: [String], answer: Int) {
        self.text = text
        self.options = options
        self.answer = answer
    }
}

public struct Story: Codable, Sendable, Hashable, Identifiable {
    public let id: String
    public let title: String
    public let setting: String
    public let emoji: String
    public let level: Int
    public let pages: [StoryPage]
    public let questions: [StoryQuestion]

    public init(id: String, title: String, setting: String, emoji: String, level: Int,
                pages: [StoryPage], questions: [StoryQuestion]) {
        self.id = id
        self.title = title
        self.setting = setting
        self.emoji = emoji
        self.level = level
        self.pages = pages
        self.questions = questions
    }
}

public struct Problem: Codable, Sendable, Hashable, Identifiable {
    public let id: String
    public let text: String
    public let answer: Int
    public let operation: String
    public let level: Int
    public let emoji: String

    public init(id: String, text: String, answer: Int, operation: String, level: Int, emoji: String) {
        self.id = id
        self.text = text
        self.answer = answer
        self.operation = operation
        self.level = level
        self.emoji = emoji
    }
}

public struct ShapeEntry: Codable, Sendable, Hashable, Identifiable {
    public let id: String
    public let name: String
    public let article: String
    public let sides: Int

    public init(id: String, name: String, article: String, sides: Int) {
        self.id = id
        self.name = name
        self.article = article
        self.sides = sides
    }
}

public struct MathsContent: Codable, Sendable {
    public let countables: [String]
    public let shapes: [ShapeEntry]
    public let patternRules: [String]
    public let patternSymbols: [[String]]
    public let patternSteps: [Int]
    public let coins: [Int]
    public let notes: [Int]
    public let prices: [PricedItem]

    public struct PricedItem: Codable, Sendable, Hashable {
        public let emoji: String
        public let name: String
        public let cents: Int

        public init(emoji: String, name: String, cents: Int) {
            self.emoji = emoji
            self.name = name
            self.cents = cents
        }
    }

    public init(countables: [String], shapes: [ShapeEntry], patternRules: [String], patternSymbols: [[String]],
                patternSteps: [Int], coins: [Int], notes: [Int], prices: [PricedItem]) {
        self.countables = countables
        self.shapes = shapes
        self.patternRules = patternRules
        self.patternSymbols = patternSymbols
        self.patternSteps = patternSteps
        self.coins = coins
        self.notes = notes
        self.prices = prices
    }
}

public struct StickerEntry: Codable, Sendable, Hashable, Identifiable {
    public let id: String
    public let name: String
    public let nameEN: String
    public let emoji: String
    public let group: String

    public init(id: String, name: String, nameEN: String, emoji: String, group: String) {
        self.id = id
        self.name = name
        self.nameEN = nameEN
        self.emoji = emoji
        self.group = group
    }
}

public struct StickerGroup: Codable, Sendable, Hashable, Identifiable {
    public let id: String
    public let name: String
    public let nameEN: String

    public init(id: String, name: String, nameEN: String) {
        self.id = id
        self.name = name
        self.nameEN = nameEN
    }
}

public struct StickersFile: Codable, Sendable {
    public let groups: [StickerGroup]
    public let stickers: [StickerEntry]

    public init(groups: [StickerGroup], stickers: [StickerEntry]) {
        self.groups = groups
        self.stickers = stickers
    }
}

/// Everything the mascot says. Always European Portuguese, whatever the language of the parents' area.
public struct PromptsFile: Codable, Sendable {
    public let prompts: [String: String]
    public let praise: [String]
    public let encourage: [String]
    public let reveal: [String]
    public let greetings: [String]
    public let farewell: [String]

    public init(prompts: [String: String], praise: [String], encourage: [String], reveal: [String],
                greetings: [String], farewell: [String]) {
        self.prompts = prompts
        self.praise = praise
        self.encourage = encourage
        self.reveal = reveal
        self.greetings = greetings
        self.farewell = farewell
    }
}

// MARK: Handwriting

public struct GlyphMetrics: Codable, Sendable, Hashable {
    public let ascender: Double
    public let xHeight: Double
    public let baseline: Double
    public let descender: Double

    public init(ascender: Double, xHeight: Double, baseline: Double, descender: Double) {
        self.ascender = ascender
        self.xHeight = xHeight
        self.baseline = baseline
        self.descender = descender
    }
}

public struct Glyph: Codable, Sendable, Hashable {
    public let width: Double
    /// One path per pen movement, in writing order, written as "M x y L x y C ...".
    public let strokes: [String]

    public init(width: Double, strokes: [String]) {
        self.width = width
        self.strokes = strokes
    }
}

public struct GlyphSet: Codable, Sendable {
    public let style: String
    public let metrics: GlyphMetrics
    public let glyphs: [String: Glyph]

    public init(style: String, metrics: GlyphMetrics, glyphs: [String: Glyph]) {
        self.style = style
        self.metrics = metrics
        self.glyphs = glyphs
    }
}

public enum LetterStyle: String, Codable, Sendable, CaseIterable, Identifiable {
    case print, cursive
    public var id: String { rawValue }
}

// MARK: Curriculum

public struct UnitSource: Codable, Sendable, Hashable {
    public let type: String
    public var letters: [String]?
    public var items: [String]?
    public var level: Int?
    public var part: Int?
    public var parts: Int?
    public var caseID: String?
    public var story: String?
    public var min: Int?
    public var max: Int?
    public var table: Int?
    public var mode: String?
    public var limit: Int?
    public var group: Int?

    public init(type: String) {
        self.type = type
    }
}

public struct UnitDefinition: Codable, Sendable, Hashable {
    public let id: String
    public let title: String
    public let titleEN: String
    public let emoji: String
    public let source: UnitSource
    public let kinds: [String]

    public init(id: String, title: String, titleEN: String, emoji: String, source: UnitSource, kinds: [String]) {
        self.id = id
        self.title = title
        self.titleEN = titleEN
        self.emoji = emoji
        self.source = source
        self.kinds = kinds
    }
}

public struct WorldDefinition: Codable, Sendable, Hashable {
    public let id: String
    public let title: String
    public let titleEN: String
    public let emoji: String
    public let units: [UnitDefinition]

    public init(id: String, title: String, titleEN: String, emoji: String, units: [UnitDefinition]) {
        self.id = id
        self.title = title
        self.titleEN = titleEN
        self.emoji = emoji
        self.units = units
    }
}

public struct CurriculumFile: Codable, Sendable {
    public let vowels: [String]
    public let diphthongs: [String]
    public let consonantOrder: [String]
    public let extraLetters: [String]
    public let lettersPerUnit: Int
    public let consonantsPerSyllableUnit: Int
    /// Vowels each consonant is joined with at first ("c" only with a, o, u). Missing means all five.
    public let syllableVowels: [String: [String]]
    public let cases: [ReadingCase]
    public let worlds: [WorldDefinition]

    public init(vowels: [String], diphthongs: [String], consonantOrder: [String], extraLetters: [String],
                lettersPerUnit: Int, consonantsPerSyllableUnit: Int, syllableVowels: [String: [String]],
                cases: [ReadingCase], worlds: [WorldDefinition]) {
        self.vowels = vowels
        self.diphthongs = diphthongs
        self.consonantOrder = consonantOrder
        self.extraLetters = extraLetters
        self.lettersPerUnit = lettersPerUnit
        self.consonantsPerSyllableUnit = consonantsPerSyllableUnit
        self.syllableVowels = syllableVowels
        self.cases = cases
        self.worlds = worlds
    }
}

import Foundation

/// All the content, loaded once, with the lookups the exercise generators need.
public struct ContentLibrary: Sendable {
    public let words: [WordEntry]
    public let letters: LettersFile
    public let sentences: [SentenceEntry]
    public let stories: [Story]
    public let problems: [Problem]
    public let maths: MathsContent
    public let curriculum: CurriculumFile
    public let stickers: StickersFile
    public let prompts: PromptsFile
    public let glyphSets: [LetterStyle: GlyphSet]

    private let wordsByID: [String: WordEntry]
    private let lettersByID: [String: LetterEntry]
    private let sentencesByID: [String: SentenceEntry]
    private let storiesByID: [String: Story]
    private let problemsByID: [String: Problem]
    private let casesByID: [String: ReadingCase]
    private let shapesByID: [String: ShapeEntry]

    public init(words: [WordEntry], letters: LettersFile, sentences: [SentenceEntry], stories: [Story],
                problems: [Problem], maths: MathsContent, curriculum: CurriculumFile, stickers: StickersFile,
                prompts: PromptsFile, glyphSets: [LetterStyle: GlyphSet]) {
        self.words = words
        self.letters = letters
        self.sentences = sentences
        self.stories = stories
        self.problems = problems
        self.maths = maths
        self.curriculum = curriculum
        self.stickers = stickers
        self.prompts = prompts
        self.glyphSets = glyphSets
        wordsByID = Dictionary(words.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        lettersByID = Dictionary(letters.letters.map { ($0.letter, $0) }, uniquingKeysWith: { first, _ in first })
        sentencesByID = Dictionary(sentences.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        storiesByID = Dictionary(stories.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        problemsByID = Dictionary(problems.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        casesByID = Dictionary(curriculum.cases.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        shapesByID = Dictionary(maths.shapes.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    public func word(_ id: String) -> WordEntry? { wordsByID[id] }
    public func letter(_ letter: String) -> LetterEntry? { lettersByID[letter] }
    public func sentence(_ id: String) -> SentenceEntry? { sentencesByID[id] }
    public func story(_ id: String) -> Story? { storiesByID[id] }
    public func problem(_ id: String) -> Problem? { problemsByID[id] }
    public func readingCase(_ id: String) -> ReadingCase? { casesByID[id] }
    public func shape(_ id: String) -> ShapeEntry? { shapesByID[id] }

    public func glyph(_ character: String, style: LetterStyle) -> Glyph? {
        glyphSets[style]?.glyphs[character] ?? glyphSets[.print]?.glyphs[character]
    }

    public func metrics(style: LetterStyle) -> GlyphMetrics {
        glyphSets[style]?.metrics ?? glyphSets[.print]?.metrics
            ?? GlyphMetrics(ascender: 15, xHeight: 45, baseline: 75, descender: 95)
    }

    /// Words that are good examples of the sound of a letter at the start.
    /// "cebola" is left out for "c", and "girafa" for "g", because the letter sounds different there.
    public func wordsStarting(with letter: String) -> [WordEntry] {
        let softVowels: Set<Character> = ["e", "i"]
        return words.filter { word in
            guard word.initialLetter == letter else { return false }
            let folded = Array(word.text.foldedForMatching)
            let second = folded.count > 1 ? folded[1] : " "
            switch letter {
            case "c": return second != "h" && !softVowels.contains(second)
            case "g": return !softVowels.contains(second)
            default: return true
            }
        }
    }

    /// Words with a syllable that holds the diphthong ("pai" for "ai").
    public func words(containingDiphthong diphthong: String) -> [WordEntry] {
        words.filter { word in
            word.spokenSyllables.contains { syllable in
                guard let range = syllable.range(of: diphthong) else { return false }
                // "ou" inside "ouro" counts, "ai" inside "sa-í-da" never appears because the hiatus splits it.
                return !syllable[range].isEmpty
            }
        }
    }

    public func words(startingWithSyllable syllable: String) -> [WordEntry] {
        words.filter { $0.spokenSyllables.first == syllable }
    }

    public func words(withCase caseID: String) -> [WordEntry] {
        words.filter { $0.cases.contains(caseID) }
    }

    public func words(level: Int) -> [WordEntry] {
        words.filter { $0.level == level }
    }

    /// The spoken name of a letter ("pê"), or the letter itself when unknown.
    public func name(ofLetter letter: String) -> String {
        lettersByID[letter]?.name ?? letter
    }

    /// The word used to illustrate a letter: the one chosen in the file, or the first that fits.
    public func exampleWord(forLetter letter: String) -> WordEntry? {
        if let id = lettersByID[letter]?.example, let word = wordsByID[id] { return word }
        return wordsStarting(with: letter).min { ($0.level, $0.text.count) < ($1.level, $1.text.count) }
    }

    /// Letters that look or sound alike, used to make a choice harder.
    public func confusables(of letter: String) -> [String] {
        letters.confusables.first { $0.contains(letter) }?.filter { $0 != letter } ?? []
    }

    public var alphabet: [String] {
        letters.letters.map(\.letter)
    }
}

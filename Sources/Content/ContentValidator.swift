import Foundation
import LearningCore

/// Checks that the content is coherent before a child ever sees it.
/// Used by the tests, and by the app in debug builds.
public struct ContentValidator: Sendable {
    public struct Issue: Sendable, Hashable, CustomStringConvertible {
        public let file: String
        public let message: String
        public var description: String { "\(file): \(message)" }
    }

    public let library: ContentLibrary

    public init(library: ContentLibrary) {
        self.library = library
    }

    public func validate() -> [Issue] {
        words() + letters() + sentences() + stories() + problems() + glyphs() + curriculum() + stickers()
    }

    func words() -> [Issue] {
        var issues: [Issue] = []
        func report(_ message: String) { issues.append(Issue(file: "words.json", message: message)) }
        var ids = Set<String>(), emoji = Set<String>()
        let caseIDs = Set(library.curriculum.cases.map(\.id))
        for word in library.words {
            if !ids.insert(word.id).inserted { report("duplicate id \(word.id)") }
            if !emoji.insert(word.emoji).inserted { report("emoji \(word.emoji) used twice (\(word.id))") }
            if word.syllables.joined() != word.text { report("syllables of \(word.id) do not add up to \(word.text)") }
            if word.syllables.contains(where: \.isEmpty) { report("empty syllable in \(word.id)") }
            if word.emoji.isEmpty { report("\(word.id) has no illustration") }
            if !(1 ... 3).contains(word.level) { report("\(word.id) has level \(word.level)") }
            if !["o", "a", "os", "as"].contains(word.article) { report("\(word.id) has article \(word.article)") }
            if word.text != word.text.lowercased() { report("\(word.id) is not lowercase") }
            for id in word.cases where !caseIDs.contains(id) { report("\(word.id) has unknown case \(id)") }
        }
        return issues
    }

    func letters() -> [Issue] {
        var issues: [Issue] = []
        func report(_ message: String) { issues.append(Issue(file: "letters.json", message: message)) }
        let file = library.curriculum
        let known = Set(library.alphabet)
        for letter in file.vowels + file.consonantOrder + file.extraLetters where !known.contains(letter) {
            report("letter \(letter) of the curriculum has no entry")
        }
        if Set(file.vowels + file.consonantOrder + file.extraLetters).count != 26 { report("the alphabet does not have 26 letters") }
        for entry in library.letters.letters {
            if entry.name.isEmpty { report("\(entry.letter) has no name") }
            if let example = entry.example, library.word(example) == nil { report("example \(example) of \(entry.letter) is not a word") }
        }
        for letter in file.vowels + file.consonantOrder where library.wordsStarting(with: letter).isEmpty {
            report("no word starts with \(letter)")
        }
        return issues
    }

    func sentences() -> [Issue] {
        var issues: [Issue] = []
        func report(_ message: String) { issues.append(Issue(file: "sentences.json", message: message)) }
        var ids = Set<String>(), emoji = Set<String>()
        for sentence in library.sentences {
            if !ids.insert(sentence.id).inserted { report("duplicate id \(sentence.id)") }
            if !emoji.insert(sentence.emoji).inserted { report("emoji \(sentence.emoji) used twice (\(sentence.id))") }
            let words = sentence.words
            if words.count < 2 { report("\(sentence.id) is too short") }
            if !words.indices.contains(sentence.blankIndex) || sentence.blankIndex == 0 {
                report("\(sentence.id) has a bad blankIndex")
            } else if sentence.distractors.contains(words[sentence.blankIndex]) {
                report("\(sentence.id) lists the right answer as a distractor")
            }
            if sentence.distractors.count < 2 { report("\(sentence.id) needs 2 distractors") }
            if sentence.endPunctuation.isEmpty { report("\(sentence.id) has no final punctuation") }
        }
        return issues
    }

    func stories() -> [Issue] {
        var issues: [Issue] = []
        func report(_ message: String) { issues.append(Issue(file: "stories.json", message: message)) }
        var ids = Set<String>()
        for story in library.stories {
            if !ids.insert(story.id).inserted { report("duplicate id \(story.id)") }
            if story.pages.count < 3 { report("\(story.id) has fewer than 3 pages") }
            if !(2 ... 3).contains(story.questions.count) { report("\(story.id) needs 2 or 3 questions") }
            for (index, question) in story.questions.enumerated() {
                if !question.options.indices.contains(question.answer) { report("\(story.id) question \(index): answer not among the options") }
                if Set(question.options).count != question.options.count { report("\(story.id) question \(index): repeated option") }
            }
        }
        return issues
    }

    func problems() -> [Issue] {
        var issues: [Issue] = []
        for problem in library.problems {
            if problem.answer < 0 { issues.append(Issue(file: "problems.json", message: "\(problem.id) has a negative answer")) }
            if !["add", "sub", "mul"].contains(problem.operation) {
                issues.append(Issue(file: "problems.json", message: "\(problem.id) has operation \(problem.operation)"))
            }
        }
        return issues
    }

    func glyphs() -> [Issue] {
        var issues: [Issue] = []
        let lower = library.alphabet + ["ç"]
        for style in LetterStyle.allCases {
            let file = "glyphs-\(style.rawValue).json"
            guard let set = library.glyphSets[style] else {
                issues.append(Issue(file: file, message: "missing"))
                continue
            }
            var required = lower + lower.map { $0.uppercased() }
            if style == .print { required += (0 ... 9).map(String.init) }
            for character in required {
                guard let glyph = set.glyphs[character] else {
                    issues.append(Issue(file: file, message: "no glyph for \(character)"))
                    continue
                }
                if glyph.strokes.isEmpty { issues.append(Issue(file: file, message: "\(character) has no strokes")) }
                for stroke in glyph.strokes where StrokePath(stroke) == nil {
                    issues.append(Issue(file: file, message: "\(character) has a stroke that cannot be read"))
                }
            }
        }
        return issues
    }

    func curriculum() -> [Issue] {
        var issues: [Issue] = []
        func report(_ message: String) { issues.append(Issue(file: "curriculum.json", message: message)) }
        let known = Set(ExerciseKind.allCases.map(\.rawValue))
        var ids = Set<String>()
        for world in library.curriculum.worlds {
            for unit in world.units {
                for kind in unit.kinds where !known.contains(kind) { report("\(unit.id) uses unknown exercise \(kind)") }
            }
        }
        let built = Curriculum(library: library)
        let factory = ExerciseFactory(library: library)
        for unit in built.allUnits {
            if !ids.insert(unit.id).inserted { report("duplicate unit \(unit.id)") }
            if unit.items.count < 2, unit.storyID == nil { report("\(unit.id) has only \(unit.items.count) items") }
            for item in unit.items where factory.applicableKinds(unit.kinds, for: item).filter({ !$0.isIntroduction }).isEmpty
                && item.family != .story {
                report("\(unit.id): no exercise fits \(item)")
            }
        }
        for readingCase in library.curriculum.cases where library.words(withCase: readingCase.id).isEmpty
            && built.allUnits.contains(where: { $0.id.hasSuffix(readingCase.id) }) {
            report("no word has the case \(readingCase.id)")
        }
        return issues
    }

    func stickers() -> [Issue] {
        var issues: [Issue] = []
        var ids = Set<String>()
        let groups = Set(library.stickers.groups.map(\.id))
        for sticker in library.stickers.stickers {
            if !ids.insert(sticker.id).inserted { issues.append(Issue(file: "stickers.json", message: "duplicate \(sticker.id)")) }
            if !groups.contains(sticker.group) { issues.append(Issue(file: "stickers.json", message: "\(sticker.id) has unknown group")) }
        }
        return issues
    }

    // MARK: European Portuguese only

    /// Every piece of text a child can read or hear.
    public func allChildFacingText() -> [String] {
        var texts: [String] = library.words.map(\.text)
        texts += library.sentences.flatMap { [$0.text] + $0.distractors }
        texts += library.stories.flatMap { story in
            [story.title] + story.pages.map(\.text) + story.questions.flatMap { [$0.text] + $0.options }
        }
        texts += library.problems.map(\.text)
        texts += library.prompts.prompts.values
        texts += library.prompts.praise + library.prompts.encourage + library.prompts.reveal
        texts += library.prompts.greetings + library.prompts.farewell
        texts += library.letters.letters.map(\.name)
        texts += library.maths.shapes.map(\.name) + library.maths.prices.map(\.name)
        texts += library.stickers.stickers.map(\.name) + library.stickers.groups.map(\.name)
        texts += library.curriculum.worlds.flatMap { world in [world.title] + world.units.map(\.title) }
        return texts
    }

    /// Terms of a blocklist found in a text, matched as whole words, ignoring case.
    public static func brazilianTerms(in text: String, blocklist: [String]) -> [String] {
        let lowered = " " + text.lowercased() + " "
        let boundary = CharacterSet.letters.union(.decimalDigits)
        return blocklist.filter { term in
            var searchRange = lowered.startIndex ..< lowered.endIndex
            while let range = lowered.range(of: term, range: searchRange) {
                let before = lowered[lowered.index(before: range.lowerBound)].unicodeScalars.first
                let after = lowered[range.upperBound].unicodeScalars.first
                let cleanBefore = before.map { !boundary.contains($0) } ?? true
                let cleanAfter = after.map { !boundary.contains($0) } ?? true
                if cleanBefore, cleanAfter { return true }
                searchRange = range.upperBound ..< lowered.endIndex
            }
            return false
        }
    }

    public static func parseBlocklist(_ contents: String) -> [String] {
        contents.split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
            .filter { !$0.isEmpty && !$0.hasPrefix("#") }
    }
}

import Foundation

/// Builds one exercise of a given type for a given item, from the content files.
/// Returns nil when the content cannot support that type for that item (for example a letter with no words).
public struct ExerciseFactory: Sendable {
    public let library: ContentLibrary

    public init(library: ContentLibrary) {
        self.library = library
    }

    /// What a generator needs to know about the child at this moment.
    public struct Context: Sendable {
        /// 1 to 3, from the difficulty tracker.
        public var level: Int
        /// Leitner box of the item, used to fade visual help.
        public var box: Int
        public var serial: Int

        public init(level: Int = 2, box: Int = 0, serial: Int = 0) {
            self.level = level
            self.box = box
            self.serial = serial
        }

        var optionCount: Int { Swift.min(Swift.max(level, 1), 3) + 1 }
    }

    public func make(_ kind: ExerciseKind, item: ItemID, context: Context,
                     using rng: inout SeededGenerator) -> Exercise? {
        var builder = Builder(factory: self, kind: kind, item: item, context: context)
        switch kind {
        case .letterListen, .letterFind, .letterInitialSound, .letterWhichStarts, .letterMatchCase, .letterPairs,
             .letterTraceLower, .letterTraceUpper, .diphthongListen, .diphthongFind, .diphthongInWord:
            return letterExercise(&builder, using: &rng)
        case .syllableBlend, .syllableFind, .syllableInitial, .wordClap, .wordCountSyllables, .wordBuildSyllables,
             .wordMissingSyllable, .wordReadMatch, .wordPictureMatch, .caseFind, .caseComplete,
             .wordDictationLetters, .wordDictationSyllables:
            return wordExercise(&builder, using: &rng)
        case .sentenceOrder, .sentenceComplete, .sentenceMatchPicture, .sentencePictureMatch, .sentenceListenOrder,
             .storyRead, .storyQuestion:
            return sentenceExercise(&builder, using: &rng)
        default:
            return mathsExercise(&builder, using: &rng)
        }
    }

    /// The exercise types of a unit that make sense for an item.
    public func applicableKinds(_ kinds: [ExerciseKind], for item: ItemID) -> [ExerciseKind] {
        kinds.filter { Self.families(for: $0).contains(item.family ?? .word) }
    }

    static func families(for kind: ExerciseKind) -> Set<ItemID.Family> {
        switch kind {
        case .letterListen, .letterFind, .letterInitialSound, .letterWhichStarts, .letterMatchCase, .letterPairs,
             .letterTraceLower, .letterTraceUpper:
            return [.letter]
        case .diphthongListen, .diphthongFind, .diphthongInWord:
            return [.diphthong]
        case .syllableBlend, .syllableFind, .syllableInitial:
            return [.syllable]
        case .wordClap, .wordCountSyllables, .wordBuildSyllables, .wordMissingSyllable, .wordReadMatch,
             .wordPictureMatch, .caseFind, .caseComplete, .wordDictationLetters, .wordDictationSyllables:
            return [.word]
        case .sentenceOrder, .sentenceComplete, .sentenceMatchPicture, .sentencePictureMatch, .sentenceListenOrder:
            return [.sentence]
        case .storyRead: return [.story]
        case .storyQuestion: return [.storyQuestion]
        case .numberCount, .numberTapCount, .numberFind, .numberTrace: return [.number]
        case .numberCompareGroups, .numberCompareNumbers: return [.comparison]
        case .numberOrder, .numberSequence: return [.sequence]
        case .numberParity: return [.parity]
        case .numberTensUnits, .numberCompose: return [.tens]
        case .addition: return [.addition]
        case .subtraction: return [.subtraction]
        case .multiplication, .multiplicationGroups: return [.multiplication]
        case .moneyCount, .moneyPay: return [.money]
        case .clockRead, .clockDigital: return [.clock]
        case .shapeName, .shapeFind, .shapeSides: return [.shape]
        case .patternNext: return [.pattern]
        case .problem: return [.problem]
        }
    }

    // MARK: Prompts

    /// Fills a prompt template. "{x}" is replaced by what the cue shows, and spoken as the cue itself.
    public func prompt(_ key: String, _ cue: AudioCue? = nil, extra: [AudioCue] = []) -> Prompt {
        let template = library.prompts.prompts[key] ?? key
        guard let cue, let range = template.range(of: "{x}") else {
            return Prompt(text: template.replacingOccurrences(of: "{x}", with: ""), cues: [.phrase(template)] + extra)
        }
        let before = String(template[..<range.lowerBound])
        let after = String(template[range.upperBound...])
        var cues: [AudioCue] = []
        let spokenBefore = before.trimmingCharacters(in: .whitespaces)
        if !spokenBefore.isEmpty { cues.append(.phrase(spokenBefore)) }
        cues.append(cue)
        let spokenAfter = after.trimmingCharacters(in: CharacterSet(charactersIn: " .?!,"))
        if !spokenAfter.isEmpty { cues.append(.phrase(spokenAfter)) }
        return Prompt(text: before + Self.display(cue) + after, cues: cues + extra)
    }

    static func display(_ cue: AudioCue) -> String {
        switch cue {
        case let .phrase(text): return text
        case let .letterName(letter): return letter.uppercased()
        case let .letterSound(letter): return letter
        case let .diphthong(text), let .syllable(text): return text
        case let .word(_, text): return text
        case let .sentence(_, text): return text
        case let .number(value): return String(value)
        }
    }

    // MARK: Builder

    struct Builder {
        let factory: ExerciseFactory
        let kind: ExerciseKind
        let item: ItemID
        let context: Context

        var library: ContentLibrary { factory.library }

        func exercise(prompt: Prompt, stimulus: Stimulus = .none, interaction: Interaction,
                      hint: Prompt? = nil, reveal: [AudioCue] = []) -> Exercise {
            Exercise(id: "\(kind.rawValue)|\(item.raw)|\(context.serial)", kind: kind, item: item, prompt: prompt,
                     stimulus: stimulus, interaction: interaction, hint: hint, reveal: reveal)
        }

        /// A choice with the right answer and some wrong ones, shuffled. Nil when there is nothing to choose from.
        func choice(correct: ChoiceContent, spoken: AudioCue? = nil, wrong: [(ChoiceContent, AudioCue?)],
                    count: Int? = nil, using rng: inout SeededGenerator) -> Interaction? {
            let wanted = Swift.max((count ?? context.optionCount) - 1, 1)
            var seen: Set<ChoiceContent> = [correct]
            var picked: [(ChoiceContent, AudioCue?)] = []
            for candidate in wrong where picked.count < wanted {
                if seen.insert(candidate.0).inserted { picked.append(candidate) }
            }
            guard !picked.isEmpty else { return nil }
            var all = picked + [(correct, spoken)]
            all.shuffle(using: &rng)
            let options = all.enumerated().map { ChoiceOption(id: $0.offset, content: $0.element.0, spoken: $0.element.1) }
            guard let index = options.firstIndex(where: { $0.content == correct }) else { return nil }
            return .choice(options: options, correct: index)
        }

        func numberChoice(correct: Int, candidates: [Int], count: Int? = nil,
                          using rng: inout SeededGenerator) -> Interaction? {
            let wrong = candidates.filter { $0 >= 0 && $0 != correct }.shuffled(using: &rng)
                .map { (ChoiceContent.text(String($0)), AudioCue?.some(.number($0))) }
            return choice(correct: .text(String(correct)), spoken: .number(correct), wrong: wrong, count: count, using: &rng)
        }

        /// Pieces to put in order, never handed over already in the right order.
        /// Nil when they cannot be mixed up (a word like "papa" has two identical syllables).
        func order(_ solution: [String], extra: [String] = [], style: OrderStyle,
                   using rng: inout SeededGenerator) -> Interaction? {
            var pool = (solution + extra).shuffled(using: &rng)
            var attempts = 0
            while Array(pool.prefix(solution.count)) == solution, attempts < pool.count {
                pool.append(pool.removeFirst())
                attempts += 1
            }
            guard Array(pool.prefix(solution.count)) != solution else { return nil }
            return .order(pool: pool, solution: solution, style: style)
        }

        func wordCue(_ word: WordEntry) -> AudioCue { .word(id: word.id, text: word.text) }
    }
}

import Foundation

/// Every type of exercise in the app. The raw value is what the curriculum file uses.
public enum ExerciseKind: String, Codable, Sendable, CaseIterable {
    // World 1: letters and sounds
    case letterListen = "letter.listen"
    case letterFind = "letter.find"
    case letterInitialSound = "letter.initialSound"
    case letterWhichStarts = "letter.whichStarts"
    case letterMatchCase = "letter.matchCase"
    case letterPairs = "letter.pairs"
    case letterTraceLower = "letter.trace.lower"
    case letterTraceUpper = "letter.trace.upper"
    case diphthongListen = "diph.listen"
    case diphthongFind = "diph.find"
    case diphthongInWord = "diph.inWord"
    // World 2: syllables and words
    case syllableBlend = "syl.blend"
    case syllableFind = "syl.find"
    case syllableInitial = "syl.initial"
    case wordClap = "word.clap"
    case wordCountSyllables = "word.countSyllables"
    case wordBuildSyllables = "word.build.syllables"
    case wordMissingSyllable = "word.missingSyllable"
    case wordReadMatch = "word.readMatch"
    case wordPictureMatch = "word.pictureMatch"
    case caseFind = "case.find"
    case caseComplete = "case.complete"
    case wordDictationLetters = "word.dictation.letters"
    case wordDictationSyllables = "word.dictation.syllables"
    // World 3: sentences and stories
    case sentenceOrder = "sent.order"
    case sentenceComplete = "sent.complete"
    case sentenceMatchPicture = "sent.matchPicture"
    case sentencePictureMatch = "sent.pictureMatch"
    case sentenceListenOrder = "sent.listenOrder"
    case storyRead = "story.read"
    case storyQuestion = "story.question"
    // World 4: numbers and sums
    case numberCount = "num.count"
    case numberTapCount = "num.tapCount"
    case numberFind = "num.find"
    case numberTrace = "num.trace"
    case numberCompareGroups = "num.compare.groups"
    case numberCompareNumbers = "num.compare.numbers"
    case numberOrder = "num.order"
    case numberSequence = "num.sequence"
    case numberParity = "num.parity"
    case numberTensUnits = "num.tensUnits"
    case numberCompose = "num.compose"
    case addition = "add"
    case subtraction = "sub"
    case multiplication = "mul"
    case multiplicationGroups = "mul.groups"
    case moneyCount = "money.count"
    case moneyPay = "money.pay"
    case clockRead = "clock.read"
    case clockDigital = "clock.digital"
    case shapeName = "shape.name"
    case shapeFind = "shape.find"
    case shapeSides = "shape.sides"
    case patternNext = "pattern.next"
    case problem = "problem"

    /// Exercises that only present something new. They are not right or wrong.
    public var isIntroduction: Bool {
        switch self {
        case .letterListen, .diphthongListen, .storyRead: return true
        default: return false
        }
    }
}

// MARK: What the mascot says

/// One piece of something said aloud. Recorded audio is looked up by key, with speech as the fallback.
public enum AudioCue: Sendable, Hashable {
    case phrase(String)
    case letterName(String)
    case letterSound(String)
    case diphthong(String)
    case syllable(String)
    case word(id: String, text: String)
    case sentence(id: String, text: String)
    case number(Int)
}

public struct Prompt: Sendable, Hashable {
    /// The short instruction shown under the mascot.
    public let text: String
    /// What is said aloud, piece by piece.
    public let cues: [AudioCue]

    public init(text: String, cues: [AudioCue]) {
        self.text = text
        self.cues = cues
    }
}

// MARK: What is shown

public enum ShapeKind: String, Sendable, Codable, CaseIterable {
    case circle = "circulo", triangle = "triangulo", square = "quadrado", rectangle = "retangulo"
    case pentagon = "pentagono", hexagon = "hexagono"
}

/// The thing the question is about, shown big in the middle of the screen.
public enum Stimulus: Sendable, Hashable {
    case none
    case emoji(String)
    case word(String)
    case letter(upper: String, lower: String)
    case bigText(String)
    case listen
    case syllableSum([String])
    case wordGap(pieces: [String], gap: Int, emoji: String)
    case sentenceGap(words: [String], gap: Int, end: String)
    case sentence(String)
    case objects(emoji: String, count: Int)
    case groups(emoji: String, groups: Int, perGroup: Int)
    case base10(tens: Int, units: Int)
    case equation(String)
    case equationObjects(a: Int, b: Int, minus: Bool, emoji: String)
    case numberLine(max: Int, start: Int, jump: Int)
    case clock(hour: Int, minute: Int)
    case digitalClock(String)
    case coins([Int])
    case price(emoji: String, cents: Int)
    case shape(ShapeKind)
    case sequence([String])
    case problem(text: String, emoji: String)
}

/// What one answer button shows.
public enum ChoiceContent: Sendable, Hashable {
    case text(String)
    case emoji(String)
    case picture(emoji: String, caption: String)
    case letter(String)
    case objects(emoji: String, count: Int)
    case shape(ShapeKind)
    case clock(hour: Int, minute: Int)
}

public struct ChoiceOption: Sendable, Hashable, Identifiable {
    public let id: Int
    public let content: ChoiceContent
    /// Said aloud when the answer is revealed, so a non-reader still learns it.
    public let spoken: AudioCue?

    public init(id: Int, content: ChoiceContent, spoken: AudioCue? = nil) {
        self.id = id
        self.content = content
        self.spoken = spoken
    }
}

public enum OrderStyle: String, Sendable, Hashable {
    case syllables, letters, words, numbers
}

public enum TapCountMode: Sendable, Hashable {
    /// Clap once for each syllable.
    case claps
    /// Tap that many objects out of a bigger group.
    case objects(total: Int)
}

/// How the child answers.
public enum Interaction: Sendable, Hashable {
    case acknowledge
    case choice(options: [ChoiceOption], correct: Int)
    case order(pool: [String], solution: [String], style: OrderStyle)
    case trace(character: String)
    case tapCount(target: Int, emoji: String, mode: TapCountMode)
    case pay(targetCents: Int, wallet: [Int])
    case pairs([PairItem])
    case numberPad(answer: Int)
    case story(id: String)
}

public struct PairItem: Sendable, Hashable, Identifiable {
    public let id: Int
    public let left: String
    public let right: String

    public init(id: Int, left: String, right: String) {
        self.id = id
        self.left = left
        self.right = right
    }
}

/// What the child did.
public enum Answer: Sendable, Hashable {
    case acknowledged
    case choice(Int)
    case order([String])
    case traced(accurate: Bool)
    case count(Int)
    case paid([Int])
    case pairs(mistakes: Int)
    case number(Int)
    case storyFinished
}

public extension Interaction {
    /// Whether an answer is right.
    func accepts(_ answer: Answer) -> Bool {
        switch (self, answer) {
        case (.acknowledge, .acknowledged): return true
        case let (.choice(_, correct), .choice(picked)): return picked == correct
        case let (.order(_, solution, _), .order(given)): return given == solution
        case let (.trace, .traced(accurate)): return accurate
        case let (.tapCount(target, _, _), .count(count)): return count == target
        case let (.pay(target, _), .paid(coins)): return coins.reduce(0, +) == target
        case let (.pairs, .pairs(mistakes)): return mistakes <= 1
        case let (.numberPad(expected), .number(given)): return given == expected
        case (.story, .storyFinished): return true
        default: return false
        }
    }

    /// Introductions and stories have no wrong answer.
    var isOpenEnded: Bool {
        switch self {
        case .acknowledge, .story: return true
        default: return false
        }
    }
}

public struct Exercise: Sendable, Hashable, Identifiable {
    public let id: String
    public let kind: ExerciseKind
    public let item: ItemID
    public let prompt: Prompt
    public let stimulus: Stimulus
    public let interaction: Interaction
    /// Said after the first wrong attempt.
    public let hint: Prompt?
    /// Said when the answer is shown, so the right answer is always heard.
    public let reveal: [AudioCue]

    public init(id: String, kind: ExerciseKind, item: ItemID, prompt: Prompt, stimulus: Stimulus,
                interaction: Interaction, hint: Prompt? = nil, reveal: [AudioCue] = []) {
        self.id = id
        self.kind = kind
        self.item = item
        self.prompt = prompt
        self.stimulus = stimulus
        self.interaction = interaction
        self.hint = hint
        self.reveal = reveal
    }
}

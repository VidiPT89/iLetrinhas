import Foundation

/// How one piece of audio is produced: a recording if there is one, otherwise the system voice saying `speech`.
public struct AudioPlan: Sendable, Hashable {
    /// File name (without extension) of the recording, under Resources/Audio/pt-PT.
    public let recordingKey: String
    /// What the system voice says when there is no recording. Always European Portuguese.
    public let speech: String
    /// True when only a recording can say this properly (the isolated sound of a letter or syllable).
    public let prefersRecording: Bool

    public init(recordingKey: String, speech: String, prefersRecording: Bool = false) {
        self.recordingKey = recordingKey
        self.speech = speech
        self.prefersRecording = prefersRecording
    }
}

/// Decides, for every cue, the recording to look for and the fallback to speak.
/// A synthetic voice cannot say the sound of a single letter (it says "pê" for "p"),
/// so without a recording the sound is given through an example: "pê, de pato".
public struct AudioResolver: Sendable {
    public let library: ContentLibrary

    public init(library: ContentLibrary) {
        self.library = library
    }

    public func plan(for cue: AudioCue) -> AudioPlan {
        switch cue {
        case let .phrase(text):
            return AudioPlan(recordingKey: "phrase." + Self.slug(text), speech: text)
        case let .letterName(letter):
            return AudioPlan(recordingKey: "letter.name." + Self.slug(letter), speech: library.name(ofLetter: letter))
        case let .letterSound(letter):
            let name = library.name(ofLetter: letter)
            let example = library.exampleWord(forLetter: letter)
            let template = library.prompts.prompts["audio.letterSound.fallback"] ?? "{name}, de {word}"
            let speech = example.map {
                template.replacingOccurrences(of: "{name}", with: name).replacingOccurrences(of: "{word}", with: $0.text)
            } ?? name
            return AudioPlan(recordingKey: "letter.sound." + Self.slug(letter), speech: speech, prefersRecording: true)
        case let .diphthong(text):
            return AudioPlan(recordingKey: "diphthong." + Self.slug(text), speech: text, prefersRecording: true)
        case let .syllable(text):
            return AudioPlan(recordingKey: "syllable." + Self.slug(text), speech: text, prefersRecording: true)
        case let .word(id, text):
            return AudioPlan(recordingKey: "word." + id, speech: text)
        case let .sentence(id, text):
            return AudioPlan(recordingKey: "sentence." + id, speech: text)
        case let .number(value):
            return AudioPlan(recordingKey: "number.\(value)", speech: PortugueseNumbers.words(value))
        }
    }

    /// Every cue of an exercise, in the order it is said.
    public func plans(for exercise: Exercise) -> [AudioPlan] {
        var cues = exercise.prompt.cues + (exercise.hint?.cues ?? []) + exercise.reveal
        if case let .choice(options, _) = exercise.interaction { cues += options.compactMap(\.spoken) }
        return cues.map(plan(for:))
    }

    /// The recordings a real Portuguese voice should make first: sounds a synthetic voice gets wrong.
    public func recordingScript(curriculum: Curriculum) -> [RecordingLine] {
        var lines: [RecordingLine] = []
        for letter in library.alphabet {
            let example = library.exampleWord(forLetter: letter)?.text ?? ""
            lines.append(RecordingLine(key: plan(for: .letterName(letter)).recordingKey, text: letter,
                                       guidance: "nome da letra: «\(library.name(ofLetter: letter))»"))
            lines.append(RecordingLine(key: plan(for: .letterSound(letter)).recordingKey, text: letter,
                                       guidance: example.isEmpty ? "som da letra, isolado e curto"
                                           : "som da letra, isolado e curto, como no início de «\(example)»"))
        }
        for diphthong in library.curriculum.diphthongs {
            let example = library.words(containingDiphthong: diphthong).first?.text ?? ""
            lines.append(RecordingLine(key: plan(for: .diphthong(diphthong)).recordingKey, text: diphthong,
                                       guidance: example.isEmpty ? "ditongo, dito de uma só vez" : "ditongo, como em «\(example)»"))
        }
        var seen = Set<String>()
        let syllables = curriculum.allUnits.flatMap(\.items).filter { $0.family == .syllable }.map(\.value)
            + library.words.flatMap(\.spokenSyllables)
        for syllable in syllables where seen.insert(syllable).inserted {
            lines.append(RecordingLine(key: plan(for: .syllable(syllable)).recordingKey, text: syllable,
                                       guidance: "sílaba, dita de uma só vez"))
        }
        return lines
    }

    public struct RecordingLine: Sendable, Hashable {
        public let key: String
        public let text: String
        public let guidance: String
    }

    /// A file-safe key in plain ASCII. Accents are dropped and, whenever something was dropped or cut,
    /// a short code is added, so "avó" and "avô" never share a file: "avo-3c1f" and "avo-9a02".
    static func slug(_ text: String) -> String {
        var result = ""
        var exact = true
        for scalar in text.lowercased().decomposedStringWithCanonicalMapping.unicodeScalars {
            switch scalar.value {
            case 0x61 ... 0x7A, 0x30 ... 0x39: result.unicodeScalars.append(scalar)
            case 0x20, 0x2D:
                if !result.hasSuffix("-") { result += "-" }
            case 0x2E, 0x2C, 0x21, 0x3F: break
            default: exact = false
            }
        }
        while result.hasSuffix("-") { result.removeLast() }
        if result.count > 48 {
            result = String(result.prefix(48))
            exact = false
        }
        guard !exact || result.isEmpty else { return result }
        let code = String(text.lowercased().precomposedStringWithCanonicalMapping.stableHash % 0x10000, radix: 16)
        return result + "-" + String(repeating: "0", count: 4 - code.count) + code
    }
}

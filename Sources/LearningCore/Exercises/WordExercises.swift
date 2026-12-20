import Foundation

extension ExerciseFactory {
    func wordExercise(_ b: inout Builder, using rng: inout SeededGenerator) -> Exercise? {
        if b.item.family == .syllable { return syllableExercise(&b, using: &rng) }
        guard let word = library.word(b.item.value) else { return nil }
        let cue = b.wordCue(word)
        let syllables = word.spokenSyllables

        switch b.kind {
        case .wordClap:
            return b.exercise(prompt: prompt("word.clap", cue), stimulus: .emoji(word.emoji),
                              interaction: .tapCount(target: syllables.count, emoji: "👏", mode: .claps),
                              hint: prompt("word.clap.hint", cue),
                              reveal: syllables.map { .syllable($0) })

        case .wordCountSyllables:
            guard let interaction = b.numberChoice(correct: syllables.count, candidates: [1, 2, 3, 4, 5],
                                                   using: &rng) else { return nil }
            return b.exercise(prompt: prompt("word.countSyllables", cue), stimulus: .emoji(word.emoji),
                              interaction: interaction, hint: prompt("word.clap.hint", cue),
                              reveal: syllables.map { .syllable($0) })

        case .wordBuildSyllables, .wordDictationSyllables:
            guard syllables.count >= 2 else { return nil }
            let extra = b.context.level >= 2 ? strayedSyllables(for: word, count: b.context.level - 1, using: &rng) : []
            let dictation = b.kind == .wordDictationSyllables
            guard let ordering = b.order(word.syllables, extra: extra, style: .syllables, using: &rng) else { return nil }
            return b.exercise(prompt: prompt(dictation ? "word.dictation" : "word.build", cue),
                              stimulus: dictation ? .listen : .emoji(word.emoji),
                              interaction: ordering,
                              hint: prompt("word.build.hint", .syllable(syllables[0])), reveal: [cue])

        case .wordMissingSyllable:
            guard syllables.count >= 2 else { return nil }
            let gap = Int.random(in: 0 ..< syllables.count, using: &rng)
            let wrong = strayedSyllables(for: word, count: 5, using: &rng)
                .map { (ChoiceContent.text($0), AudioCue?.some(.syllable($0))) }
            guard let interaction = b.choice(correct: .text(word.syllables[gap]), spoken: .syllable(syllables[gap]),
                                             wrong: wrong, using: &rng) else { return nil }
            return b.exercise(prompt: prompt("word.missingSyllable", cue),
                              stimulus: .wordGap(pieces: word.syllables, gap: gap, emoji: word.emoji),
                              interaction: interaction, hint: prompt("word.clap.hint", cue), reveal: [cue])

        case .wordReadMatch:
            let wrong = similarWords(to: word, using: &rng)
                .map { (ChoiceContent.emoji($0.emoji), AudioCue?.some(b.wordCue($0))) }
            guard let interaction = b.choice(correct: .emoji(word.emoji), spoken: cue, wrong: wrong, using: &rng)
            else { return nil }
            return b.exercise(prompt: prompt("word.readMatch"), stimulus: .word(word.text), interaction: interaction,
                              hint: prompt("word.readMatch.hint", .syllable(syllables[0])), reveal: [cue])

        case .wordPictureMatch:
            let wrong = similarWords(to: word, using: &rng)
                .map { (ChoiceContent.text($0.text), AudioCue?.some(b.wordCue($0))) }
            guard let interaction = b.choice(correct: .text(word.text), spoken: cue, wrong: wrong, using: &rng)
            else { return nil }
            return b.exercise(prompt: prompt("word.pictureMatch", cue), stimulus: .emoji(word.emoji),
                              interaction: interaction, hint: prompt("word.pictureMatch.hint", .syllable(syllables[0])),
                              reveal: [cue])

        case .caseFind:
            guard let caseID = word.cases.randomElement(using: &rng), let readingCase = library.readingCase(caseID)
            else { return nil }
            let wrong = library.words.filter { !$0.cases.contains(caseID) && $0.id != word.id }
                .shuffled(using: &rng).prefix(6)
                .map { (ChoiceContent.picture(emoji: $0.emoji, caption: $0.text), AudioCue?.some(b.wordCue($0))) }
            guard let interaction = b.choice(correct: .picture(emoji: word.emoji, caption: word.text), spoken: cue,
                                             wrong: Array(wrong), using: &rng) else { return nil }
            return b.exercise(prompt: prompt("case.find", .phrase(readingCase.label)),
                              stimulus: .bigText(readingCase.label), interaction: interaction, reveal: [cue])

        case .caseComplete:
            for caseID in word.cases.shuffled(using: &rng) {
                guard let readingCase = library.readingCase(caseID),
                      let split = Self.split(word.text, at: readingCase) else { continue }
                let rivals = Self.rivals(of: split.spelling, in: readingCase)
                let wrong = rivals.shuffled(using: &rng).map { (ChoiceContent.text($0), AudioCue?.none) }
                guard let interaction = b.choice(correct: .text(split.spelling), wrong: wrong, using: &rng)
                else { continue }
                return b.exercise(prompt: prompt("case.complete", cue),
                                  stimulus: .wordGap(pieces: [split.before, split.spelling, split.after],
                                                     gap: 1, emoji: word.emoji),
                                  interaction: interaction, reveal: [cue])
            }
            return nil

        case .wordDictationLetters:
            let letters = word.letters
            guard (2 ... 7).contains(letters.count) else { return nil }
            let stray = library.alphabet.filter { !letters.contains($0) }
                .shuffled(using: &rng).prefix(b.context.level)
            guard let ordering = b.order(letters, extra: Array(stray), style: .letters, using: &rng) else { return nil }
            return b.exercise(prompt: prompt("word.dictation", cue),
                              stimulus: b.context.box <= 1 ? .emoji(word.emoji) : .listen,
                              interaction: ordering,
                              hint: prompt("word.dictation.hint", .letterName(letters[0].foldedForMatching)),
                              reveal: [cue])

        default:
            return nil
        }
    }

    private func syllableExercise(_ b: inout Builder, using rng: inout SeededGenerator) -> Exercise? {
        let syllable = b.item.value
        let letters = syllable.map(String.init)
        guard letters.count >= 2, let consonant = letters.first, let vowel = letters.last else { return nil }
        let cue = AudioCue.syllable(syllable)
        // Same consonant with other vowels first, then same vowel with other consonants.
        let vowelRivals = (library.curriculum.syllableVowels[consonant] ?? library.curriculum.vowels)
            .filter { $0 != vowel }.map { consonant + $0 }
        let consonantRivals = library.curriculum.consonantOrder
            .filter { $0 != consonant && (library.curriculum.syllableVowels[$0] ?? library.curriculum.vowels).contains(vowel) }
            .map { $0 + vowel }
        let rivals = vowelRivals.shuffled(using: &rng) + consonantRivals.shuffled(using: &rng)
        let wrong = rivals.map { (ChoiceContent.text($0), AudioCue?.some(.syllable($0))) }

        switch b.kind {
        case .syllableBlend:
            guard let interaction = b.choice(correct: .text(syllable), spoken: cue, wrong: wrong, using: &rng)
            else { return nil }
            return b.exercise(prompt: prompt("syl.blend"), stimulus: .syllableSum(letters), interaction: interaction,
                              hint: prompt("syl.blend.hint", cue), reveal: [cue])
        case .syllableFind:
            guard let interaction = b.choice(correct: .text(syllable), spoken: cue, wrong: wrong, using: &rng)
            else { return nil }
            return b.exercise(prompt: prompt("syl.find", cue), stimulus: .listen, interaction: interaction, reveal: [cue])
        case .syllableInitial:
            guard let target = library.words(startingWithSyllable: syllable).randomElement(using: &rng) else { return nil }
            let others = library.words.filter { $0.spokenSyllables.first != syllable && $0.level <= 2 }
                .shuffled(using: &rng).prefix(6).map { (ChoiceContent.emoji($0.emoji), AudioCue?.some(b.wordCue($0))) }
            guard let interaction = b.choice(correct: .emoji(target.emoji), spoken: b.wordCue(target),
                                             wrong: Array(others), using: &rng) else { return nil }
            return b.exercise(prompt: prompt("syl.initial", cue), stimulus: .bigText(syllable), interaction: interaction,
                              reveal: [b.wordCue(target)])
        default:
            return nil
        }
    }

    /// Syllables of other words, never one the word already has.
    private func strayedSyllables(for word: WordEntry, count: Int, using rng: inout SeededGenerator) -> [String] {
        guard count > 0 else { return [] }
        var seen = Set(word.syllables)
        var result: [String] = []
        for other in library.words.shuffled(using: &rng) {
            for syllable in other.syllables where !syllable.contains("-") && seen.insert(syllable).inserted {
                result.append(syllable)
                if result.count == count { return result }
            }
        }
        return result
    }

    /// Other words to choose from. Harder levels prefer words that start the same way.
    private func similarWords(to word: WordEntry, using rng: inout SeededGenerator) -> [WordEntry] {
        let others = library.words.filter { $0.id != word.id && $0.level <= Swift.max(word.level, 2) }.shuffled(using: &rng)
        guard word.level >= 2 else { return Array(others.prefix(8)) }
        let close = others.filter { $0.initialLetter == word.initialLetter }
        let far = others.filter { $0.initialLetter != word.initialLetter }
        return Array((close.prefix(2) + far).prefix(8))
    }

    // MARK: Reading cases

    struct CaseSplit: Equatable {
        let before: String
        let spelling: String
        let after: String
    }

    static let vowelLetters: Set<Character> = Set("aeiouáàâãéêíóôõúAEIOU")

    /// Cuts a word around the spelling of a reading case: "ninho" with "nh" gives "ni", "nh", "o".
    static func split(_ text: String, at readingCase: ReadingCase) -> CaseSplit? {
        let characters = Array(text)
        func make(_ start: Int, _ length: Int) -> CaseSplit {
            CaseSplit(before: String(characters[..<start]), spelling: String(characters[start ..< start + length]),
                      after: String(characters[(start + length)...]))
        }
        func isVowel(_ index: Int) -> Bool {
            characters.indices.contains(index) && vowelLetters.contains(characters[index])
        }
        switch readingCase.id {
        case "r-brando", "s-z":
            let letter: Character = readingCase.id == "r-brando" ? "r" : "s"
            guard let index = characters.indices.first(where: { characters[$0] == letter && isVowel($0 - 1) && isVowel($0 + 1) })
            else { return nil }
            return make(index, 1)
        case "nasal-mn":
            guard let index = characters.indices.first(where: {
                (characters[$0] == "m" || characters[$0] == "n") && isVowel($0 - 1) && !isVowel($0 + 1)
                    && !(characters.indices.contains($0 + 1) && characters[$0 + 1] == "h")
            }) else { return nil }
            return make(index - 1, 2)
        default:
            for spelling in readingCase.spellings {
                let target = Array(spelling)
                guard target.count <= characters.count else { continue }
                for start in 0 ... (characters.count - target.count)
                where Array(characters[start ..< start + target.count]) == target {
                    return make(start, target.count)
                }
            }
            return nil
        }
    }

    /// Wrong spellings offered next to the right one.
    static func rivals(of spelling: String, in readingCase: ReadingCase) -> [String] {
        if readingCase.id == "nasal-mn", let last = spelling.last {
            let vowel = String(spelling.dropLast())
            return [vowel + (last == "m" ? "n" : "m"), vowel]
        }
        guard let last = spelling.last, spelling.count > 1, vowelLetters.contains(last) else {
            return readingCase.rivals.filter { $0 != spelling }
        }
        // "ce" is offered against "se" and "que", never against "si".
        let sameVowel = readingCase.rivals.filter { $0.last == last && $0 != spelling }
        return sameVowel.isEmpty ? readingCase.rivals.filter { $0 != spelling } : sameVowel
    }
}

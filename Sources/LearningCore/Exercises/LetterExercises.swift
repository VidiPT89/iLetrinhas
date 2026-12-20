import Foundation

extension ExerciseFactory {
    func letterExercise(_ b: inout Builder, using rng: inout SeededGenerator) -> Exercise? {
        let value = b.item.value
        switch b.kind {
        case .letterListen:
            var extra: [AudioCue] = [.letterSound(value)]
            if let example = library.exampleWord(forLetter: value) { extra.append(b.wordCue(example)) }
            return b.exercise(prompt: prompt("letter.listen", .letterName(value), extra: extra),
                              stimulus: .letter(upper: value.uppercased(), lower: value),
                              interaction: .acknowledge)

        case .letterFind:
            let upper = b.context.level >= 2 && Bool.random(using: &rng)
            func show(_ letter: String) -> ChoiceContent { .letter(upper ? letter.uppercased() : letter) }
            let wrong = letterDistractors(for: value, level: b.context.level, using: &rng)
                .map { (show($0), AudioCue?.some(.letterName($0))) }
            guard let interaction = b.choice(correct: show(value), spoken: .letterName(value), wrong: wrong, using: &rng)
            else { return nil }
            return b.exercise(prompt: prompt("letter.find", .letterName(value)), stimulus: .listen,
                              interaction: interaction, hint: prompt("letter.find.hint", .letterSound(value)),
                              reveal: [.letterName(value)])

        case .letterInitialSound:
            guard let target = library.wordsStarting(with: value).randomElement(using: &rng) else { return nil }
            let wrong = library.words.filter { $0.initialLetter != value && $0.level <= 2 }
                .shuffled(using: &rng).prefix(6).map { (ChoiceContent.emoji($0.emoji), AudioCue?.some(b.wordCue($0))) }
            guard let interaction = b.choice(correct: .emoji(target.emoji), spoken: b.wordCue(target),
                                             wrong: Array(wrong), using: &rng) else { return nil }
            return b.exercise(prompt: prompt("letter.initialSound", .letterName(value)),
                              stimulus: .letter(upper: value.uppercased(), lower: value), interaction: interaction,
                              hint: prompt("letter.initialSound.hint", .letterSound(value)), reveal: [b.wordCue(target)])

        case .letterWhichStarts:
            guard let target = library.wordsStarting(with: value).randomElement(using: &rng) else { return nil }
            let wrong = letterDistractors(for: value, level: b.context.level, using: &rng)
                .map { (ChoiceContent.letter($0), AudioCue?.some(.letterName($0))) }
            guard let interaction = b.choice(correct: .letter(value), spoken: .letterName(value), wrong: wrong, using: &rng)
            else { return nil }
            return b.exercise(prompt: prompt("letter.whichStarts", b.wordCue(target)), stimulus: .emoji(target.emoji),
                              interaction: interaction, hint: prompt("letter.whichStarts.hint", b.wordCue(target)),
                              reveal: [.letterName(value), b.wordCue(target)])

        case .letterMatchCase:
            let toLower = Bool.random(using: &rng)
            func show(_ letter: String) -> ChoiceContent { .letter(toLower ? letter : letter.uppercased()) }
            let wrong = letterDistractors(for: value, level: b.context.level, using: &rng)
                .map { (show($0), AudioCue?.some(.letterName($0))) }
            guard let interaction = b.choice(correct: show(value), spoken: .letterName(value), wrong: wrong, using: &rng)
            else { return nil }
            return b.exercise(prompt: prompt(toLower ? "letter.matchCase.lower" : "letter.matchCase.upper"),
                              stimulus: .bigText(toLower ? value.uppercased() : value), interaction: interaction,
                              hint: prompt("letter.matchCase.hint", .letterName(value)), reveal: [.letterName(value)])

        case .letterPairs:
            let others = library.alphabet.filter { $0 != value && $0.uppercased() != $0 }
                .shuffled(using: &rng).prefix(b.context.level >= 3 ? 3 : 2)
            let letters = ([value] + others).shuffled(using: &rng)
            let pairs = letters.enumerated().map { PairItem(id: $0.offset, left: $0.element.uppercased(), right: $0.element) }
            return b.exercise(prompt: prompt("letter.pairs"), interaction: .pairs(pairs),
                              hint: prompt("letter.pairs.hint"))

        case .letterTraceLower, .letterTraceUpper:
            let character = b.kind == .letterTraceUpper ? value.uppercased() : value
            guard library.glyph(character, style: .print) != nil else { return nil }
            return b.exercise(prompt: prompt(b.kind == .letterTraceUpper ? "letter.trace.upper" : "letter.trace.lower",
                                             .letterName(value)),
                              interaction: .trace(character: character), hint: prompt("letter.trace.hint"))

        case .diphthongListen:
            var extra: [AudioCue] = []
            if let example = library.words(containingDiphthong: value).min(by: { $0.text.count < $1.text.count }) {
                extra.append(b.wordCue(example))
            }
            return b.exercise(prompt: prompt("diph.listen", .diphthong(value), extra: extra),
                              stimulus: .bigText(value), interaction: .acknowledge)

        case .diphthongFind:
            let wrong = library.curriculum.diphthongs.filter { $0 != value }.shuffled(using: &rng)
                .map { (ChoiceContent.text($0), AudioCue?.some(.diphthong($0))) }
            guard let interaction = b.choice(correct: .text(value), spoken: .diphthong(value), wrong: wrong, using: &rng)
            else { return nil }
            return b.exercise(prompt: prompt("diph.find", .diphthong(value)), stimulus: .listen,
                              interaction: interaction, reveal: [.diphthong(value)])

        case .diphthongInWord:
            let holders = library.words(containingDiphthong: value)
            guard let target = holders.randomElement(using: &rng) else { return nil }
            let holderIDs = Set(holders.map(\.id))
            let wrong = library.words.filter { !holderIDs.contains($0.id) && $0.level <= 2 }
                .shuffled(using: &rng).prefix(6).map { (ChoiceContent.emoji($0.emoji), AudioCue?.some(b.wordCue($0))) }
            guard let interaction = b.choice(correct: .emoji(target.emoji), spoken: b.wordCue(target),
                                             wrong: Array(wrong), using: &rng) else { return nil }
            return b.exercise(prompt: prompt("diph.inWord", .diphthong(value)), stimulus: .bigText(value),
                              interaction: interaction, reveal: [b.wordCue(target)])

        default:
            return nil
        }
    }

    /// Other letters to choose from. At the hardest level the look-alikes come first (b, d, p, q).
    func letterDistractors(for letter: String, level: Int, using rng: inout SeededGenerator) -> [String] {
        let vowels = Set(library.curriculum.vowels)
        let pool = library.alphabet.filter { $0 != letter }
        // Vowels are told apart from vowels and consonants from consonants while the child is starting out.
        let sameType = pool.filter { vowels.contains($0) == vowels.contains(letter) }.shuffled(using: &rng)
        let others = pool.filter { vowels.contains($0) != vowels.contains(letter) }.shuffled(using: &rng)
        let confusable = level >= 3 ? library.confusables(of: letter).shuffled(using: &rng) : []
        var seen = Set<String>()
        return (confusable + sameType + others).filter { seen.insert($0).inserted }
    }
}

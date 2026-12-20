import Foundation

extension ExerciseFactory {
    func sentenceExercise(_ b: inout Builder, using rng: inout SeededGenerator) -> Exercise? {
        switch b.kind {
        case .storyRead:
            guard let story = library.story(b.item.value) else { return nil }
            return b.exercise(prompt: prompt("story.read", .phrase(story.title)), stimulus: .emoji(story.emoji),
                              interaction: .story(id: story.id))

        case .storyQuestion:
            guard let reference = b.item.storyQuestion, let story = library.story(reference.story),
                  story.questions.indices.contains(reference.index) else { return nil }
            let question = story.questions[reference.index]
            guard question.options.indices.contains(question.answer) else { return nil }
            let correct = question.options[question.answer]
            let wrong = question.options.filter { $0 != correct }
                .map { (ChoiceContent.text($0), AudioCue?.some(.phrase($0))) }
            guard let interaction = b.choice(correct: .text(correct), spoken: .phrase(correct), wrong: wrong,
                                             count: question.options.count, using: &rng) else { return nil }
            return b.exercise(prompt: Prompt(text: question.text, cues: [.phrase(question.text)]),
                              stimulus: .emoji(story.emoji), interaction: interaction,
                              hint: prompt("story.question.hint"), reveal: [.phrase(correct)])

        default:
            break
        }

        guard let sentence = library.sentence(b.item.value) else { return nil }
        let cue = AudioCue.sentence(id: sentence.id, text: sentence.text)
        let others = library.sentences.filter { $0.id != sentence.id && abs($0.level - sentence.level) <= 1 }
            .shuffled(using: &rng)

        switch b.kind {
        case .sentenceOrder, .sentenceListenOrder:
            let words = sentence.words
            guard words.count >= 2 else { return nil }
            let listening = b.kind == .sentenceListenOrder
            guard let ordering = b.order(words, style: .words, using: &rng) else { return nil }
            return b.exercise(prompt: listening ? prompt("sent.listenOrder", extra: [cue]) : prompt("sent.order"),
                              stimulus: listening ? .listen : .emoji(sentence.emoji),
                              interaction: ordering,
                              hint: prompt("sent.order.hint", extra: [cue]), reveal: [cue])

        case .sentenceComplete:
            let words = sentence.words
            guard words.indices.contains(sentence.blankIndex) else { return nil }
            let hidden = words[sentence.blankIndex]
            let wrong = sentence.distractors.map { (ChoiceContent.text($0), AudioCue?.some(.phrase($0))) }
            guard let interaction = b.choice(correct: .text(hidden), spoken: .phrase(hidden), wrong: wrong, count: 3,
                                             using: &rng) else { return nil }
            return b.exercise(prompt: prompt("sent.complete"),
                              stimulus: .sentenceGap(words: words, gap: sentence.blankIndex, end: sentence.endPunctuation),
                              interaction: interaction, hint: prompt("sent.complete.hint"), reveal: [cue])

        case .sentenceMatchPicture:
            let wrong = others.prefix(5).map { (ChoiceContent.emoji($0.emoji), AudioCue?.none) }
            guard let interaction = b.choice(correct: .emoji(sentence.emoji), wrong: Array(wrong), using: &rng)
            else { return nil }
            return b.exercise(prompt: prompt("sent.matchPicture"), stimulus: .sentence(sentence.text),
                              interaction: interaction, hint: prompt("sent.matchPicture.hint", extra: [cue]), reveal: [cue])

        case .sentencePictureMatch:
            let wrong = others.prefix(3)
                .map { (ChoiceContent.text($0.text), AudioCue?.some(.sentence(id: $0.id, text: $0.text))) }
            guard let interaction = b.choice(correct: .text(sentence.text), spoken: cue, wrong: Array(wrong),
                                             count: Swift.min(b.context.optionCount, 3), using: &rng) else { return nil }
            return b.exercise(prompt: prompt("sent.pictureMatch"), stimulus: .emoji(sentence.emoji),
                              interaction: interaction, reveal: [cue])

        default:
            return nil
        }
    }
}

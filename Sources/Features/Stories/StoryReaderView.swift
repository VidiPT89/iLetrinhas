import LearningCore
import SwiftUI

/// A short story, one page at a time. "Read to me" highlights each word as it is said;
/// "I read" leaves the child to it, and a tap on a word says it aloud.
struct StoryReaderView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.roomy) private var roomy
    let story: Story
    let palette: WorldPalette
    let onFinish: () -> Void

    @State private var page = 0
    @State private var readsAloud = true
    @State private var helped: Int?

    var body: some View {
        let current = story.pages[min(page, story.pages.count - 1)]
        let words = StoryWords(text: current.text)
        VStack(spacing: 10) {
            Text(story.title)
                .font(theme.ui(20, .heavy))
                .foregroundStyle(palette.deep)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)

            ScrollView {
                VStack(spacing: 14) {
                    Text(current.emoji)
                        .font(.system(size: roomy ? 130 : 78))
                        .minimumScaleFactor(0.4)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(palette.soft, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .accessibilityHidden(true)
                    FlowLayout(spacing: 7, lineSpacing: theme.lineSpacing + 4) {
                        ForEach(Array(words.words.enumerated()), id: \.offset) { index, word in
                            let lit = highlighted(words) == index || helped == index
                            Text(word.text)
                                .font(theme.reading(roomy ? 42 : 29, bold: lit))
                                .tracking(theme.tracking(roomy ? 42 : 29))
                                .foregroundStyle(lit ? palette.deep : theme.ink)
                                .padding(.horizontal, 3)
                                .background(lit ? theme.amberSoft : .clear, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .onTapGesture { say(word: index, in: words) }
                                .accessibilityAddTraits(.isButton)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(current.text))
                    .accessibilityIdentifier("storyText")
                }
                .padding(14)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(theme.surface, in: RoundedRectangle(cornerRadius: theme.corner, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: theme.corner, style: .continuous).strokeBorder(theme.outline, lineWidth: 1.5))
            .id(page)
            .transition(reduceMotion ? .opacity : .asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                                              removal: .opacity))

            HStack(spacing: 10) {
                modeButton(title: app.childText("ui.readToMe"), icon: "speaker.wave.2.fill", active: readsAloud) {
                    readsAloud = true
                    readPage()
                }
                .accessibilityIdentifier("readToMe")
                modeButton(title: app.childText("ui.readMyself"), icon: "book.fill", active: !readsAloud) {
                    readsAloud = false
                    app.audio.say(app.childText("ui.tapWordHelp"))
                }
                .accessibilityIdentifier("readMyself")
            }

            HStack(spacing: 14) {
                RoundIconButton(icon: "chevron.left", label: "Página anterior", size: 56) { turn(-1) }
                    .disabled(page == 0)
                    .opacity(page == 0 ? 0.35 : 1)
                HStack(spacing: 6) {
                    ForEach(story.pages.indices, id: \.self) { index in
                        Circle().fill(index == page ? palette.main : theme.outline).frame(width: index == page ? 12 : 8)
                    }
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement()
                .accessibilityLabel(Text(verbatim: "\(page + 1)/\(story.pages.count)"))
                if page == story.pages.count - 1 {
                    BigButton(title: app.childText("ui.next"), icon: "checkmark", tint: theme.success, deep: Color(hex: 0x0C5C3E)) {
                        app.audio.stop()
                        onFinish()
                    }
                    .accessibilityIdentifier("nextButton")
                } else {
                    RoundIconButton(icon: "chevron.right", label: "Página seguinte", size: 64, tint: palette.main) { turn(1) }
                        .accessibilityIdentifier("storyNextPage")
                }
            }
        }
        .onAppear(perform: readPage)
        .animation(reduceMotion ? nil : Theme.spring, value: page)
    }

    private func modeButton(title: String, icon: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(theme.ui(17, .heavy))
                .foregroundStyle(active ? .white : theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, minHeight: 50)
        }
        .buttonStyle(ChunkyButtonStyle(fill: active ? palette.main : theme.surface, edge: active ? palette.deep : theme.outline,
                                       corner: 18, depth: 5))
        .accessibilityAddTraits(active ? .isSelected : [])
    }

    private func turn(_ step: Int) {
        let target = page + step
        guard story.pages.indices.contains(target) else { return }
        app.effects.play(.step)
        helped = nil
        page = target
        readPage()
    }

    private func readPage() {
        guard readsAloud, story.pages.indices.contains(page) else { return }
        app.audio.say(story.pages[page].text)
    }

    private func say(word index: Int, in words: StoryWords) {
        helped = index
        app.audio.say(words.words[index].spoken)
    }

    /// The word being said right now, while the page is read aloud.
    private func highlighted(_ words: StoryWords) -> Int? {
        guard readsAloud, let range = app.audio.spokenRange else { return nil }
        return words.words.firstIndex { NSIntersectionRange($0.range, range).length > 0 }
    }
}

/// A page of text cut into words, each with its place in the text.
struct StoryWords {
    struct Word {
        let text: String
        let range: NSRange
        /// The word without the punctuation around it.
        var spoken: String { text.trimmingCharacters(in: .punctuationCharacters.union(.symbols)) }
    }

    let words: [Word]

    init(text: String) {
        var result: [Word] = []
        let whole = text as NSString
        var location = 0
        for piece in text.split(separator: " ", omittingEmptySubsequences: true) {
            let found = whole.range(of: String(piece), range: NSRange(location: location, length: whole.length - location))
            guard found.location != NSNotFound else { continue }
            result.append(Word(text: String(piece), range: found))
            location = found.location + found.length
        }
        words = result
    }
}

import LearningCore
import SwiftUI

/// What an answer area needs to know about the exercise it belongs to.
struct AnswerContext {
    let exercise: Exercise
    /// The answer area stops reacting once the exercise is over.
    let locked: Bool
    let solved: Bool
    let revealed: Bool
    /// Goes up with every wrong answer.
    let attempt: Int
    let palette: WorldPalette
    let submit: (Answer) -> Void
}

/// One session, from the first exercise to the farewell.
struct SessionView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let session: SessionModel
    @State private var confirmingExit = false

    var body: some View {
        let palette = theme.world(session.unit.worldID)
        GeometryReader { proxy in
            let wide = proxy.size.width > proxy.size.height * 1.15
            let compact = proxy.size.height < 520
            let tight = proxy.size.height < 720 || proxy.size.width < 380
            let roomy = min(proxy.size.width, proxy.size.height) >= 700
            ZStack {
                LinearGradient(colors: [theme.background, palette.soft], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()

                if session.phase == .finished {
                    SessionEndView(session: session) { app.endSession() }
                        .environment(\.roomy, roomy)
                        .transition(.opacity)
                } else {
                    VStack(spacing: tight ? 6 : 12) {
                        topBar(palette: palette)
                        MascotBubble(text: session.message, mood: session.mood, mascotSize: compact ? 52 : (tight ? 62 : (roomy ? 120 : 84))) {
                            session.speakPrompt()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .animation(reduceMotion ? nil : Theme.spring, value: session.message)

                        if let exercise = session.exercise {
                            exerciseBody(exercise, wide: wide, palette: palette)
                                .id("\(session.index)-\(exercise.id)")
                                .transition(reduceMotion ? .opacity : .asymmetric(
                                    insertion: .move(edge: .trailing).combined(with: .opacity),
                                    removal: .move(edge: .leading).combined(with: .opacity)))
                        }
                        if !compact { feedbackBar(palette: palette, compact: false) }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 8)
                    .padding(.horizontal, roomy ? 20 : 0)
                    .frame(maxWidth: 1240)
                    .frame(maxWidth: .infinity)
                    .environment(\.tight, tight)
                    .environment(\.roomy, roomy)

                    if compact {
                        // On a short screen the bar lies over the answered exercise, so the button is always in reach.
                        VStack {
                            Spacer(minLength: 0)
                            feedbackBar(palette: palette, compact: true)
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 6)
                        .environment(\.tight, true)
                    }
                }

                if confirmingExit { exitPrompt }
            }
        }
        .animation(reduceMotion ? nil : Theme.spring, value: session.index)
        .animation(reduceMotion ? nil : Theme.spring, value: session.phase)
        .animation(reduceMotion ? nil : Theme.gentle, value: confirmingExit)
    }

    private func topBar(palette: WorldPalette) -> some View {
        HStack(spacing: 12) {
            RoundIconButton(icon: "xmark", label: "Sair", size: 48) {
                confirmingExit = true
            }
            .accessibilityIdentifier("exitSession")
            GeometryReader { bar in
                ZStack(alignment: .leading) {
                    Capsule().fill(theme.surface)
                    Capsule().fill(palette.main)
                        .frame(width: max(18, bar.size.width * session.progress))
                    Capsule().strokeBorder(theme.outline, lineWidth: 1.5)
                }
            }
            .frame(height: 18)
            .accessibilityElement()
            .accessibilityLabel(Text(verbatim: "\(Int(session.progress * 100))%"))
            if session.phase == .asking, session.exercise?.interaction.isOpenEnded == false {
                RoundIconButton(icon: "lightbulb.fill", label: "Ajuda", size: 48, tint: theme.amber) {
                    session.askForHelp()
                }
                .accessibilityIdentifier("helpButton")
            } else {
                Color.clear.frame(width: 48, height: 48)
            }
        }
    }

    @ViewBuilder
    private func exerciseBody(_ exercise: Exercise, wide: Bool, palette: WorldPalette) -> some View {
        let context = AnswerContext(exercise: exercise, locked: session.phase != .asking, solved: session.phase == .correct,
                                    revealed: session.phase == .revealed, attempt: session.wrongCount, palette: palette,
                                    submit: { session.submit($0) })
        let layout = wide ? AnyLayout(HStackLayout(spacing: 22)) : AnyLayout(VStackLayout(spacing: 14))
        layout {
            if exercise.stimulus != .none {
                StimulusView(stimulus: exercise.stimulus, palette: palette) { session.speakPrompt() }
                    .frame(maxWidth: .infinity, maxHeight: wide ? .infinity : nil)
                    .layoutPriority(exercise.interaction == .acknowledge ? 1 : 0)
            }
            AnswerArea(context: context)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .shake(session.wrongCount)
                .animation(reduceMotion ? nil : .linear(duration: 0.35), value: session.wrongCount)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private func feedbackBar(palette: WorldPalette, compact: Bool) -> some View {
        if session.phase == .correct || session.phase == .revealed {
            let good = session.phase == .correct
            HStack(spacing: 12) {
                Image(systemName: good ? "checkmark.seal.fill" : "eye.fill")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(good ? theme.success : theme.retry)
                    .popIn()
                    .accessibilityHidden(true)
                Spacer()
                BigButton(title: app.childText("ui.next"), icon: "arrow.right",
                          tint: good ? theme.success : theme.retry,
                          deep: good ? Color(hex: 0x0C5C3E) : Color(hex: 0x1F4080)) {
                    app.effects.play(.tap)
                    session.next()
                }
                .accessibilityIdentifier("nextButton")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, compact ? 3 : 8)
            .background(good ? theme.successSoft : theme.retrySoft, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
        }
    }

    private var exitPrompt: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea().onTapGesture { confirmingExit = false }
            VStack(spacing: 18) {
                MascotView(mood: .thinking, size: 110)
                HStack(spacing: 22) {
                    BigButton(title: app.childText("ui.continue"), icon: "play.fill") { confirmingExit = false }
                        .accessibilityIdentifier("stayInSession")
                    RoundIconButton(icon: "house.fill", label: "Sair", size: 64, tint: theme.inkSoft) {
                        confirmingExit = false
                        app.endSession()
                    }
                    .accessibilityIdentifier("leaveSession")
                }
            }
            .padding(26)
            .background(theme.surface, in: RoundedRectangle(cornerRadius: 34, style: .continuous))
            .shadow(color: theme.shadow, radius: 24, y: 10)
            .padding(20)
        }
        .transition(.opacity)
    }
}

/// Picks the right kind of answer area for the exercise.
struct AnswerArea: View {
    @Environment(AppModel.self) private var app
    let context: AnswerContext

    var body: some View {
        switch context.exercise.interaction {
        case .acknowledge:
            VStack {
                Spacer(minLength: 0)
                BigButton(title: app.childText("ui.next"), icon: "arrow.right",
                          tint: context.palette.main, deep: context.palette.deep) {
                    context.submit(.acknowledged)
                }
                .accessibilityIdentifier("nextButton")
            }
        case let .choice(options, correct):
            ChoiceAnswerView(options: options, correct: correct, context: context)
        case let .order(pool, solution, style):
            OrderAnswerView(pool: pool, solution: solution, style: style, context: context)
        case let .trace(character):
            TraceView(character: character, context: context)
        case let .tapCount(target, emoji, mode):
            TapCountAnswerView(target: target, emoji: emoji, mode: mode, context: context)
        case let .pay(target, wallet):
            PayAnswerView(target: target, wallet: wallet, context: context)
        case let .pairs(items):
            PairsAnswerView(items: items, context: context)
        case let .numberPad(answer):
            NumberPadAnswerView(answer: answer, context: context)
        case let .story(id):
            if let story = app.library.story(id) {
                StoryReaderView(story: story, palette: context.palette) { context.submit(.storyFinished) }
            }
        }
    }
}

/// The "I am done" button shared by the answer areas that need one.
struct CheckButton: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        BigButton(title: app.childText("ui.check"), icon: "checkmark", tint: theme.success, deep: Color(hex: 0x0C5C3E), action: action)
            .disabled(!enabled)
            .accessibilityIdentifier("checkButton")
    }
}

import LearningCore
import SwiftUI

/// The home of the child's area: four islands on a calm sea, and one big button to carry on.
struct MapView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.loc) private var loc
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var openWorld: LearningWorld?
    @State private var bubble = ""
    @State private var mood: MascotMood = .waving

    var body: some View {
        GeometryReader { proxy in
            let landscape = proxy.size.width > proxy.size.height
            let compactHeight = proxy.size.height < 720
            let narrow = proxy.size.width < 520
            let roomy = min(proxy.size.width, proxy.size.height) >= 700
            ZStack {
                SeaBackground().ignoresSafeArea()

                VStack(spacing: compactHeight ? 6 : 14) {
                    header
                    if let world = openWorld {
                        WorldPathView(world: world, onBack: { withAnimation(Theme.spring) { openWorld = nil } },
                                      onLocked: { speak(app.childText("ui.worldLocked"), mood: .encouraging) },
                                      onLimit: { speak(app.childText("ui.limitReached"), mood: .sleeping) })
                            .transition(reduceMotion ? .opacity : .move(edge: .trailing).combined(with: .opacity))
                    } else {
                        islands(landscape: landscape, compact: compactHeight)
                            .transition(reduceMotion ? .opacity : .move(edge: .leading).combined(with: .opacity))
                    }
                    footer(compact: compactHeight, narrow: narrow, roomy: roomy)
                }
                .padding(.horizontal, roomy ? 28 : 16)
                .padding(.top, 8)
                .padding(.bottom, roomy ? 20 : 10)
                .environment(\.roomy, roomy)
            }
        }
        .onAppear {
            if bubble.isEmpty {
                let greeting = app.library.prompts.greetings.randomElement() ?? ""
                speak(app.dailyLimitReached ? app.childText("ui.limitReached") : greeting,
                      mood: app.dailyLimitReached ? .sleeping : .waving)
            }
        }
        .onChange(of: app.session == nil) { _, closed in
            if closed, app.dailyLimitReached { speak(app.childText("ui.limitReached"), mood: .sleeping) }
        }
    }

    private func speak(_ text: String, mood newMood: MascotMood) {
        withAnimation(Theme.spring) {
            bubble = text
            mood = newMood
        }
        app.audio.say(text)
    }

    private var header: some View {
        HStack(spacing: 12) {
            Button {
                app.effects.play(.tap)
                app.showProfiles()
            } label: {
                HStack(spacing: 8) {
                    Text(app.profile?.avatar ?? "🐱").font(.system(size: 30))
                    Text(app.profile?.nickname ?? "")
                        .font(theme.ui(19, .heavy))
                        .foregroundStyle(theme.ink)
                        .lineLimit(1)
                }
                .padding(.horizontal, 14)
                .frame(minHeight: 52)
            }
            .buttonStyle(ChunkyButtonStyle(fill: theme.surface, edge: theme.outline, corner: 26, depth: 5))
            .accessibilityIdentifier("profileButton")
            Spacer()
            if !app.audio.hasPortugueseVoice {
                // No voice on this device: an adult can find out why in the parents' area.
                RoundIconButton(icon: "speaker.slash.fill", label: loc("parents.noVoice.title"), size: 54, tint: theme.retry) {
                    app.askForParents()
                }
                .accessibilityIdentifier("noVoiceButton")
            }
            RoundIconButton(icon: "book.closed.fill", label: app.childText("ui.stickers"), size: 54, tint: theme.world("stories").main) {
                app.effects.play(.pop)
                app.albumOpen = true
            }
            .accessibilityIdentifier("albumButton")
            RoundIconButton(icon: "lock.fill", label: loc("parents.open"), size: 54, tint: theme.inkSoft) {
                app.askForParents()
            }
            .accessibilityIdentifier("parentsButton")
        }
    }

    @ViewBuilder
    private func islands(landscape: Bool, compact: Bool) -> some View {
        let worlds = app.activeWorlds
        let columns = landscape ? min(4, max(worlds.count, 1)) : 2
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: columns), spacing: 14) {
                ForEach(Array(worlds.enumerated()), id: \.element.id) { index, world in
                    IslandButton(world: world, index: index, compact: compact) {
                        app.effects.play(.pop)
                        app.audio.say(world.title)
                        withAnimation(Theme.spring) { openWorld = world }
                    }
                    .accessibilityIdentifier("island-\(world.id)")
                }
            }
            .padding(.vertical, 6)
            .frame(maxWidth: 1100)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxHeight: .infinity)
    }

    @ViewBuilder
    private func footer(compact: Bool, narrow: Bool, roomy: Bool) -> some View {
        let layout = narrow ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(alignment: .bottom, spacing: 10))
        layout {
            MascotBubble(text: bubble, mood: mood, mascotSize: compact ? 70 : (roomy ? 130 : 96)) {
                app.audio.say(bubble)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if !app.dailyLimitReached, let next = app.nextUnit {
                BigButton(title: app.childText("ui.play"), icon: "play.fill") {
                    app.start(next)
                }
                .accessibilityIdentifier("continueButton")
                .popIn(delay: 0.2)
            }
        }
    }
}

/// One island: a blob of sand with the world's emoji, name and progress.
private struct IslandButton: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.roomy) private var roomy
    let world: LearningWorld
    let index: Int
    let compact: Bool
    let action: () -> Void
    @State private var bobbing = false

    var body: some View {
        let palette = theme.world(world.id)
        let progress = app.curriculum.progress(of: world, book: app.book)
        Button(action: action) {
            let art: CGFloat = compact ? 84 : (roomy ? 230 : 128)
            VStack(spacing: compact ? 2 : 8) {
                ZStack {
                    Ellipse().fill(palette.sand).frame(width: art * 1.5, height: art * 0.56).offset(y: art * 0.26)
                    Ellipse().fill(palette.main.opacity(0.9)).frame(width: art * 1.04, height: art * 0.45).offset(y: art * 0.17)
                    Text(world.emoji).font(.system(size: art * 0.55))
                        .offset(y: bobbing && !reduceMotion ? -5 : 0)
                }
                .frame(height: art)
                Text(world.title)
                    .font(theme.ui(compact ? 16 : (roomy ? 30 : 20), .heavy))
                    .foregroundStyle(theme.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
                ProgressView(value: progress)
                    .tint(palette.main)
                    .scaleEffect(y: 2.2)
                    .padding(.horizontal, 18)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, compact ? 8 : (roomy ? 34 : 16))
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(ChunkyButtonStyle(fill: theme.surface, edge: palette.main, corner: 34, depth: 7))
        .popIn(delay: Double(index) * 0.08)
        .accessibilityLabel(Text(verbatim: "\(world.title), \(Int(progress * 100))%"))
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.8 + Double(index) * 0.25).repeatForever(autoreverses: true)) { bobbing = true }
        }
    }
}

/// The steps of one world, laid out as a winding path.
private struct WorldPathView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    let world: LearningWorld
    let onBack: () -> Void
    let onLocked: () -> Void
    /// Called when a step is tapped after today's time is used up.
    let onLimit: () -> Void

    var body: some View {
        let palette = theme.world(world.id)
        let current = app.curriculum.currentUnit(in: world, book: app.book)
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                RoundIconButton(icon: "chevron.left", label: "Voltar", size: 52, action: onBack)
                    .accessibilityIdentifier("worldBack")
                Text(verbatim: "\(world.emoji) \(world.title)")
                    .font(theme.ui(24, .heavy))
                    .foregroundStyle(theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Spacer()
            }
            ScrollViewReader { reader in
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 104, maximum: 140), spacing: 12)], spacing: 16) {
                        ForEach(Array(world.units.enumerated()), id: \.element.id) { index, unit in
                            let unlocked = app.isUnlocked(unit)
                            UnitNode(unit: unit, number: index + 1, palette: palette, unlocked: unlocked,
                                     stars: app.curriculum.stars(for: unit, in: app.book), isCurrent: unit.id == current?.id) {
                                if unlocked, app.dailyLimitReached {
                                    onLimit()
                                } else if unlocked {
                                    app.start(unit)
                                } else {
                                    app.effects.play(.step)
                                    app.haptics.nudge()
                                    onLocked()
                                }
                            }
                            .id(unit.id)
                            .accessibilityIdentifier("unit-\(unit.id)")
                        }
                    }
                    .padding(.vertical, 10)
                    .frame(maxWidth: 900)
                    .frame(maxWidth: .infinity)
                }
                .onAppear {
                    if let current { reader.scrollTo(current.id, anchor: .center) }
                }
            }
        }
    }
}

private struct UnitNode: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let unit: LearningUnit
    let number: Int
    let palette: WorldPalette
    let unlocked: Bool
    let stars: Int
    let isCurrent: Bool
    let action: () -> Void
    @State private var pulsing = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                ZStack {
                    if isCurrent {
                        Circle().stroke(palette.main.opacity(0.45), lineWidth: 5)
                            .frame(width: 88, height: 88)
                            .scaleEffect(pulsing ? 1.14 : 0.98)
                            .opacity(pulsing ? 0.2 : 0.9)
                    }
                    Circle().fill(unlocked ? palette.deep : theme.outline).frame(width: 76, height: 76).offset(y: 5)
                    Circle().fill(unlocked ? palette.main : theme.surfaceRaised).frame(width: 76, height: 76)
                    if unlocked {
                        Text(unit.emoji).font(.system(size: 36))
                    } else {
                        Image(systemName: "lock.fill").font(.system(size: 26, weight: .bold)).foregroundStyle(theme.inkSoft)
                    }
                }
                .frame(width: 96, height: 96)
                StarRow(filled: stars, size: 15)
                Text(unit.title)
                    .font(theme.ui(13, .bold))
                    .foregroundStyle(unlocked ? theme.ink : theme.inkSoft)
                    .lineLimit(2, reservesSpace: true)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(theme.surface.opacity(0.92), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: "\(number). \(unit.title)"))
        .accessibilityValue(Text(verbatim: unlocked ? "\(stars)/3 ★" : "🔒"))
        .onAppear {
            guard isCurrent, !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) { pulsing = true }
        }
    }
}

/// A calm sea with slow waves and a soft sky.
struct SeaBackground: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
            Canvas { context, size in
                let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
                let sky = theme.isDark ? [Color(hex: 0x101826), Color(hex: 0x16263A)] : [Color(hex: 0xFFF3DC), Color(hex: 0xCDEBF7)]
                context.fill(Path(CGRect(origin: .zero, size: size)),
                             with: .linearGradient(Gradient(colors: sky), startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
                let tones: [Color] = theme.isDark
                    ? [Color(hex: 0x17344D), Color(hex: 0x143049), Color(hex: 0x102A42)]
                    : [Color(hex: 0xA9DDF0), Color(hex: 0x8FD0EA), Color(hex: 0x7CC4E2)]
                for layer in 0 ..< 3 {
                    let base = size.height * (0.34 + Double(layer) * 0.2)
                    var wave = Path()
                    wave.move(to: CGPoint(x: 0, y: size.height))
                    wave.addLine(to: CGPoint(x: 0, y: base))
                    var x: CGFloat = 0
                    while x <= size.width + 12 {
                        let y = base + sin(Double(x) / 70 + time * (0.5 + Double(layer) * 0.2) + Double(layer) * 2) * 7
                        wave.addLine(to: CGPoint(x: x, y: y))
                        x += 12
                    }
                    wave.addLine(to: CGPoint(x: size.width, y: size.height))
                    wave.closeSubpath()
                    context.fill(wave, with: .color(tones[layer].opacity(0.75)))
                }
            }
        }
        .accessibilityHidden(true)
    }
}

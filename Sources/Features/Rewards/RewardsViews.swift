import LearningCore
import SwiftUI

/// The end of a session: stars, a new sticker for the album and a calm goodbye.
struct SessionEndView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.roomy) private var roomy
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let session: SessionModel
    let onClose: () -> Void
    @State private var starsShown = 0

    var body: some View {
        let stars = max(1, session.summary.stars)
        GeometryReader { proxy in
            let short = proxy.size.height < 560
            ZStack {
                ConfettiView()
                ScrollView {
                    Group {
                        if short {
                            HStack(spacing: 24) {
                                VStack(spacing: 8) {
                                    MascotView(mood: .cheering, size: 104)
                                    starRow(stars, size: 38)
                                }
                                VStack(spacing: 10) {
                                    farewell(size: 21)
                                    HStack(spacing: 16) {
                                        stickerCard(size: 76)
                                        closeButton
                                    }
                                }
                            }
                        } else {
                            VStack(spacing: 18) {
                                MascotView(mood: .cheering, size: roomy ? 240 : 150)
                                starRow(stars, size: roomy ? 84 : 54)
                                farewell(size: roomy ? 38 : 26)
                                stickerCard(size: roomy ? 170 : 110)
                                closeButton.padding(.top, 6)
                            }
                        }
                    }
                    .padding(short ? 12 : 24)
                    .frame(maxWidth: short ? 760 : (roomy ? 760 : 520))
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .environment(\.tight, short)
        }
        .task {
            for index in 1 ... stars {
                try? await Task.sleep(for: .milliseconds(reduceMotion ? 10 : 380))
                app.effects.play(.star)
                withAnimation(reduceMotion ? nil : Theme.bouncy) { starsShown = index }
            }
        }
    }

    private func starRow(_ stars: Int, size: CGFloat) -> some View {
        HStack(spacing: size * 0.18) {
            ForEach(0 ..< 3, id: \.self) { index in
                Image(systemName: index < stars ? "star.fill" : "star")
                    .font(.system(size: size, weight: .bold))
                    .foregroundStyle(index < stars ? theme.star : theme.outline)
                    .scaleEffect(index < starsShown || index >= stars ? 1 : 0.1)
                    .rotationEffect(.degrees(index < starsShown || index >= stars || reduceMotion ? 0 : -90))
                    .offset(y: index == 1 ? -size * 0.18 : 0)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text(verbatim: "\(stars)/3 ★"))
        .accessibilityIdentifier("sessionStars")
    }

    private func farewell(size: CGFloat) -> some View {
        Text(session.message)
            .font(theme.reading(size, bold: true))
            .foregroundStyle(theme.ink)
            .multilineTextAlignment(.center)
            .accessibilityIdentifier("farewell")
    }

    @ViewBuilder
    private func stickerCard(size: CGFloat) -> some View {
        if let sticker = session.sticker {
            VStack(spacing: 6) {
                Text(app.childText("ui.newSticker"))
                    .font(theme.ui(size > 90 ? 18 : 14, .heavy))
                    .foregroundStyle(theme.inkSoft)
                StickerTile(sticker: sticker, owned: true, size: size)
            }
            .popIn(delay: 0.9)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("newSticker")
        }
    }

    private var closeButton: some View {
        BigButton(title: app.childText("ui.continue"), icon: "house.fill", action: onClose)
            .accessibilityIdentifier("finishSession")
    }
}

/// One sticker: in colour when earned, a soft outline when still to come.
struct StickerTile: View {
    @Environment(\.theme) private var theme
    let sticker: StickerEntry
    let owned: Bool
    var size: CGFloat = 76

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                .fill(owned ? theme.surface : theme.surfaceRaised.opacity(0.6))
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                .strokeBorder(owned ? theme.amber : theme.outline, style: StrokeStyle(lineWidth: owned ? 3 : 2, dash: owned ? [] : [6, 5]))
            if owned {
                Text(sticker.emoji).font(.system(size: size * 0.58))
            } else {
                Image(systemName: "questionmark")
                    .font(.system(size: size * 0.34, weight: .heavy, design: .rounded))
                    .foregroundStyle(theme.outline)
            }
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(owned ? Double(sticker.id.stableHash % 9) - 4 : 0))
        .accessibilityElement()
        .accessibilityLabel(Text(owned ? sticker.name : "?"))
    }
}

/// The album: every sticker the child has earned, group by group.
struct StickerAlbumView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        let owned = app.ownedStickers
        let file = app.library.stickers
        ZStack {
            LinearGradient(colors: [theme.background, theme.world("stories").soft], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(spacing: 10) {
                HStack(spacing: 12) {
                    RoundIconButton(icon: "chevron.left", label: "Voltar", size: 52) { app.albumOpen = false }
                        .accessibilityIdentifier("albumBack")
                    Text(app.childText("ui.stickers"))
                        .font(theme.ui(26, .heavy))
                        .foregroundStyle(theme.ink)
                    Spacer()
                    Text(verbatim: "\(owned.count)/\(file.stickers.count)")
                        .font(theme.ui(20, .heavy))
                        .foregroundStyle(theme.inkSoft)
                        .accessibilityIdentifier("albumCount")
                }
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        ForEach(file.groups) { group in
                            Text(group.name)
                                .font(theme.ui(19, .heavy))
                                .foregroundStyle(theme.inkSoft)
                                .accessibilityAddTraits(.isHeader)
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 76, maximum: 96), spacing: 12)], spacing: 12) {
                                ForEach(file.stickers.filter { $0.group == group.id }) { sticker in
                                    Button {
                                        guard owned.contains(sticker.id) else { return }
                                        app.effects.play(.pop)
                                        app.audio.say(sticker.name)
                                    } label: {
                                        StickerTile(sticker: sticker, owned: owned.contains(sticker.id))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 8)
                    .frame(maxWidth: 900)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
    }
}

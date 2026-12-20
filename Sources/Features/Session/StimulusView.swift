import LearningCore
import SwiftUI

/// The thing the question is about, shown big.
struct StimulusView: View {
    @Environment(\.theme) private var theme
    @Environment(\.tight) private var tight
    @Environment(\.roomy) private var roomy
    let stimulus: Stimulus
    let palette: WorldPalette
    let onListen: () -> Void

    /// Sizes shrink a little on small screens.
    private var k: CGFloat { tight ? 0.72 : (roomy ? 1.8 : 1) }

    var body: some View {
        content
            .padding(tight ? 8 : 14)
            .frame(maxWidth: .infinity, minHeight: tight ? 64 : 90)
            .background(theme.surface.opacity(0.9), in: RoundedRectangle(cornerRadius: theme.corner, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: theme.corner, style: .continuous).strokeBorder(theme.outline, lineWidth: 1.5))
    }

    @ViewBuilder
    private var content: some View {
        switch stimulus {
        case .none:
            EmptyView()
        case let .emoji(emoji):
            Text(emoji).font(.system(size: 96 * k)).minimumScaleFactor(0.4).popIn()
        case let .word(word):
            reading(word, size: 58 * k)
        case let .letter(upper, lower):
            HStack(spacing: 28) {
                reading(upper, size: 120 * k).foregroundStyle(palette.main)
                reading(lower, size: 120 * k).foregroundStyle(palette.deep)
            }
            .popIn()
        case let .bigText(text):
            reading(text, size: 104 * k).foregroundStyle(palette.main).popIn()
        case .listen:
            ListenButton(palette: palette, scale: k, action: onListen)
        case let .syllableSum(parts):
            HStack(spacing: 10) {
                ForEach(Array(parts.enumerated()), id: \.offset) { index, part in
                    if index > 0 {
                        Text(verbatim: "+").font(theme.ui(34, .heavy)).foregroundStyle(theme.inkSoft)
                    }
                    chip(part, size: 44 * k)
                }
            }
        case let .wordGap(pieces, gap, emoji):
            VStack(spacing: 8) {
                Text(emoji).font(.system(size: 72 * k)).minimumScaleFactor(0.4)
                HStack(spacing: 6) {
                    ForEach(Array(pieces.enumerated()), id: \.offset) { index, piece in
                        if index == gap {
                            blank(width: 64 * k, height: 60 * k)
                        } else {
                            chip(piece, size: 38 * k)
                        }
                    }
                }
            }
        case let .sentenceGap(words, gap, end):
            FlowLayout(spacing: 9, lineSpacing: 10) {
                ForEach(Array(words.enumerated()), id: \.offset) { index, word in
                    if index == gap {
                        blank(width: 84 * k, height: 44 * k)
                    } else {
                        reading(index == words.count - 1 ? word + end : word, size: 32 * k)
                    }
                }
                if gap == words.count - 1 { reading(end, size: 32 * k) }
            }
        case let .sentence(text):
            reading(text, size: 34 * (tight ? 0.8 : k), lines: 4)
        case let .objects(emoji, count):
            ObjectsGrid(emoji: emoji, count: count, maxSize: 54 * max(k, 1)).frame(minHeight: 110 * k, maxHeight: 240 * k)
        case let .groups(emoji, groups, perGroup):
            FlowLayout(spacing: 10, lineSpacing: 10) {
                ForEach(0 ..< groups, id: \.self) { _ in
                    HStack(spacing: 2) {
                        ForEach(0 ..< perGroup, id: \.self) { _ in Text(emoji).font(.system(size: 26 * k)) }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(palette.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(palette.main, lineWidth: 2))
                }
            }
            .accessibilityElement()
            .accessibilityLabel(Text(verbatim: "\(groups) × \(perGroup) \(emoji)"))
        case let .base10(tens, units):
            Base10View(tens: tens, units: units).frame(minHeight: 150 * k, maxHeight: 270 * k)
        case let .equation(text):
            Text(text).font(theme.ui(64 * k, .heavy)).foregroundStyle(theme.ink).lineLimit(1).minimumScaleFactor(0.35)
        case let .equationObjects(a, b, minus, emoji):
            if minus {
                ObjectsGrid(emoji: emoji, count: a, maxSize: 46 * max(k, 1), crossedOut: b).frame(minHeight: 110 * k, maxHeight: 200 * k)
            } else {
                HStack(spacing: 10) {
                    ObjectsGrid(emoji: emoji, count: a, maxSize: 44 * max(k, 1))
                    Text(verbatim: "+").font(theme.ui(40, .heavy)).foregroundStyle(palette.main)
                    ObjectsGrid(emoji: emoji, count: b, maxSize: 44 * max(k, 1))
                }
                .frame(minHeight: 110 * k, maxHeight: 200 * k)
            }
        case let .numberLine(max, start, jump):
            NumberLineView(max: max, start: start, jump: jump)
        case let .clock(hour, minute):
            ClockFace(hour: hour, minute: minute).frame(minHeight: 130 * k, maxHeight: 250 * k)
        case let .digitalClock(text):
            Text(text)
                .font(.system(size: 66 * k, weight: .heavy, design: .monospaced))
                .foregroundStyle(Color(hex: 0x9BF2C2))
                .padding(.horizontal, 26)
                .padding(.vertical, 12)
                .background(Color(hex: 0x1B2A24), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .minimumScaleFactor(0.5)
        case let .coins(values):
            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(Array(values.enumerated()), id: \.offset) { index, value in
                    MoneyPiece(cents: value, scale: roomy ? 1.4 : 1).popIn(delay: Double(index) * 0.05)
                }
            }
        case let .price(emoji, cents):
            HStack(spacing: 16) {
                Text(emoji).font(.system(size: 76 * k))
                Text(verbatim: PortugueseNumbers.money(cents: cents))
                    .font(theme.ui(34 * k, .heavy))
                    .foregroundStyle(theme.ink)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(theme.amberSoft, in: Capsule())
                    .overlay(Capsule().strokeBorder(theme.amber, lineWidth: 2))
            }
        case let .shape(kind):
            ShapeFigure(kind: kind, color: palette.main).frame(minHeight: 100 * k, maxHeight: 200 * k).padding(6)
        case let .sequence(cells):
            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(Array(cells.enumerated()), id: \.offset) { _, cell in
                    if cell == "?" {
                        blank(width: 58 * k, height: 58 * k)
                    } else {
                        chip(cell, size: 34 * k)
                    }
                }
            }
        case let .problem(text, emoji):
            VStack(spacing: 10) {
                Text(emoji).font(.system(size: 60 * k)).minimumScaleFactor(0.4)
                reading(text, size: 25 * (tight ? 0.84 : k), lines: 7)
            }
        }
    }

    private func reading(_ text: String, size: CGFloat, lines: Int = 1) -> some View {
        Text(text)
            .font(theme.reading(size, bold: true))
            .tracking(theme.tracking(size))
            .lineSpacing(theme.lineSpacing)
            .foregroundStyle(theme.ink)
            .lineLimit(lines)
            .minimumScaleFactor(lines == 1 ? 0.3 : 0.6)
            .multilineTextAlignment(.center)
    }

    private func chip(_ text: String, size: CGFloat) -> some View {
        Text(text)
            .font(theme.reading(size, bold: true))
            .foregroundStyle(theme.ink)
            .padding(.horizontal, 14)
            .frame(minWidth: size * 1.5, minHeight: size * 1.5)
            .background(palette.soft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(palette.main.opacity(0.6), lineWidth: 2))
    }

    private func blank(width: CGFloat, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .strokeBorder(palette.main, style: StrokeStyle(lineWidth: 3, dash: [7, 6]))
            .frame(width: width, height: height)
            .background(palette.soft.opacity(0.5), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .accessibilityLabel(Text(verbatim: "?"))
    }
}

/// A big speaker: tap to hear the question again.
private struct ListenButton: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let palette: WorldPalette
    var scale: CGFloat = 1
    let action: () -> Void
    @State private var pulsing = false

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle().fill(palette.main.opacity(0.18)).frame(width: 150 * scale, height: 150 * scale).scaleEffect(pulsing ? 1.1 : 0.9)
                Image(systemName: "speaker.wave.3.fill")
                    .font(.system(size: 50 * scale, weight: .heavy))
                    .foregroundStyle(.white)
                    .symbolEffect(.variableColor.iterative, isActive: app.audio.isSpeaking && !reduceMotion)
                    .frame(width: 112 * scale, height: 112 * scale)
                    .background(palette.main, in: Circle())
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(app.childText("ui.listen")))
        .accessibilityIdentifier("listenButton")
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { pulsing = true }
        }
    }
}

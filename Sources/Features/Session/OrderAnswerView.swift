import LearningCore
import SwiftUI

/// Tiles to put in order: tap a tile to send it to the next free place, tap it again to take it back.
struct OrderAnswerView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.roomy) private var roomy
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    let pool: [String]
    let solution: [String]
    let style: OrderStyle
    let context: AnswerContext
    /// For each place, the index in `pool` of the tile sitting there.
    @State private var placed: [Int?] = []
    @Namespace private var tiles

    private var fontSize: CGFloat {
        let base: CGFloat
        switch style {
        case .letters: base = 38
        case .syllables, .numbers: base = 34
        case .words: base = 26
        }
        if verticalSizeClass == .compact { return base * 0.72 }
        return roomy ? base * 1.8 : base
    }

    private var tileSide: CGFloat { roomy ? 112 : (verticalSizeClass == .compact ? 44 : 60) }

    var body: some View {
        VStack(spacing: 18) {
            FlowLayout(spacing: 8, lineSpacing: 10) {
                ForEach(Array(slots.enumerated()), id: \.offset) { index, tile in
                    if let tile {
                        tileView(tile, inSlot: true)
                            .onTapGesture { remove(at: index) }
                            .accessibilityIdentifier("slot-\(index)")
                    } else {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(context.palette.main, style: StrokeStyle(lineWidth: 3, dash: [7, 6]))
                            .frame(width: style == .words ? tileSide * 1.3 : tileSide, height: tileSide)
                            .accessibilityHidden(true)
                    }
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(theme.surface.opacity(0.75), in: RoundedRectangle(cornerRadius: 24, style: .continuous))

            FlowLayout(spacing: 10, lineSpacing: 12) {
                ForEach(Array(pool.enumerated()), id: \.offset) { index, _ in
                    if slots.contains(index) {
                        tileView(index, inSlot: false).hidden()
                    } else {
                        tileView(index, inSlot: false)
                            .onTapGesture { place(index) }
                            .accessibilityIdentifier("tile-\(index)")
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .onChange(of: context.attempt) { _, _ in afterMistake() }
        .allowsHitTesting(!context.locked)
    }

    private var slots: [Int?] {
        placed.isEmpty ? Array(repeating: nil, count: solution.count) : placed
    }

    private func tileView(_ index: Int, inSlot: Bool) -> some View {
        let done = context.solved || context.revealed
        return Text(pool[index])
            .font(theme.reading(fontSize, bold: true))
            .tracking(theme.tracking(fontSize))
            .foregroundStyle(theme.ink)
            .padding(.horizontal, 14)
            .frame(minWidth: tileSide, minHeight: tileSide)
            .background(done && inSlot ? theme.successSoft : (inSlot ? context.palette.soft : theme.surface),
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(done && inSlot ? theme.success : context.palette.main, lineWidth: 2.5))
            .shadow(color: theme.shadow.opacity(inSlot ? 0 : 0.7), radius: 0, y: 4)
            .matchedGeometryEffect(id: index, in: tiles, isSource: true)
            .contentShape(Rectangle())
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel(Text(pool[index]))
    }

    private func place(_ index: Int) {
        var current = slots
        guard let free = current.firstIndex(of: nil) else { return }
        app.effects.play(.snap)
        app.haptics.tick()
        current[free] = index
        animate(reduceMotion: reduceMotion) { placed = current }
        if !current.contains(nil) {
            context.submit(.order(current.compactMap { $0.map { pool[$0] } }))
        }
    }

    private func remove(at slot: Int) {
        var current = slots
        guard current[slot] != nil else { return }
        app.effects.play(.tap)
        current[slot] = nil
        animate(reduceMotion: reduceMotion) { placed = current }
    }

    /// After a first mistake only the misplaced tiles go back. After the second, the answer is laid out.
    private func afterMistake() {
        var current = slots
        if context.revealed {
            var free = Set(pool.indices)
            current = solution.map { wanted in
                let match = free.sorted().first { pool[$0] == wanted }
                if let match { free.remove(match) }
                return match
            }
        } else {
            for (slot, tile) in current.enumerated() {
                if let tile, pool[tile] != solution[slot] { current[slot] = nil }
            }
        }
        animate(reduceMotion: reduceMotion) { placed = current }
    }
}

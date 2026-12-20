import LearningCore
import SwiftUI

/// Two to four big buttons. A wrong one fades out, the right one lights up.
struct ChoiceAnswerView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.tight) private var tight
    @Environment(\.roomy) private var roomy
    let options: [ChoiceOption]
    let correct: Int
    let context: AnswerContext
    @State private var wrong: Set<Int> = []

    private var columns: Int {
        let long = options.contains { option in
            switch option.content {
            case let .text(text): return text.count > 12
            case let .picture(_, caption): return caption.count > 12
            default: return false
            }
        }
        return long ? 1 : 2
    }

    var body: some View {
        let showAnswer = context.solved || context.revealed
        let rows = stride(from: 0, to: options.count, by: columns).map { Array(options[$0 ..< min($0 + columns, options.count)]) }
        VStack(spacing: tight ? 12 : 16) {
            ForEach(Array(rows.enumerated()), id: \.offset) { rowIndex, row in
                HStack(spacing: 12) {
                    ForEach(Array(row.enumerated()), id: \.element.id) { columnIndex, option in
                        button(option, index: rowIndex * columns + columnIndex, showAnswer: showAnswer)
                    }
                }
            }
        }
        .frame(maxHeight: .infinity, alignment: roomy ? .center : .top)
    }

    private func button(_ option: ChoiceOption, index: Int, showAnswer: Bool) -> some View {
        let isRight = option.id == correct
        return Button {
            app.haptics.tick()
            if !isRight { wrong.insert(option.id) }
            context.submit(.choice(option.id))
        } label: {
            ChoiceLabel(content: option.content, palette: context.palette, k: roomy ? 1.9 : 1)
                .frame(maxWidth: .infinity, minHeight: columns == 1 ? 46 : 54, maxHeight: (columns == 1 ? 84 : 132) * (roomy ? 2.1 : 1))
                .padding(tight ? 5 : 8)
                .overlay(alignment: .topTrailing) {
                    if showAnswer, isRight {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(theme.success)
                            .padding(5)
                            .popIn()
                    }
                }
        }
        .buttonStyle(ChunkyButtonStyle(
            fill: showAnswer && isRight ? theme.successSoft : theme.surface,
            edge: showAnswer && isRight ? theme.success : context.palette.main.opacity(0.55)))
        .disabled(context.locked || wrong.contains(option.id))
        .opacity(showAnswer && !isRight ? 0.4 : 1)
        .popIn(delay: Double(index) * 0.05)
        .accessibilityIdentifier("choice-\(index)")
    }
}

private struct ChoiceLabel: View {
    @Environment(\.theme) private var theme
    let content: ChoiceContent
    let palette: WorldPalette
    var k: CGFloat = 1

    var body: some View {
        switch content {
        case let .text(text):
            let size: CGFloat = (text.count <= 3 ? 46 : (text.count <= 10 ? 34 : 24)) * k
            Text(text)
                .font(theme.reading(size, bold: true))
                .tracking(theme.tracking(size))
                .foregroundStyle(theme.ink)
                .lineLimit(3)
                .minimumScaleFactor(0.5)
                .multilineTextAlignment(.center)
        case let .emoji(emoji):
            Text(emoji).font(.system(size: 60 * k)).minimumScaleFactor(0.4)
        case let .picture(emoji, caption):
            VStack(spacing: 2) {
                Text(emoji).font(.system(size: 50 * k)).minimumScaleFactor(0.5)
                Text(caption)
                    .font(theme.reading(20 * k, bold: true))
                    .foregroundStyle(theme.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
            }
        case let .letter(letter):
            Text(letter).font(theme.reading(58 * k, bold: true)).foregroundStyle(theme.ink).minimumScaleFactor(0.5)
        case let .objects(emoji, count):
            ObjectsGrid(emoji: emoji, count: count, maxSize: 34 * k).frame(minHeight: 48, maxHeight: 96 * k)
        case let .shape(kind):
            ShapeFigure(kind: kind, color: palette.main).frame(minHeight: 44, maxHeight: 78 * k)
        case let .clock(hour, minute):
            ClockFace(hour: hour, minute: minute).frame(minHeight: 50, maxHeight: 116 * k)
        }
    }
}

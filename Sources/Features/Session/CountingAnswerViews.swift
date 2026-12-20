import LearningCore
import SwiftUI

/// Clap once for each syllable, or pick that many things out of a group.
struct TapCountAnswerView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.roomy) private var roomy
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let target: Int
    let emoji: String
    let mode: TapCountMode
    let context: AnswerContext
    @State private var claps = 0
    @State private var chosen: Set<Int> = []
    @State private var bump = false

    private var short: Bool { verticalSizeClass == .compact }

    var body: some View {
        VStack(spacing: short ? 6 : 14) {
            switch mode {
            case .claps: clapArea
            case let .objects(total): objectArea(total: total)
            }
            Spacer(minLength: 0)
            CheckButton(enabled: !context.locked && count > 0) { context.submit(.count(count)) }
        }
        .onChange(of: context.revealed) { _, revealed in
            guard revealed else { return }
            animate(reduceMotion: reduceMotion) {
                claps = target
                chosen = Set(0 ..< target)
            }
        }
    }

    private var count: Int {
        if case .claps = mode { return claps }
        return chosen.count
    }

    private var clapArea: some View {
        VStack(spacing: short ? 6 : 12) {
            HStack(spacing: 8) {
                ForEach(0 ..< 6, id: \.self) { index in
                    Circle()
                        .fill(index < claps ? context.palette.main : theme.surface)
                        .overlay(Circle().strokeBorder(context.palette.main.opacity(0.5), lineWidth: 2))
                        .frame(width: short ? 18 : 26, height: short ? 18 : 26)
                }
            }
            .accessibilityElement()
            .accessibilityLabel(Text(verbatim: "\(claps)"))
            HStack(spacing: 18) {
                Button {
                    guard claps < 6 else { return }
                    app.effects.play(.step)
                    app.haptics.tap()
                    claps += 1
                    bump.toggle()
                } label: {
                    Text(emoji).font(.system(size: roomy ? 96 : (short ? 40 : 64)))
                        .frame(width: roomy ? 190 : (short ? 110 : 128), height: roomy ? 160 : (short ? 62 : 112))
                        .scaleEffect(bump && !reduceMotion ? 1.08 : 1)
                }
                .buttonStyle(ChunkyButtonStyle(fill: theme.surface, edge: context.palette.main, corner: 34, depth: 8))
                .accessibilityLabel(Text(verbatim: "Palma"))
                .accessibilityIdentifier("clapButton")
                RoundIconButton(icon: "arrow.counterclockwise", label: "Recomeçar", size: 54) { claps = 0 }
            }
        }
        .disabled(context.locked)
    }

    private func objectArea(total: Int) -> some View {
        FlowLayout(spacing: 8, lineSpacing: 8) {
            ForEach(0 ..< total, id: \.self) { index in
                let picked = chosen.contains(index)
                Button {
                    app.effects.play(picked ? .tap : .pop)
                    app.haptics.tick()
                    animate(Theme.bouncy, reduceMotion: reduceMotion) {
                        if picked { chosen.remove(index) } else { chosen.insert(index) }
                    }
                } label: {
                    Text(emoji)
                        .font(.system(size: roomy ? 56 : (short ? 26 : 38)))
                        .frame(width: roomy ? 92 : (short ? 44 : 62), height: roomy ? 92 : (short ? 44 : 62))
                        .background(picked ? context.palette.soft : theme.surface, in: Circle())
                        .overlay(Circle().strokeBorder(picked ? context.palette.main : theme.outline, lineWidth: picked ? 4 : 1.5))
                        .scaleEffect(picked ? 1.06 : 1)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(emoji))
                .accessibilityAddTraits(picked ? .isSelected : [])
                .accessibilityIdentifier("object-\(index)")
            }
        }
        .disabled(context.locked)
    }
}

/// Coins and notes in a purse: tap them into the tray until they add up to the price.
struct PayAnswerView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.roomy) private var roomy
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let target: Int
    let wallet: [Int]
    let context: AnswerContext
    @State private var paid: Set<Int> = []
    @Namespace private var money

    var body: some View {
        let total = paid.reduce(0) { $0 + wallet[$1] }
        VStack(spacing: 12) {
            VStack(spacing: 6) {
                FlowLayout(spacing: 6, lineSpacing: 6) {
                    ForEach(paid.sorted(), id: \.self) { index in piece(index) }
                }
                .frame(maxWidth: .infinity, minHeight: 70)
                Text(verbatim: PortugueseNumbers.money(cents: total))
                    .font(theme.ui(22, .heavy))
                    .foregroundStyle(context.solved ? theme.success : theme.ink)
                    .contentTransition(.numericText())
                    .accessibilityIdentifier("paidTotal")
            }
            .padding(10)
            .background(theme.surface.opacity(0.8), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(context.palette.main, style: StrokeStyle(lineWidth: 2.5, dash: [8, 6])))

            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(wallet.indices.filter { !paid.contains($0) }, id: \.self) { index in piece(index) }
            }
            .frame(minHeight: 70)
            Spacer(minLength: 0)
            CheckButton(enabled: !context.locked && !paid.isEmpty) { context.submit(.paid(paid.map { wallet[$0] })) }
        }
        .onChange(of: context.revealed) { _, revealed in
            guard revealed else { return }
            animate(reduceMotion: reduceMotion) { paid = Self.exactChange(for: target, from: wallet) }
        }
    }

    private func piece(_ index: Int) -> some View {
        Button {
            app.effects.play(.snap)
            app.haptics.tick()
            animate(reduceMotion: reduceMotion) {
                if paid.contains(index) { paid.remove(index) } else { paid.insert(index) }
            }
        } label: {
            MoneyPiece(cents: wallet[index], scale: roomy ? 1.4 : 1)
        }
        .buttonStyle(.plain)
        .matchedGeometryEffect(id: index, in: money)
        .disabled(context.locked)
        .accessibilityIdentifier("money-\(index)")
    }

    /// One way of paying the exact amount with what is in the purse.
    static func exactChange(for target: Int, from wallet: [Int]) -> Set<Int> {
        var reach: [Int: Set<Int>] = [0: []]
        for (index, value) in wallet.enumerated() {
            for (sum, used) in reach where sum + value <= target && reach[sum + value] == nil {
                reach[sum + value] = used.union([index])
            }
        }
        return reach[target] ?? []
    }
}

/// A keypad for typing a number.
struct NumberPadAnswerView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.tight) private var tight
    @Environment(\.roomy) private var roomy
    let answer: Int
    let context: AnswerContext
    @State private var typed = ""

    var body: some View {
        VStack(spacing: tight ? 6 : 10) {
            Text(typed.isEmpty ? " " : typed)
                .font(theme.ui(tight ? 34 : 46, .heavy))
                .foregroundStyle(context.solved || context.revealed ? theme.success : theme.ink)
                .frame(minWidth: 150, minHeight: tight ? 46 : 66)
                .padding(.horizontal, 16)
                .background(theme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(context.palette.main, lineWidth: 3))
                .accessibilityIdentifier("typedNumber")
                .accessibilityLabel(Text(typed))
            Grid(horizontalSpacing: 10, verticalSpacing: tight ? 9 : 12) {
                ForEach(0 ..< 3, id: \.self) { row in
                    GridRow {
                        ForEach(1 ... 3, id: \.self) { column in key(String(row * 3 + column)) }
                    }
                }
                GridRow {
                    Button {
                        if !typed.isEmpty { typed.removeLast() }
                    } label: {
                        keyLabel(Image(systemName: "delete.left.fill"))
                    }
                    .buttonStyle(ChunkyButtonStyle(fill: theme.surfaceRaised, edge: theme.outline, corner: 18, depth: 5))
                    .accessibilityLabel(Text(verbatim: "Apagar"))
                    key("0")
                    Button {
                        if let number = Int(typed) { context.submit(.number(number)) }
                    } label: {
                        keyLabel(Image(systemName: "checkmark")).foregroundStyle(.white)
                    }
                    .buttonStyle(ChunkyButtonStyle(fill: theme.success, edge: Color(hex: 0x0C5C3E), corner: 18, depth: 5))
                    .disabled(typed.isEmpty)
                    .accessibilityLabel(Text(app.childText("ui.check")))
                    .accessibilityIdentifier("key-ok")
                }
            }
            .frame(maxWidth: roomy ? 460 : 330)
            .disabled(context.locked)
            Spacer(minLength: 0)
        }
        .onChange(of: context.attempt) { _, _ in typed = context.revealed ? String(answer) : "" }
    }

    private func key(_ digit: String) -> some View {
        Button {
            guard typed.count < 3 else { return }
            app.effects.play(.tap)
            app.haptics.tick()
            typed += digit
        } label: {
            keyLabel(Text(digit))
        }
        .buttonStyle(ChunkyButtonStyle(fill: theme.surface, edge: context.palette.main.opacity(0.6), corner: 18, depth: 5))
        .accessibilityIdentifier("key-\(digit)")
    }

    private func keyLabel(_ content: some View) -> some View {
        content
            .font(theme.ui(tight ? 23 : 28, .heavy))
            .foregroundStyle(theme.ink)
            .frame(maxWidth: .infinity, minHeight: tight ? 40 : (roomy ? 72 : 54))
    }
}

/// Two columns to match, one tap on each side.
struct PairsAnswerView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.roomy) private var roomy
    @Environment(\.tight) private var tight
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let items: [PairItem]
    let context: AnswerContext
    @State private var left: Int?
    @State private var right: Int?
    @State private var matched: Set<Int> = []
    @State private var mistakes = 0
    @State private var rightOrder: [PairItem] = []

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            column(items, side: "L", selected: left) { pick(left: $0) }
            column(rightOrder.isEmpty ? items.reversed() : rightOrder, side: "R", selected: right) { pick(right: $0) }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .disabled(context.locked)
        .shake(mistakes)
        .animation(reduceMotion ? nil : .linear(duration: 0.3), value: mistakes)
        .onAppear {
            var generator = SeededGenerator(seed: context.exercise.id.stableHash)
            var shuffled = items.shuffled(using: &generator)
            if shuffled == items, shuffled.count > 1 { shuffled.swapAt(0, shuffled.count - 1) }
            rightOrder = shuffled
        }
        .onChange(of: context.attempt) { _, _ in
            animate(reduceMotion: reduceMotion) {
                matched = context.revealed ? Set(items.map(\.id)) : []
                mistakes = 0
                left = nil
                right = nil
            }
        }
    }

    private func column(_ entries: [PairItem], side: String, selected: Int?, pick: @escaping (Int) -> Void) -> some View {
        VStack(spacing: tight ? 7 : 12) {
            ForEach(entries) { item in
                let done = matched.contains(item.id)
                Button {
                    pick(item.id)
                } label: {
                    Text(side == "L" ? item.left : item.right)
                        .font(theme.reading(roomy ? 58 : (tight ? 30 : 40), bold: true))
                        .minimumScaleFactor(0.6)
                        .foregroundStyle(theme.ink)
                        .frame(maxWidth: .infinity, minHeight: roomy ? 92 : (tight ? 36 : 64))
                }
                .buttonStyle(ChunkyButtonStyle(
                    fill: done ? theme.successSoft : (selected == item.id ? context.palette.soft : theme.surface),
                    edge: done ? theme.success : context.palette.main.opacity(selected == item.id ? 1 : 0.5), corner: 20))
                .disabled(done)
                .accessibilityIdentifier("pair\(side)-\(item.id)")
            }
        }
        .frame(maxWidth: roomy ? 340 : 220)
    }

    private func pick(left id: Int) {
        app.effects.play(.tap)
        left = id
        compare()
    }

    private func pick(right id: Int) {
        app.effects.play(.tap)
        right = id
        compare()
    }

    private func compare() {
        guard let left, let right else { return }
        if left == right {
            app.effects.play(.snap)
            app.haptics.tick()
            animate(reduceMotion: reduceMotion) { _ = matched.insert(left) }
        } else {
            app.haptics.nudge()
            mistakes += 1
        }
        self.left = nil
        self.right = nil
        if matched.count == items.count { context.submit(.pairs(mistakes: mistakes)) }
    }
}

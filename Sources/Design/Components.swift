import SwiftUI

/// A chunky button that sinks when pressed, like a physical key.
struct ChunkyButtonStyle: ButtonStyle {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled
    var fill: Color
    var edge: Color
    var corner: CGFloat = 24
    var depth: CGFloat = 6

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .offset(y: pressed ? depth - 1 : 0)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: corner, style: .continuous).fill(edge).offset(y: depth)
                    RoundedRectangle(cornerRadius: corner, style: .continuous).fill(fill).offset(y: pressed ? depth - 1 : 0)
                }
            )
            .padding(.bottom, depth)
            .opacity(isEnabled ? 1 : 0.45)
            .animation(reduceMotion ? nil : .spring(response: 0.22, dampingFraction: 0.6), value: pressed)
            .contentShape(Rectangle())
    }
}

/// The main action of a screen: big, orange, with an icon so no reading is needed.
struct BigButton: View {
    @Environment(\.theme) private var theme
    @Environment(\.tight) private var tight
    @Environment(\.roomy) private var roomy
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    let title: String
    var icon: String?
    var tint: Color?
    var deep: Color?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let icon { Image(systemName: icon).font(theme.ui(tight ? 21 : (roomy ? 32 : 26), .heavy)) }
                Text(title).font(theme.ui(tight ? 20 : (roomy ? 30 : 24), .heavy)).lineLimit(1).minimumScaleFactor(0.6)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, tight ? 22 : (roomy ? 40 : 30))
            .frame(minWidth: tight ? 150 : (roomy ? 230 : 180), minHeight: verticalSizeClass == .compact ? 44 : (tight ? 54 : (roomy ? 84 : 68)))
        }
        .buttonStyle(ChunkyButtonStyle(fill: tint ?? theme.brandDeep, edge: deep ?? Color(hex: 0x7A2E04)))
    }
}

/// A round button with only an icon (back, listen, settings).
struct RoundIconButton: View {
    @Environment(\.theme) private var theme
    let icon: String
    let label: String
    var size: CGFloat = 60
    var tint: Color?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size * 0.42, weight: .heavy, design: .rounded))
                .foregroundStyle(tint ?? theme.ink)
                .frame(width: size, height: size)
        }
        .buttonStyle(ChunkyButtonStyle(fill: theme.surface, edge: theme.outline, corner: size / 2, depth: 5))
        .accessibilityLabel(label)
    }
}

/// One, two or three stars, filled or empty.
struct StarRow: View {
    @Environment(\.theme) private var theme
    let filled: Int
    var size: CGFloat = 18
    var total = 3

    var body: some View {
        HStack(spacing: size * 0.12) {
            ForEach(0 ..< total, id: \.self) { index in
                Image(systemName: index < filled ? "star.fill" : "star")
                    .font(.system(size: size, weight: .bold))
                    .foregroundStyle(index < filled ? theme.star : theme.outline)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text(verbatim: "\(filled)/\(total) ★"))
    }
}

/// Soft shapes drifting behind the content. Purely decorative.
struct FloatingBackdrop: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var symbols: [String] = ["a", "b", "c", "1", "2", "3", "é", "ã", "ç", "+"]
    var tint: Color?

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
            Canvas { context, size in
                let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
                for index in 0 ..< 16 {
                    let seed = Double(index)
                    let speed = 8 + seed.truncatingRemainder(dividingBy: 5) * 3
                    let x = (sin(seed * 12.9898) * 0.5 + 0.5) * size.width + sin(time / 5 + seed) * 18
                    let travel = (time * speed + seed * 97).truncatingRemainder(dividingBy: Double(size.height) + 160)
                    let y = Double(size.height) + 80 - travel
                    let symbol = symbols[index % symbols.count]
                    var text = context.resolve(
                        Text(symbol).font(.system(size: 30 + seed.truncatingRemainder(dividingBy: 4) * 12,
                                                  weight: .heavy, design: .rounded)))
                    text.shading = .color((tint ?? theme.brand).opacity(theme.isDark ? 0.12 : 0.10))
                    var layer = context
                    layer.translateBy(x: x, y: y)
                    layer.rotate(by: .degrees(sin(time / 4 + seed) * 14))
                    layer.draw(text, at: .zero)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// A burst of paper confetti for the end of a session. Decorative, and skipped with Reduce Motion.
struct ConfettiView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date()
    var colors: [Color] = [Color(hex: 0xF26B1D), Color(hex: 0xD99A1E), Color(hex: 0x0F8F83), Color(hex: 0x7A4FD6),
                           Color(hex: 0x2A6FD1), Color(hex: 0xE84F7B)]

    var body: some View {
        if reduceMotion {
            EmptyView()
        } else {
            TimelineView(.animation) { timeline in
                Canvas { context, size in
                    let elapsed = timeline.date.timeIntervalSince(start)
                    guard elapsed < 4.5 else { return }
                    for index in 0 ..< 90 {
                        let seed = Double(index)
                        let angle = (sin(seed * 78.233) * 0.5 + 0.5) * .pi + .pi
                        let power = 260 + (sin(seed * 12.9898) * 0.5 + 0.5) * 520
                        let t = elapsed
                        let x = size.width / 2 + cos(angle) * power * t * 0.55 + sin(t * 3 + seed) * 12
                        let y = size.height * 0.45 + sin(angle) * power * t * 0.75 + 420 * t * t
                        guard y < size.height + 20 else { continue }
                        var layer = context
                        layer.translateBy(x: x, y: y)
                        layer.rotate(by: .radians(t * 6 + seed))
                        layer.opacity = max(0, 1 - elapsed / 4.5)
                        let rect = CGRect(x: -5, y: -8, width: 10, height: 16 * abs(cos(t * 5 + seed)) + 3)
                        layer.fill(Path(roundedRect: rect, cornerRadius: 2), with: .color(colors[index % colors.count]))
                    }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}

extension View {
    /// Pops in with a spring the first time it appears.
    func popIn(delay: Double = 0) -> some View { modifier(PopIn(delay: delay)) }

    /// A little side-to-side shake, used for "not quite".
    func shake(_ trigger: Int) -> some View { modifier(Shake(animatableData: CGFloat(trigger))) }
}

private struct PopIn: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let delay: Double
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(shown || reduceMotion ? 1 : 0.6)
            .opacity(shown ? 1 : 0)
            .onAppear {
                withAnimation(reduceMotion ? .easeIn(duration: 0.15) : Theme.bouncy.delay(delay)) { shown = true }
            }
    }
}

private nonisolated struct Shake: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 9 * sin(animatableData * .pi * 4), y: 0))
    }
}

/// Lays children out in rows, wrapping like words in a paragraph.
nonisolated struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat = 8
    var alignment: HorizontalAlignment = .center

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = rows(for: subviews, width: proposal.width ?? .infinity)
        let width = rows.map(\.width).max() ?? 0
        let height = rows.reduce(0) { $0 + $1.height } + CGFloat(max(rows.count - 1, 0)) * lineSpacing
        return CGSize(width: proposal.width.map { min($0, max(width, 0)) } ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in rows(for: subviews, width: bounds.width) {
            var x = bounds.minX
            if alignment == .center { x += (bounds.width - row.width) / 2 }
            if alignment == .trailing { x += bounds.width - row.width }
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: y + (row.height - size.height) / 2), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + lineSpacing
        }
    }

    private struct Row {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func rows(for subviews: Subviews, width: CGFloat) -> [Row] {
        var rows: [Row] = []
        var current = Row()
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let needed = current.indices.isEmpty ? size.width : current.width + spacing + size.width
            if needed > width, !current.indices.isEmpty {
                rows.append(current)
                current = Row()
            }
            current.width = current.indices.isEmpty ? size.width : current.width + spacing + size.width
            current.height = max(current.height, size.height)
            current.indices.append(index)
        }
        if !current.indices.isEmpty { rows.append(current) }
        return rows
    }
}

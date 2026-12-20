import SwiftUI

/// What the hedgehog is doing.
enum MascotMood: Equatable {
    case idle, talking, cheering, thinking, encouraging, waving, sleeping
}

/// The mascot: a hedgehog drawn and animated entirely in SwiftUI.
/// It gives the instructions, celebrates and encourages. Tapping it repeats the instruction.
struct MascotView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var mood: MascotMood = .idle
    var size: CGFloat = 140

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
            let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
            HedgehogFigure(mood: mood, time: time)
                .frame(width: size, height: size)
        }
        .accessibilityHidden(true)
    }
}

private struct HedgehogFigure: View {
    let mood: MascotMood
    let time: Double

    private var bounce: CGFloat {
        switch mood {
        case .cheering: return -abs(sin(time * 7)) * 0.10
        case .talking: return sin(time * 6) * 0.012
        case .sleeping: return sin(time * 1.4) * 0.012
        default: return sin(time * 2) * 0.015
        }
    }

    private var tilt: Double {
        switch mood {
        case .thinking: return -8 + sin(time * 1.5) * 2
        case .encouraging: return sin(time * 2.5) * 5
        case .waving: return sin(time * 3) * 3
        case .cheering: return sin(time * 7) * 4
        default: return sin(time * 1.2) * 1.5
        }
    }

    /// Eyes close briefly every few seconds.
    private var eyeOpen: CGFloat {
        if mood == .sleeping { return 0.08 }
        if mood == .cheering { return 0.3 }
        let cycle = time.truncatingRemainder(dividingBy: 3.6)
        return cycle > 3.42 ? 0.1 : 1
    }

    private var mouthOpen: CGFloat {
        switch mood {
        case .talking: return 0.35 + abs(sin(time * 9)) * 0.55
        case .cheering: return 1
        case .sleeping: return 0.15
        case .thinking: return 0.1
        default: return 0.3
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let s = min(proxy.size.width, proxy.size.height)
            ZStack {
                // Shadow on the ground
                Ellipse().fill(.black.opacity(0.12))
                    .frame(width: s * 0.62 * (1 + bounce * 1.5), height: s * 0.09)
                    .offset(y: s * 0.43)

                Group {
                    // Spines
                    SpinesShape(spikes: 13, wobble: mood == .cheering ? sin(time * 14) * 0.02 : sin(time * 2) * 0.006)
                        .fill(LinearGradient(colors: [Color(hex: 0xD99A1E), Color(hex: 0xF26B1D), Color(hex: 0x9A3F0C)],
                                             startPoint: .top, endPoint: .bottom))
                        .frame(width: s * 0.94, height: s * 0.86)
                        .offset(y: -s * 0.04)
                    SpinesShape(spikes: 9, wobble: 0)
                        .fill(Color(hex: 0x8A3A0B).opacity(0.28))
                        .frame(width: s * 0.66, height: s * 0.58)
                        .offset(y: -s * 0.09)

                    // Feet
                    HStack(spacing: s * 0.2) {
                        Ellipse().fill(Color(hex: 0xC98A5E)).frame(width: s * 0.17, height: s * 0.1)
                        Ellipse().fill(Color(hex: 0xC98A5E)).frame(width: s * 0.17, height: s * 0.1)
                    }
                    .offset(y: s * 0.37)

                    // Body and face
                    Ellipse()
                        .fill(LinearGradient(colors: [Color(hex: 0xFFE9CF), Color(hex: 0xF5CFA4)], startPoint: .top, endPoint: .bottom))
                        .frame(width: s * 0.66, height: s * 0.6)
                        .offset(y: s * 0.1)
                    Ellipse().fill(Color(hex: 0xFFF6EA))
                        .frame(width: s * 0.4, height: s * 0.3)
                        .offset(y: s * 0.22)

                    // Ears
                    HStack(spacing: s * 0.36) {
                        Circle().fill(Color(hex: 0xE5B185)).frame(width: s * 0.13)
                        Circle().fill(Color(hex: 0xE5B185)).frame(width: s * 0.13)
                    }
                    .offset(y: -s * 0.15)

                    // Arms
                    arm(side: -1, s: s)
                    arm(side: 1, s: s)

                    // Cheeks
                    HStack(spacing: s * 0.3) {
                        Circle().fill(Color(hex: 0xFF9C8A).opacity(0.55)).frame(width: s * 0.1)
                        Circle().fill(Color(hex: 0xFF9C8A).opacity(0.55)).frame(width: s * 0.1)
                    }
                    .offset(y: s * 0.13)

                    // Eyes
                    HStack(spacing: s * 0.17) {
                        eye(s: s)
                        eye(s: s)
                    }
                    .offset(x: mood == .thinking ? s * 0.02 : 0, y: mood == .thinking ? -s * 0.005 : s * 0.03)

                    // Nose and mouth
                    Ellipse().fill(Color(hex: 0x3A2415)).frame(width: s * 0.085, height: s * 0.065).offset(y: s * 0.12)
                    MouthShape(open: mouthOpen, smile: mood == .encouraging ? 0.5 : 1)
                        .fill(Color(hex: 0x7A2E1A))
                        .frame(width: s * 0.16, height: s * 0.1)
                        .offset(y: s * 0.21)

                    if mood == .sleeping {
                        Text(verbatim: "z")
                            .font(.system(size: s * 0.16, weight: .heavy, design: .rounded))
                            .foregroundStyle(Color(hex: 0x7A4FD6).opacity(0.7))
                            .offset(x: s * 0.34 + sin(time) * 3, y: -s * 0.3 - CGFloat(time.truncatingRemainder(dividingBy: 2)) * s * 0.05)
                    }
                }
                .rotationEffect(.degrees(tilt), anchor: .bottom)
                .offset(y: s * bounce)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    private func eye(s: CGFloat) -> some View {
        ZStack {
            Capsule().fill(Color(hex: 0x2B1A10)).frame(width: s * 0.085, height: s * 0.105 * eyeOpen + s * 0.012)
            if eyeOpen > 0.6 {
                Circle().fill(.white).frame(width: s * 0.03).offset(x: s * 0.015, y: -s * 0.022)
            }
        }
        .frame(width: s * 0.09, height: s * 0.12)
    }

    private func arm(side: CGFloat, s: CGFloat) -> some View {
        let raised: Double
        switch mood {
        case .cheering: raised = 150 + sin(time * 14 + Double(side)) * 12
        case .waving: raised = side > 0 ? 130 + sin(time * 8) * 22 : 20
        case .thinking: raised = side > 0 ? 95 : 15
        case .talking: raised = 25 + sin(time * 5 + Double(side) * 2) * 10
        default: raised = 18 + sin(time * 2 + Double(side)) * 4
        }
        return Capsule()
            .fill(Color(hex: 0xE5B185))
            .frame(width: s * 0.1, height: s * 0.22)
            .rotationEffect(.degrees(-Double(side) * raised), anchor: .top)
            .offset(x: side * s * 0.27, y: s * 0.19)
    }
}

/// A round back covered in soft spikes.
private nonisolated struct SpinesShape: Shape {
    var spikes: Int
    var wobble: Double

    var animatableData: Double {
        get { wobble }
        set { wobble = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY + rect.height * 0.08)
        let radiusX = rect.width / 2, radiusY = rect.height / 2
        let start = Double.pi * 0.97, end = Double.pi * 2.03
        let count = spikes * 2
        for index in 0 ... count {
            let t = Double(index) / Double(count)
            let angle = start + (end - start) * t
            let isTip = index.isMultiple(of: 2) == false
            let scale = isTip ? 1.0 + wobble * (index.isMultiple(of: 4) ? 1 : -1) : 0.8
            let point = CGPoint(x: center.x + cos(angle) * radiusX * scale, y: center.y + sin(angle) * radiusY * scale)
            if index == 0 {
                path.move(to: point)
            } else if isTip {
                path.addLine(to: point)
            } else {
                let previousAngle = start + (end - start) * (t - 0.5 / Double(count))
                let control = CGPoint(x: center.x + cos(previousAngle) * radiusX * 0.84,
                                      y: center.y + sin(previousAngle) * radiusY * 0.84)
                path.addQuadCurve(to: point, control: control)
            }
        }
        path.addQuadCurve(to: CGPoint(x: center.x - radiusX * 0.8, y: center.y),
                          control: CGPoint(x: center.x, y: center.y + radiusY * 0.9))
        path.closeSubpath()
        return path
    }
}

private nonisolated struct MouthShape: Shape {
    var open: CGFloat
    var smile: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(open, smile) }
        set {
            open = newValue.first
            smile = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let top = rect.minY + rect.height * 0.15
        path.move(to: CGPoint(x: rect.minX, y: top))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: top),
                          control: CGPoint(x: rect.midX, y: top + rect.height * 0.25 * smile))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: top),
                          control: CGPoint(x: rect.midX, y: top + rect.height * (0.4 + 1.4 * open) * smile))
        path.closeSubpath()
        return path
    }
}

/// The mascot with what it is saying next to it.
struct MascotBubble: View {
    @Environment(\.theme) private var theme
    @Environment(\.roomy) private var roomy
    let text: String
    var mood: MascotMood = .talking
    var mascotSize: CGFloat = 96
    var onTap: (() -> Void)?

    var body: some View {
        HStack(alignment: .center, spacing: 6) {
            Button {
                onTap?()
            } label: {
                MascotView(mood: mood, size: mascotSize)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(text))
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("mascot")

            Text(text)
                .font(theme.reading(roomy ? 29 : 21, bold: true))
                .tracking(theme.tracking(roomy ? 29 : 21))
                .foregroundStyle(theme.ink)
                .lineLimit(3)
                .minimumScaleFactor(0.6)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(theme.surface, in: BubbleShape())
                .overlay(BubbleShape().stroke(theme.outline, lineWidth: 1.5))
                .accessibilityIdentifier("prompt")
                .id(text)
                .transition(.scale(scale: 0.85, anchor: .leading).combined(with: .opacity))
        }
    }
}

private nonisolated struct BubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path(roundedRect: rect, cornerRadius: 20, style: .continuous)
        path.move(to: CGPoint(x: rect.minX + 2, y: rect.midY - 9))
        path.addLine(to: CGPoint(x: rect.minX - 11, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX + 2, y: rect.midY + 9))
        path.closeSubpath()
        return path
    }
}

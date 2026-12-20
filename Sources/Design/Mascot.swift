import SwiftUI

/// What the lynx is doing.
enum MascotMood: Equatable {
    case idle, talking, cheering, thinking, encouraging, waving, sleeping
}

/// The mascot: an Iberian lynx cub drawn and animated entirely in SwiftUI.
/// It gives the instructions, celebrates and encourages. Tapping it repeats the instruction.
struct MascotView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var mood: MascotMood = .idle
    var size: CGFloat = 140

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
            let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
            LynxFigure(mood: mood, time: time)
                .frame(width: size, height: size)
        }
        .accessibilityHidden(true)
    }
}

private struct LynxFigure: View {
    let mood: MascotMood
    let time: Double

    private let fur = Color(hex: 0xD9A05B)
    private let furDeep = Color(hex: 0xB67A3A)
    private let cream = Color(hex: 0xFFF1DC)
    private let dark = Color(hex: 0x4A2E1B)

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

    /// The ears twitch when the lynx is happy or listening.
    private var earTwitch: Double {
        mood == .cheering ? sin(time * 14) * 5 : sin(time * 1.7) * 2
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
                    // Short tail with a dark tip
                    ZStack(alignment: .top) {
                        Capsule().fill(fur).frame(width: s * 0.13, height: s * 0.26)
                        Capsule().fill(dark).frame(width: s * 0.13, height: s * 0.1)
                    }
                    .rotationEffect(.degrees(28 + sin(time * (mood == .cheering ? 9 : 2.2)) * 9), anchor: .bottom)
                    .offset(x: s * 0.27, y: s * 0.22)

                    // Feet
                    HStack(spacing: s * 0.16) {
                        Ellipse().fill(cream).frame(width: s * 0.18, height: s * 0.1)
                        Ellipse().fill(cream).frame(width: s * 0.18, height: s * 0.1)
                    }
                    .offset(y: s * 0.38)

                    // Body and chest
                    Ellipse()
                        .fill(LinearGradient(colors: [fur, furDeep], startPoint: .top, endPoint: .bottom))
                        .frame(width: s * 0.5, height: s * 0.44)
                        .offset(y: s * 0.2)
                    Ellipse().fill(cream)
                        .frame(width: s * 0.28, height: s * 0.3)
                        .offset(y: s * 0.24)

                    // Arms
                    arm(side: -1, s: s)
                    arm(side: 1, s: s)

                    head(s: s)
                        .offset(y: -s * 0.1)

                    if mood == .sleeping {
                        Text(verbatim: "z")
                            .font(.system(size: s * 0.16, weight: .heavy, design: .rounded))
                            .foregroundStyle(Color(hex: 0x7A4FD6).opacity(0.7))
                            .offset(x: s * 0.36 + sin(time) * 3, y: -s * 0.3 - CGFloat(time.truncatingRemainder(dividingBy: 2)) * s * 0.05)
                    }
                }
                .rotationEffect(.degrees(tilt), anchor: .bottom)
                .offset(y: s * bounce)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    private func head(s: CGFloat) -> some View {
        ZStack {
            // Ears with dark tufts
            ear(side: -1, s: s)
            ear(side: 1, s: s)

            // Cheek ruffs
            RuffShape().fill(cream).frame(width: s * 0.84, height: s * 0.42).offset(y: s * 0.1)

            // Face
            Ellipse()
                .fill(LinearGradient(colors: [Color(hex: 0xE5B06B), fur], startPoint: .top, endPoint: .bottom))
                .frame(width: s * 0.66, height: s * 0.56)
            // Forehead spots
            ForEach(0 ..< 5, id: \.self) { index in
                Capsule().fill(dark.opacity(0.75))
                    .frame(width: s * 0.022, height: s * 0.055)
                    .offset(x: CGFloat(index - 2) * s * 0.07, y: -s * 0.2 + abs(CGFloat(index - 2)) * s * 0.018)
            }
            // Muzzle
            Ellipse().fill(cream).frame(width: s * 0.36, height: s * 0.25).offset(y: s * 0.13)

            // Cheeks
            HStack(spacing: s * 0.36) {
                Circle().fill(Color(hex: 0xFF9C8A).opacity(0.45)).frame(width: s * 0.09)
                Circle().fill(Color(hex: 0xFF9C8A).opacity(0.45)).frame(width: s * 0.09)
            }
            .offset(y: s * 0.1)

            // Whiskers
            ForEach([-1.0, 1.0], id: \.self) { side in
                ForEach(0 ..< 2, id: \.self) { row in
                    Capsule().fill(.white.opacity(0.9))
                        .frame(width: s * 0.16, height: s * 0.008)
                        .rotationEffect(.degrees(side * Double(row == 0 ? -8 : 8)))
                        .offset(x: side * s * 0.27, y: s * 0.12 + CGFloat(row) * s * 0.035)
                }
            }

            // Eyes
            HStack(spacing: s * 0.14) {
                eye(s: s)
                eye(s: s)
            }
            .offset(x: mood == .thinking ? s * 0.02 : 0, y: mood == .thinking ? -s * 0.035 : -s * 0.01)

            // Nose and mouth
            NoseShape().fill(Color(hex: 0xD9737A)).frame(width: s * 0.085, height: s * 0.06).offset(y: s * 0.09)
            MouthShape(open: mouthOpen, smile: mood == .encouraging ? 0.5 : 1)
                .fill(Color(hex: 0x7A2E1A))
                .frame(width: s * 0.15, height: s * 0.09)
                .offset(y: s * 0.175)
        }
    }

    private func ear(side: CGFloat, s: CGFloat) -> some View {
        ZStack {
            EarShape().fill(dark).frame(width: s * 0.1, height: s * 0.16).offset(y: -s * 0.15)
            EarShape().fill(furDeep).frame(width: s * 0.25, height: s * 0.3)
            EarShape().fill(Color(hex: 0xF7C9B8)).frame(width: s * 0.14, height: s * 0.19).offset(y: s * 0.035)
        }
        .rotationEffect(.degrees(Double(side) * (20 + earTwitch)), anchor: .bottom)
        .offset(x: side * s * 0.24, y: -s * 0.27)
    }

    private func eye(s: CGFloat) -> some View {
        ZStack {
            Ellipse().fill(.white).frame(width: s * 0.15, height: s * 0.17 * eyeOpen + s * 0.012)
            Ellipse().fill(Color(hex: 0xC78A1E)).frame(width: s * 0.12, height: s * 0.14 * eyeOpen + s * 0.012)
            Capsule().fill(Color(hex: 0x2B1A10)).frame(width: s * 0.075, height: s * 0.105 * eyeOpen + s * 0.012)
            if eyeOpen > 0.6 {
                Circle().fill(.white).frame(width: s * 0.032).offset(x: s * 0.018, y: -s * 0.03)
            }
        }
        .frame(width: s * 0.15, height: s * 0.18)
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
        return ZStack(alignment: .bottom) {
            Capsule().fill(fur).frame(width: s * 0.11, height: s * 0.23)
            Circle().fill(cream).frame(width: s * 0.11)
        }
        .rotationEffect(.degrees(-Double(side) * raised), anchor: .top)
        .offset(x: side * s * 0.23, y: s * 0.2)
    }
}

/// A pointed ear with rounded sides.
private nonisolated struct EarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY), control: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.midY * 0.9))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.midY * 0.9))
        path.closeSubpath()
        return path
    }
}

/// The tufts of fur on each side of a lynx's face.
private nonisolated struct RuffShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let points: [(CGFloat, CGFloat)] = [(0.2, 0.05), (0, 0.3), (0.1, 0.42), (0.02, 0.72), (0.16, 0.74), (0.2, 1),
                                            (0.8, 1), (0.84, 0.74), (0.98, 0.72), (0.9, 0.42), (1, 0.3), (0.8, 0.05)]
        for (index, point) in points.enumerated() {
            let target = CGPoint(x: rect.minX + rect.width * point.0, y: rect.minY + rect.height * point.1)
            if index == 0 { path.move(to: target) } else { path.addLine(to: target) }
        }
        path.closeSubpath()
        return path
    }
}

/// A small heart-shaped nose.
private nonisolated struct NoseShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.2))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.2), control: CGPoint(x: rect.midX, y: rect.minY - rect.height * 0.2))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY * 0.9))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.2), control: CGPoint(x: rect.minX, y: rect.maxY * 0.9))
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

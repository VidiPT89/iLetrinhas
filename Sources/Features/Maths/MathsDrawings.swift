import LearningCore
import SwiftUI

/// A group of things to count, laid out in tidy rows of five so they are easy to count.
struct ObjectsGrid: View {
    let emoji: String
    let count: Int
    var maxSize: CGFloat = 54
    var crossedOut = 0

    var body: some View {
        GeometryReader { proxy in
            let columns = count <= 5 ? max(count, 1) : 5
            let rows = Int(ceil(Double(max(count, 1)) / Double(columns)))
            let side = min(maxSize, proxy.size.width / CGFloat(columns), proxy.size.height / CGFloat(rows))
            VStack(spacing: 0) {
                ForEach(0 ..< rows, id: \.self) { row in
                    HStack(spacing: 0) {
                        ForEach(0 ..< columns, id: \.self) { column in
                            let index = row * columns + column
                            if index < count {
                                Text(emoji)
                                    .font(.system(size: side * 0.74))
                                    .frame(width: side, height: side)
                                    .opacity(index >= count - crossedOut ? 0.28 : 1)
                                    .overlay {
                                        if index >= count - crossedOut {
                                            Image(systemName: "xmark").font(.system(size: side * 0.5, weight: .black))
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    .popIn(delay: Double(index) * 0.03)
                            } else {
                                Color.clear.frame(width: side, height: side)
                            }
                        }
                    }
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .accessibilityElement()
        .accessibilityLabel(Text(verbatim: "\(count - crossedOut) \(emoji)"))
    }
}

/// An analogue clock with a short hour hand and a long minute hand.
struct ClockFace: View {
    @Environment(\.theme) private var theme
    let hour: Int
    let minute: Int

    var body: some View {
        Canvas { context, size in
            let side = min(size.width, size.height)
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = side / 2 - 3
            let face = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
            context.fill(face, with: .color(theme.surface))
            context.stroke(face, with: .color(theme.world("maths").main), lineWidth: side * 0.05)
            for tick in 0 ..< 60 {
                let angle = Double(tick) / 60 * 2 * .pi - .pi / 2
                let isHour = tick.isMultiple(of: 5)
                let inner = radius * (isHour ? 0.84 : 0.9)
                var line = Path()
                line.move(to: CGPoint(x: center.x + cos(angle) * inner, y: center.y + sin(angle) * inner))
                line.addLine(to: CGPoint(x: center.x + cos(angle) * radius * 0.94, y: center.y + sin(angle) * radius * 0.94))
                context.stroke(line, with: .color(theme.ink.opacity(isHour ? 0.8 : 0.3)), lineWidth: isHour ? 2 : 1)
            }
            for number in 1 ... 12 {
                let angle = Double(number) / 12 * 2 * .pi - .pi / 2
                let text = context.resolve(Text(verbatim: "\(number)").font(theme.ui(side * 0.115, .heavy)).foregroundStyle(theme.ink))
                context.draw(text, at: CGPoint(x: center.x + cos(angle) * radius * 0.69, y: center.y + sin(angle) * radius * 0.69))
            }
            func hand(angle: Double, length: CGFloat, width: CGFloat, color: Color) {
                var path = Path()
                path.move(to: center)
                path.addLine(to: CGPoint(x: center.x + cos(angle) * length, y: center.y + sin(angle) * length))
                context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
            }
            let minuteAngle = Double(minute) / 60 * 2 * .pi - .pi / 2
            let hourAngle = (Double(hour % 12) + Double(minute) / 60) / 12 * 2 * .pi - .pi / 2
            hand(angle: hourAngle, length: radius * 0.46, width: side * 0.06, color: theme.ink)
            hand(angle: minuteAngle, length: radius * 0.74, width: side * 0.038, color: theme.brand)
            let hub = CGRect(x: center.x - side * 0.04, y: center.y - side * 0.04, width: side * 0.08, height: side * 0.08)
            context.fill(Path(ellipseIn: hub), with: .color(theme.ink))
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel(Text(verbatim: PortugueseNumbers.digitalTime(hour: hour, minute: minute)))
    }
}

/// A euro coin or note, drawn in a simplified style: copper, gold, two metals, and coloured notes.
struct MoneyPiece: View {
    @Environment(\.theme) private var theme
    let cents: Int
    var scale: CGFloat = 1

    private var label: String { cents >= 100 ? "\(cents / 100)" : "\(cents)" }
    private var unit: String { cents >= 100 ? "€" : "c" }

    var body: some View {
        Group {
            if cents >= 500 {
                note
            } else {
                coin
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text(verbatim: PortugueseNumbers.money(cents: cents)))
    }

    private var coin: some View {
        let diameter: CGFloat = (cents >= 100 ? 62 : (cents >= 10 ? 54 : 46)) * scale
        let copper = [Color(hex: 0xD98B5F), Color(hex: 0xA85A32)]
        let gold = [Color(hex: 0xF2D272), Color(hex: 0xC99A2A)]
        let silver = [Color(hex: 0xECECEC), Color(hex: 0xA9ADB3)]
        let outer = cents >= 100 ? (cents == 100 ? gold : silver) : (cents >= 10 ? gold : copper)
        let inner = cents == 100 ? silver : gold
        return ZStack {
            Circle().fill(LinearGradient(colors: outer, startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle().strokeBorder(.black.opacity(0.18), lineWidth: 1.5)
            if cents >= 100 {
                Circle().fill(LinearGradient(colors: inner, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .padding(diameter * 0.16)
            }
            HStack(alignment: .firstTextBaseline, spacing: 1) {
                Text(verbatim: label).font(.system(size: diameter * 0.42, weight: .heavy, design: .rounded))
                Text(verbatim: unit).font(.system(size: diameter * 0.24, weight: .heavy, design: .rounded))
            }
            .foregroundStyle(Color(hex: 0x3A2A12))
        }
        .frame(width: diameter, height: diameter)
        .shadow(color: .black.opacity(0.2), radius: 2, y: 2)
    }

    private var note: some View {
        let colors: [Color]
        switch cents {
        case 500: colors = [Color(hex: 0xC9CFD4), Color(hex: 0x8F9AA3)]
        case 1000: colors = [Color(hex: 0xF2A6A0), Color(hex: 0xC9544B)]
        default: colors = [Color(hex: 0x9CC3EE), Color(hex: 0x3F78BF)]
        }
        return ZStack {
            RoundedRectangle(cornerRadius: 8 * scale, style: .continuous)
                .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            RoundedRectangle(cornerRadius: 8 * scale, style: .continuous).strokeBorder(.black.opacity(0.18), lineWidth: 1.5)
            Text(verbatim: "\(cents / 100) €").font(.system(size: 24 * scale, weight: .heavy, design: .rounded))
                .foregroundStyle(Color(hex: 0x1E2A36))
        }
        .frame(width: 104 * scale, height: 58 * scale)
        .shadow(color: .black.opacity(0.2), radius: 2, y: 2)
    }
}

/// Base ten blocks: a bar for each ten and a cube for each unit.
struct Base10View: View {
    @Environment(\.theme) private var theme
    let tens: Int
    let units: Int

    var body: some View {
        GeometryReader { proxy in
            let cube = min(proxy.size.height / 10.6, proxy.size.width / CGFloat(tens + 3) / 1.35, 26)
            HStack(alignment: .bottom, spacing: cube * 0.9) {
                HStack(alignment: .bottom, spacing: cube * 0.3) {
                    ForEach(0 ..< tens, id: \.self) { index in
                        VStack(spacing: 1) {
                            ForEach(0 ..< 10, id: \.self) { _ in block(cube, color: theme.world("maths").main) }
                        }
                        .popIn(delay: Double(index) * 0.05)
                    }
                }
                VStack(spacing: cube * 0.14) {
                    ForEach(0 ..< max(units, 0), id: \.self) { index in
                        block(cube, color: theme.brand).popIn(delay: Double(tens + index) * 0.05)
                    }
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .accessibilityElement()
        .accessibilityLabel(Text(verbatim: "\(tens) × 10 + \(units)"))
    }

    private func block(_ side: CGFloat, color: Color) -> some View {
        RoundedRectangle(cornerRadius: side * 0.18, style: .continuous)
            .fill(color)
            .overlay(RoundedRectangle(cornerRadius: side * 0.18, style: .continuous).strokeBorder(.white.opacity(0.55), lineWidth: 1))
            .frame(width: side, height: side)
    }
}

/// A number line with a hop from the start to the result.
struct NumberLineView: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let max: Int
    let start: Int
    let jump: Int
    @State private var shown = false

    var body: some View {
        Canvas { context, size in
            let inset: CGFloat = 18
            let step = (size.width - inset * 2) / CGFloat(Swift.max(max, 1))
            let y = size.height * 0.62
            var line = Path()
            line.move(to: CGPoint(x: inset, y: y))
            line.addLine(to: CGPoint(x: size.width - inset, y: y))
            context.stroke(line, with: .color(theme.ink.opacity(0.7)), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            for value in 0 ... max {
                let x = inset + CGFloat(value) * step
                var tick = Path()
                tick.move(to: CGPoint(x: x, y: y - 7))
                tick.addLine(to: CGPoint(x: x, y: y + 7))
                context.stroke(tick, with: .color(theme.ink.opacity(0.7)), lineWidth: 2)
                if max <= 10 || value.isMultiple(of: 2) || value == start {
                    let text = context.resolve(Text(verbatim: "\(value)")
                        .font(theme.ui(max <= 10 ? 17 : 13, value == start ? .heavy : .semibold))
                        .foregroundStyle(value == start ? theme.brandDeep : theme.inkSoft))
                    context.draw(text, at: CGPoint(x: x, y: y + 22))
                }
            }
            let hops = abs(jump)
            let direction: CGFloat = jump >= 0 ? 1 : -1
            let visible = shown ? hops : 0
            for hop in 0 ..< visible {
                let from = inset + (CGFloat(start) + CGFloat(hop) * direction) * step
                let to = from + direction * step
                var arc = Path()
                arc.move(to: CGPoint(x: from, y: y - 9))
                arc.addQuadCurve(to: CGPoint(x: to, y: y - 9), control: CGPoint(x: (from + to) / 2, y: y - 9 - min(step * 1.1, 34)))
                context.stroke(arc, with: .color(theme.brand), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            }
            let dot = CGRect(x: inset + CGFloat(start) * step - 7, y: y - 7, width: 14, height: 14)
            context.fill(Path(ellipseIn: dot), with: .color(theme.brandDeep))
        }
        .frame(height: 96)
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.5).delay(0.3)) { shown = true }
        }
        .accessibilityElement()
        .accessibilityLabel(Text(verbatim: "\(start) \(jump >= 0 ? "+" : "−") \(abs(jump))"))
    }
}

/// A flat geometric figure.
struct ShapeFigure: View {
    let kind: ShapeKind
    var color: Color

    var body: some View {
        ShapeOutline(kind: kind)
            .fill(color.gradient)
            .overlay(ShapeOutline(kind: kind).stroke(.black.opacity(0.15), lineWidth: 2))
            .aspectRatio(kind == .rectangle ? 1.6 : 1, contentMode: .fit)
            .accessibilityHidden(true)
    }
}

private nonisolated struct ShapeOutline: Shape {
    let kind: ShapeKind

    func path(in rect: CGRect) -> Path {
        switch kind {
        case .circle: return Path(ellipseIn: rect)
        case .square, .rectangle: return Path(rect)
        case .triangle: return polygon(3, in: rect)
        case .pentagon: return polygon(5, in: rect)
        case .hexagon: return polygon(6, in: rect)
        }
    }

    private func polygon(_ sides: Int, in rect: CGRect) -> Path {
        var path = Path()
        let radius = min(rect.width, rect.height) / 2
        let center = CGPoint(x: rect.midX, y: rect.midY + (sides == 3 ? radius * 0.14 : 0))
        for index in 0 ..< sides {
            let angle = Double(index) / Double(sides) * 2 * .pi - .pi / 2
            let point = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
            if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}

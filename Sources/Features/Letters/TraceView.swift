import LearningCore
import SwiftUI

/// Draws a letter or a number with the finger, stroke by stroke, in the right order and direction.
struct TraceView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let character: String
    let context: AnswerContext

    @State private var tracker: TraceTracker?
    @State private var width: Double = 60
    @State private var dragging = false
    @State private var demoStart: Date?
    @State private var missed = 0

    /// Seconds the moving dot takes to show each stroke.
    private static let demoPerStroke = 0.9

    var body: some View {
        GeometryReader { proxy in
            let frame = TraceFrame(size: proxy.size, glyphWidth: width)
            TimelineView(.animation(paused: demoStart == nil)) { timeline in
                Canvas { canvas, _ in
                    draw(in: &canvas, frame: frame, now: timeline.date)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in touch(frame.glyphPoint(value.location)) }
                    .onEnded { _ in
                        dragging = false
                        tracker?.touchEnded()
                    }
            )
            .allowsHitTesting(!context.locked)
        }
        .background(theme.surface, in: RoundedRectangle(cornerRadius: theme.corner, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: theme.corner, style: .continuous).strokeBorder(theme.outline, lineWidth: 1.5))
        .overlay(alignment: .topTrailing) {
            RoundIconButton(icon: "eye.fill", label: "Ver como se faz", size: 48, tint: context.palette.main) { showDemo() }
                .padding(10)
                .accessibilityIdentifier("traceDemo")
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(character))
        .accessibilityIdentifier("traceArea")
        .onAppear {
            reset()
            showDemo()
        }
        .onChange(of: context.attempt) { _, _ in
            reset()
            showDemo()
        }
    }

    private func reset() {
        let glyph = TraceGlyph.make(character, library: app.library, style: app.settings.letterStyle)
        width = glyph.width
        tracker = TraceTracker(glyph: glyph)
        dragging = false
    }

    private func showDemo() {
        guard !reduceMotion, let tracker else { return }
        demoStart = Date()
        let length = Double(tracker.strokes.count) * Self.demoPerStroke + 0.3
        Task {
            try? await Task.sleep(for: .seconds(length))
            if let start = demoStart, Date().timeIntervalSince(start) >= length - 0.05 { demoStart = nil }
        }
    }

    private func touch(_ point: TracePoint) {
        guard var current = tracker, !current.isComplete else { return }
        demoStart = nil
        let event = dragging ? current.touchMoved(to: point) : current.touchBegan(at: point)
        dragging = true
        tracker = current
        switch event {
        case .strokeCompleted:
            app.effects.play(.snap)
            app.haptics.tick()
            dragging = false
        case .glyphCompleted:
            app.haptics.tick()
            context.submit(.traced(accurate: current.isAccurate))
        case .wrongStart:
            missed += 1
            app.haptics.nudge()
        case .progressed, .ignored:
            break
        }
    }

    // MARK: Drawing

    private func draw(in canvas: inout GraphicsContext, frame: TraceFrame, now: Date) {
        let metrics = app.library.metrics(style: app.settings.letterStyle)
        let lines: [(Double, Color, [CGFloat])] = [
            (metrics.ascender, theme.outline, [4, 6]),
            (metrics.xHeight, context.palette.main.opacity(0.45), [8, 7]),
            (metrics.baseline, context.palette.main.opacity(0.8), []),
            (metrics.descender, theme.outline, [4, 6]),
        ]
        for (y, color, dash) in lines {
            var line = Path()
            line.move(to: CGPoint(x: 10, y: frame.viewPoint(TracePoint(x: 0, y: y)).y))
            line.addLine(to: CGPoint(x: frame.size.width - 10, y: frame.viewPoint(TracePoint(x: 0, y: y)).y))
            canvas.stroke(line, with: .color(color), style: StrokeStyle(lineWidth: 2, dash: dash))
        }
        guard let tracker else { return }
        let pen = StrokeStyle(lineWidth: 9 * frame.scale, lineCap: .round, lineJoin: .round)
        let finished = tracker.isComplete || context.solved
        let ink = finished ? theme.success : context.palette.main

        for (index, stroke) in tracker.strokes.enumerated() {
            let done = finished || index < tracker.strokeIndex
            let path = frame.path(stroke.points, dot: stroke.isDot)
            canvas.stroke(path, with: .color(done ? ink : theme.outline.opacity(0.9)), style: pen)
            if !done, index == tracker.strokeIndex, tracker.reached > 0 {
                let part = Array(stroke.points.prefix(tracker.reached + 1))
                canvas.stroke(frame.path(part, dot: false), with: .color(ink), style: pen)
            }
        }

        if let demoStart {
            let elapsed = now.timeIntervalSince(demoStart)
            let index = Int(elapsed / Self.demoPerStroke)
            if tracker.strokes.indices.contains(index) {
                let stroke = tracker.strokes[index]
                let share = min(1, (elapsed - Double(index) * Self.demoPerStroke) / (Self.demoPerStroke * 0.85))
                let position = Int(Double(stroke.points.count - 1) * share)
                let shown = Array(stroke.points.prefix(position + 1))
                canvas.stroke(frame.path(shown, dot: stroke.isDot), with: .color(theme.amber.opacity(0.85)), style: pen)
                let centre = frame.viewPoint(stroke.points[position])
                let radius = 8 * frame.scale
                canvas.fill(Path(ellipseIn: CGRect(x: centre.x - radius, y: centre.y - radius, width: radius * 2, height: radius * 2)),
                            with: .color(theme.brandDeep))
            }
        } else if !finished, let stroke = tracker.currentStroke, let first = stroke.points.first {
            // Where the next stroke starts, and which way it goes.
            let start = frame.viewPoint(stroke.points[min(tracker.reached, stroke.points.count - 1)])
            let radius = 7.5 * frame.scale
            canvas.fill(Path(ellipseIn: CGRect(x: start.x - radius, y: start.y - radius, width: radius * 2, height: radius * 2)),
                        with: .color(theme.brandDeep))
            if tracker.reached == 0 {
                let number = canvas.resolve(Text(verbatim: "\(tracker.strokeIndex + 1)")
                    .font(.system(size: radius * 1.25, weight: .heavy, design: .rounded)).foregroundStyle(.white))
                canvas.draw(number, at: start)
                let ahead = stroke.points[min(stroke.points.count - 1, 9)]
                if ahead.distance(to: first) > 4 {
                    let target = frame.viewPoint(ahead)
                    let angle = atan2(target.y - start.y, target.x - start.x)
                    var arrow = Path()
                    let tip = CGPoint(x: start.x + cos(angle) * radius * 2.5, y: start.y + sin(angle) * radius * 2.5)
                    arrow.move(to: tip)
                    arrow.addLine(to: CGPoint(x: tip.x + cos(angle + 2.5) * radius, y: tip.y + sin(angle + 2.5) * radius))
                    arrow.addLine(to: CGPoint(x: tip.x + cos(angle - 2.5) * radius, y: tip.y + sin(angle - 2.5) * radius))
                    arrow.closeSubpath()
                    canvas.fill(arrow, with: .color(theme.brandDeep))
                }
            }
        }
    }
}

/// Maps between the 100-unit box the glyphs are drawn in and the view.
struct TraceFrame {
    let size: CGSize
    let scale: CGFloat
    let origin: CGPoint

    init(size: CGSize, glyphWidth: Double) {
        self.size = size
        let boxHeight: CGFloat = 96
        scale = max(0.1, min((size.width - 24) / CGFloat(max(glyphWidth, 40)), (size.height - 16) / boxHeight))
        origin = CGPoint(x: (size.width - CGFloat(glyphWidth) * scale) / 2, y: (size.height - boxHeight * scale) / 2 - 7 * scale)
    }

    func viewPoint(_ point: TracePoint) -> CGPoint {
        CGPoint(x: origin.x + CGFloat(point.x) * scale, y: origin.y + CGFloat(point.y) * scale)
    }

    func glyphPoint(_ point: CGPoint) -> TracePoint {
        TracePoint(x: Double((point.x - origin.x) / scale), y: Double((point.y - origin.y) / scale))
    }

    func path(_ points: [TracePoint], dot: Bool) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: viewPoint(first))
        if dot || points.count == 1 {
            path.addLine(to: viewPoint(TracePoint(x: first.x + 0.01, y: first.y)))
        } else {
            for point in points.dropFirst() { path.addLine(to: viewPoint(point)) }
        }
        return path
    }
}

/// Builds what is traced: one glyph, or several side by side for a number such as 12.
enum TraceGlyph {
    static func make(_ text: String, library: ContentLibrary, style: LetterStyle) -> Glyph {
        let parts = text.map { library.glyph(String($0), style: style) }.compactMap { $0 }
        guard parts.count != 1 else { return parts[0] }
        var strokes: [String] = []
        var offset = 0.0
        for glyph in parts {
            for text in glyph.strokes {
                guard let path = StrokePath(text) else { continue }
                let points = path.flattened()
                let moved = points.enumerated().map { index, point in
                    "\(index == 0 ? "M" : "L") \(point.x + offset) \(point.y)"
                }
                strokes.append(moved.joined(separator: " "))
            }
            offset += glyph.width
        }
        return Glyph(width: max(offset, 40), strokes: strokes)
    }
}

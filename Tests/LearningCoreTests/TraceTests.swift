import Foundation
import LearningCore
import Testing

@Suite struct TraceTests {
    let library = Fixtures.library

    @Test func strokePathParsesLinesAndCurves() throws {
        let path = try #require(StrokePath("M 10 10 L 10 40 C 10 60 30 60 30 40 Q 40 20 50 40"))
        #expect(path.start == TracePoint(x: 10, y: 10))
        #expect(path.segments.count == 3)
        let points = path.flattened(spacing: 2)
        #expect(points.first == path.start)
        #expect(abs(points.last!.x - 50) < 0.5)
        for (a, b) in zip(points, points.dropFirst().dropLast()) { #expect(a.distance(to: b) < 2.6) }
        #expect(StrokePath("L 1 2") == nil)
        #expect(StrokePath("M 1 2 L 3") == nil)
        #expect(StrokePath("M 1 2 Z") == nil)
    }

    /// The model strokes themselves, as a careful finger would draw them.
    private func perfectStrokes(_ glyph: Glyph, jitter: Double = 0) -> [[TracePoint]] {
        glyph.strokes.compactMap { StrokePath($0)?.flattened() }.map { stroke in
            stroke.enumerated().map { index, point in
                TracePoint(x: point.x + (index.isMultiple(of: 2) ? jitter : -jitter), y: point.y + jitter)
            }
        }
    }

    @Test(arguments: LetterStyle.allCases) func everyGlyphCanBeTraced(style: LetterStyle) throws {
        let set = try #require(library.glyphSets[style])
        for (character, glyph) in set.glyphs.sorted(by: { $0.key < $1.key }) {
            let exact = TraceTracker.validate(userStrokes: perfectStrokes(glyph), glyph: glyph)
            #expect(exact.completed, "\(style.rawValue) \(character) cannot be completed by following it exactly")
            let wobbly = TraceTracker.validate(userStrokes: perfectStrokes(glyph, jitter: 4), glyph: glyph)
            #expect(wobbly.completed, "\(style.rawValue) \(character) rejects a wobbly but honest trace")
        }
    }

    @Test func aScribbleDoesNotCount() throws {
        let glyph = try #require(library.glyph("a", style: .print))
        let scribble = [(0 ..< 60).map { TracePoint(x: Double($0 % 7) * 9, y: 10 + Double($0 % 5) * 3) }]
        #expect(!TraceTracker.validate(userStrokes: scribble, glyph: glyph).completed)
    }

    @Test func theWrongDirectionDoesNotCount() throws {
        let glyph = try #require(library.glyph("l", style: .print))
        let backwards = perfectStrokes(glyph).map { Array($0.reversed()) }
        #expect(!TraceTracker.validate(userStrokes: backwards, glyph: glyph).completed)
    }

    @Test func strokesMustComeInOrder() throws {
        let glyph = try #require(library.glyph("t", style: .print))
        #expect(glyph.strokes.count == 2)
        let swapped = Array(perfectStrokes(glyph).reversed())
        var tracker = TraceTracker(glyph: glyph)
        #expect(tracker.touchBegan(at: swapped[0][0]) == .wrongStart)
        #expect(tracker.wrongStarts == 1)
    }

    @Test func liftingTheFingerMidStrokeIsAllowed() throws {
        let glyph = try #require(library.glyph("s", style: .print))
        let stroke = perfectStrokes(glyph)[0]
        let half = stroke.count / 2
        let result = TraceTracker.validate(userStrokes: [Array(stroke[..<half]), Array(stroke[(half - 2)...])], glyph: glyph)
        #expect(result.completed)
    }

    @Test func dotsAreTapped() throws {
        let glyph = try #require(library.glyph("i", style: .print))
        var tracker = TraceTracker(glyph: glyph)
        for stroke in perfectStrokes(glyph).dropLast() {
            _ = tracker.touchBegan(at: stroke[0])
            for point in stroke.dropFirst() { _ = tracker.touchMoved(to: point) }
            tracker.touchEnded()
        }
        #expect(tracker.currentStroke?.isDot == true)
        let dot = try #require(tracker.currentStroke?.points.first)
        #expect(tracker.touchBegan(at: TracePoint(x: dot.x + 3, y: dot.y - 2)) == .glyphCompleted)
    }

    @Test func accuracyTellsCarefulFromSloppy() throws {
        let glyph = try #require(library.glyph("o", style: .print))
        var tracker = TraceTracker(glyph: glyph)
        let stroke = perfectStrokes(glyph)[0]
        _ = tracker.touchBegan(at: stroke[0])
        for point in stroke.dropFirst() { _ = tracker.touchMoved(to: point) }
        #expect(tracker.isComplete)
        #expect(tracker.isAccurate)
        #expect(tracker.accuracy > 0.95)
    }
}

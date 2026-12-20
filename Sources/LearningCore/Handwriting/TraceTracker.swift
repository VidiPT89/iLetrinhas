import Foundation

/// Follows a finger along the strokes of a letter, in order and in the right direction.
/// It is forgiving: the finger only has to stay within a margin of the path, not on it.
public struct TraceTracker: Sendable {
    public enum Event: Sendable, Equatable {
        /// The finger is not on the current stroke; nothing happened.
        case ignored
        /// The touch started far from where the stroke begins.
        case wrongStart
        case progressed
        case strokeCompleted
        case glyphCompleted
    }

    public struct Stroke: Sendable {
        public let points: [TracePoint]
        public let isDot: Bool
    }

    public let strokes: [Stroke]
    /// How far from the path the finger may be, in glyph units.
    public let tolerance: Double
    public private(set) var strokeIndex = 0
    /// Index of the furthest point reached on the current stroke.
    public private(set) var reached = 0
    public private(set) var isDrawing = false
    public private(set) var onPathSamples = 0
    public private(set) var offPathSamples = 0
    public private(set) var wrongStarts = 0

    public init(glyph: Glyph, tolerance: Double = 11) {
        self.tolerance = tolerance
        strokes = glyph.strokes.compactMap { text in
            guard let path = StrokePath(text) else { return nil }
            let points = path.flattened()
            return Stroke(points: points, isDot: StrokePath.length(of: points) < 2.5)
        }
    }

    public var isComplete: Bool { strokeIndex >= strokes.count }

    public var currentStroke: Stroke? {
        strokes.indices.contains(strokeIndex) ? strokes[strokeIndex] : nil
    }

    /// Share of the finger samples that stayed near the path. Used to tell a careful trace from a scribble.
    public var accuracy: Double {
        let total = onPathSamples + offPathSamples
        return total == 0 ? 1 : Double(onPathSamples) / Double(total)
    }

    /// A trace counts as right at the first attempt when most of it stayed on the path.
    public var isAccurate: Bool { accuracy >= 0.6 && wrongStarts <= 2 }

    public mutating func touchBegan(at point: TracePoint) -> Event {
        guard let stroke = currentStroke, let first = stroke.points.first else { return .ignored }
        if stroke.isDot {
            guard point.distance(to: first) <= tolerance * 1.6 else {
                wrongStarts += 1
                return .wrongStart
            }
            return completeStroke()
        }
        // Resuming after lifting the finger is allowed anywhere near the part already reached.
        let anchor = stroke.points[reached]
        guard point.distance(to: anchor) <= tolerance * 1.8 else {
            wrongStarts += 1
            return .wrongStart
        }
        isDrawing = true
        return .progressed
    }

    public mutating func touchMoved(to point: TracePoint) -> Event {
        guard isDrawing, let stroke = currentStroke else { return .ignored }
        // Only look a little ahead, so the finger cannot jump across a loop or skip a retraced part.
        let lookahead = Swift.max(10, stroke.points.count / 6)
        let end = Swift.min(reached + lookahead, stroke.points.count - 1)
        var best = reached
        var bestDistance = Double.infinity
        var index = reached
        while index <= end {
            let distance = point.distance(to: stroke.points[index])
            // Prefer the furthest point that is close enough, so retraced segments keep moving forward.
            if distance <= tolerance, index >= best { best = index }
            bestDistance = Swift.min(bestDistance, distance)
            index += 1
        }
        if bestDistance <= tolerance {
            onPathSamples += 1
            // Advance at most a few points per sample, never to a far point the finger merely happens to be near.
            if best > reached { reached = Swift.min(best, reached + 6) }
        } else {
            offPathSamples += 1
            return .ignored
        }
        if reached >= stroke.points.count - 3 { return completeStroke() }
        return .progressed
    }

    public mutating func touchEnded() {
        isDrawing = false
    }

    private mutating func completeStroke() -> Event {
        strokeIndex += 1
        reached = 0
        isDrawing = false
        return isComplete ? .glyphCompleted : .strokeCompleted
    }

    /// Replays whole finger strokes, as a test or a free drawing would give them. Returns whether the letter got written.
    public static func validate(userStrokes: [[TracePoint]], glyph: Glyph, tolerance: Double = 11) -> (completed: Bool, accuracy: Double) {
        var tracker = TraceTracker(glyph: glyph, tolerance: tolerance)
        for stroke in userStrokes {
            guard let first = stroke.first else { continue }
            _ = tracker.touchBegan(at: first)
            for point in StrokePath.resample(stroke, spacing: 1.5).dropFirst() {
                _ = tracker.touchMoved(to: point)
            }
            tracker.touchEnded()
            if tracker.isComplete { break }
        }
        return (tracker.isComplete, tracker.accuracy)
    }
}

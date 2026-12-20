import Foundation

public struct TracePoint: Sendable, Hashable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    public func distance(to other: TracePoint) -> Double {
        ((x - other.x) * (x - other.x) + (y - other.y) * (y - other.y)).squareRoot()
    }
}

/// One pen movement of a letter, parsed from "M x y L x y C x1 y1 x2 y2 x y Q x1 y1 x y".
public struct StrokePath: Sendable, Hashable {
    public enum Segment: Sendable, Hashable {
        case line(TracePoint)
        case quad(control: TracePoint, to: TracePoint)
        case cubic(control1: TracePoint, control2: TracePoint, to: TracePoint)
    }

    public let start: TracePoint
    public let segments: [Segment]

    public init?(_ text: String) {
        var tokens = text.replacingOccurrences(of: ",", with: " ").split(separator: " ").map(String.init)[...]
        func number(_ tokens: inout ArraySlice<String>) -> Double? {
            guard let first = tokens.first, let value = Double(first) else { return nil }
            tokens = tokens.dropFirst()
            return value
        }
        func point(_ tokens: inout ArraySlice<String>) -> TracePoint? {
            guard let x = number(&tokens), let y = number(&tokens) else { return nil }
            return TracePoint(x: x, y: y)
        }
        guard tokens.first == "M" else { return nil }
        tokens = tokens.dropFirst()
        guard let origin = point(&tokens) else { return nil }
        var parsed: [Segment] = []
        var command = "L"
        while let token = tokens.first {
            if ["L", "C", "Q"].contains(token) {
                command = token
                tokens = tokens.dropFirst()
            } else if Double(token) == nil {
                return nil
            }
            switch command {
            case "L":
                guard let to = point(&tokens) else { return nil }
                parsed.append(.line(to))
            case "Q":
                guard let control = point(&tokens), let to = point(&tokens) else { return nil }
                parsed.append(.quad(control: control, to: to))
            default:
                guard let c1 = point(&tokens), let c2 = point(&tokens), let to = point(&tokens) else { return nil }
                parsed.append(.cubic(control1: c1, control2: c2, to: to))
            }
        }
        start = origin
        segments = parsed
    }

    /// The path as a list of points about `spacing` units apart.
    public func flattened(spacing: Double = 1.5) -> [TracePoint] {
        var dense: [TracePoint] = [start]
        var current = start
        for segment in segments {
            switch segment {
            case let .line(to):
                dense.append(to)
                current = to
            case let .quad(control, to):
                for step in 1 ... 24 {
                    let t = Double(step) / 24
                    let u = 1 - t
                    dense.append(TracePoint(x: u * u * current.x + 2 * u * t * control.x + t * t * to.x,
                                            y: u * u * current.y + 2 * u * t * control.y + t * t * to.y))
                }
                current = to
            case let .cubic(c1, c2, to):
                for step in 1 ... 32 {
                    let t = Double(step) / 32
                    let u = 1 - t
                    let a = u * u * u, b = 3 * u * u * t, c = 3 * u * t * t, d = t * t * t
                    dense.append(TracePoint(x: a * current.x + b * c1.x + c * c2.x + d * to.x,
                                            y: a * current.y + b * c1.y + c * c2.y + d * to.y))
                }
                current = to
            }
        }
        return Self.resample(dense, spacing: spacing)
    }

    /// Evenly spaced points along a polyline.
    public static func resample(_ points: [TracePoint], spacing: Double) -> [TracePoint] {
        guard var previous = points.first, spacing > 0 else { return points }
        var result = [previous]
        var carried = 0.0
        for point in points.dropFirst() {
            var segment = previous.distance(to: point)
            while carried + segment >= spacing, segment > 0 {
                let t = (spacing - carried) / segment
                previous = TracePoint(x: previous.x + (point.x - previous.x) * t, y: previous.y + (point.y - previous.y) * t)
                result.append(previous)
                segment = previous.distance(to: point)
                carried = 0
            }
            carried += segment
            previous = point
        }
        if let last = points.last, let kept = result.last, kept.distance(to: last) > spacing * 0.25 { result.append(last) }
        return result
    }

    public static func length(of points: [TracePoint]) -> Double {
        zip(points, points.dropFirst()).reduce(0) { $0 + $1.0.distance(to: $1.1) }
    }
}

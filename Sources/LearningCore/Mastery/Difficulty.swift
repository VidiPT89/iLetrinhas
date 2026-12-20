import Foundation

/// Raises and lowers the difficulty on its own, from the last few answers.
public struct DifficultyTracker: Codable, Sendable, Equatable {
    public static let range = 1 ... 3
    public static let window = 8

    public private(set) var level: Int
    public private(set) var recent: [Bool]

    public init(level: Int = 2, recent: [Bool] = []) {
        self.level = Swift.min(Swift.max(level, Self.range.lowerBound), Self.range.upperBound)
        self.recent = Array(recent.suffix(Self.window))
    }

    /// Records whether an exercise was solved at the first attempt.
    public mutating func record(firstTry: Bool) {
        recent.append(firstTry)
        if recent.count > Self.window { recent.removeFirst(recent.count - Self.window) }
        guard recent.count >= 5 else { return }
        let share = Double(recent.filter { $0 }.count) / Double(recent.count)
        if share >= 0.85, level < Self.range.upperBound {
            level += 1
            recent.removeAll()
        } else if share <= 0.5, level > Self.range.lowerBound {
            level -= 1
            recent.removeAll()
        }
    }

    /// How many answers to choose from at this level.
    public var optionCount: Int { level + 1 }
}

/// How much visual help a sum gets. It fades away as the fact is mastered.
public enum VisualSupport: Int, Sendable, Comparable {
    case none, numberLine, objects

    public static func < (lhs: VisualSupport, rhs: VisualSupport) -> Bool { lhs.rawValue < rhs.rawValue }

    public static func forBox(_ box: Int) -> VisualSupport {
        switch box {
        case ...1: return .objects
        case 2: return .numberLine
        default: return .none
        }
    }
}

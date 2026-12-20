import Foundation

/// Source of "now" for everything that depends on time (spaced repetition, daily limits).
/// Injected so the rules can be tested without waiting for real days to pass.
public protocol LearningClock: Sendable {
    var now: Date { get }
}

public struct SystemClock: LearningClock {
    public init() {}
    public var now: Date { Date() }
}

/// A clock that only moves when told to.
public final class ManualClock: LearningClock, @unchecked Sendable {
    private let lock = NSLock()
    private var current: Date

    public init(_ start: Date = Date(timeIntervalSince1970: 1_767_225_600)) {
        current = start
    }

    public var now: Date {
        lock.lock()
        defer { lock.unlock() }
        return current
    }

    public func advance(days: Double) {
        advance(seconds: days * 86_400)
    }

    public func advance(seconds: TimeInterval) {
        lock.lock()
        current = current.addingTimeInterval(seconds)
        lock.unlock()
    }
}

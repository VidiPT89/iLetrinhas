import Foundation

/// Deterministic random numbers (SplitMix64), so a session can be reproduced in tests.
public struct SeededGenerator: RandomNumberGenerator, Sendable {
    private var state: UInt64

    public init(seed: UInt64) {
        state = seed &+ 0x9E37_79B9_7F4A_7C15
    }

    public init() {
        self.init(seed: UInt64.random(in: .min ... .max))
    }

    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

public extension String {
    /// A stable hash, the same on every launch (unlike `hashValue`).
    var stableHash: UInt64 {
        var hash: UInt64 = 0xCBF2_9CE4_8422_2325
        for byte in utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01B3
        }
        return hash
    }

    /// Lowercased with accents and cedilla removed: "Água" becomes "agua".
    var foldedForMatching: String {
        folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "pt_PT"))
    }
}

public extension Array {
    /// Picks up to `count` distinct elements.
    func sample<G: RandomNumberGenerator>(_ count: Int, using generator: inout G) -> [Element] {
        Array(shuffled(using: &generator).prefix(Swift.max(0, count)))
    }
}

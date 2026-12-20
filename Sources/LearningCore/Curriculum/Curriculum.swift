import Foundation

/// A step on the path of a world, with the items to master in it.
public struct LearningUnit: Sendable, Hashable, Identifiable {
    public let id: String
    public let worldID: String
    public let title: String
    public let titleEN: String
    public let emoji: String
    public let kinds: [ExerciseKind]
    public let items: [ItemID]

    public var storyID: String? {
        items.first { $0.family == .story }?.value
    }
}

public struct LearningWorld: Sendable, Hashable, Identifiable {
    public let id: String
    public let title: String
    public let titleEN: String
    public let emoji: String
    public let units: [LearningUnit]
}

/// The curriculum file turned into the real path: template units expanded, items listed.
public struct Curriculum: Sendable {
    public static let unlockShare = 0.8

    public let worlds: [LearningWorld]
    public let consonantOrder: [String]
    private let homeUnit: [ItemID: String]
    private let unitsByID: [String: LearningUnit]

    /// - Parameter consonantOrder: the order chosen by the parents, or nil for the order in the file.
    public init(library: ContentLibrary, consonantOrder: [String]? = nil) {
        let file = library.curriculum
        let order = Self.sanitised(consonantOrder, default: file.consonantOrder)
        self.consonantOrder = order
        var worlds: [LearningWorld] = []
        for world in file.worlds {
            var units: [LearningUnit] = []
            for definition in world.units {
                units.append(contentsOf: Self.expand(definition, world: world.id, order: order, library: library))
            }
            worlds.append(LearningWorld(id: world.id, title: world.title, titleEN: world.titleEN, emoji: world.emoji,
                                        units: units.filter { !$0.items.isEmpty && !$0.kinds.isEmpty }))
        }
        self.worlds = worlds
        var home: [ItemID: String] = [:]
        var byID: [String: LearningUnit] = [:]
        for unit in worlds.flatMap(\.units) {
            byID[unit.id] = unit
            for item in unit.items where home[item] == nil { home[item] = unit.id }
        }
        homeUnit = home
        unitsByID = byID
    }

    /// Keeps the parents' order only if it is a true reordering of the same letters.
    public static func sanitised(_ custom: [String]?, default standard: [String]) -> [String] {
        guard let custom, Set(custom) == Set(standard), custom.count == standard.count else { return standard }
        return custom
    }

    public var allUnits: [LearningUnit] { worlds.flatMap(\.units) }

    public func unit(_ id: String) -> LearningUnit? { unitsByID[id] }
    public func world(_ id: String) -> LearningWorld? { worlds.first { $0.id == id } }

    /// The unit where an item is first taught.
    public func homeUnit(of item: ItemID) -> LearningUnit? {
        homeUnit[item].flatMap { unitsByID[$0] }
    }

    // MARK: Progress

    public func learnedShare(of unit: LearningUnit, in book: MasteryBook) -> Double {
        book.learnedShare(of: unit.items)
    }

    /// 0 to 3 stars: one when the unit opens the next, two when everything is learned, three when it has stuck.
    public func stars(for unit: LearningUnit, in book: MasteryBook) -> Int {
        let learned = book.learnedShare(of: unit.items)
        guard learned >= Self.unlockShare else { return 0 }
        if book.strongShare(of: unit.items) >= Self.unlockShare { return 3 }
        return learned >= 1 ? 2 : 1
    }

    public func isComplete(_ unit: LearningUnit, in book: MasteryBook) -> Bool {
        book.learnedShare(of: unit.items) >= Self.unlockShare
    }

    /// A unit is open when it is the first of its world or the one before reached 80% mastery.
    public func isUnlocked(_ unit: LearningUnit, in book: MasteryBook, unlockAll: Bool = false) -> Bool {
        if unlockAll { return true }
        guard let world = world(unit.worldID), let index = world.units.firstIndex(of: unit) else { return false }
        return index == 0 || isComplete(world.units[index - 1], in: book)
    }

    /// The unit to work on in a world: the first one open and not yet complete.
    public func currentUnit(in world: LearningWorld, book: MasteryBook) -> LearningUnit? {
        world.units.first { !isComplete($0, in: book) } ?? world.units.last
    }

    /// The step the big "Continue" button leads to: the least advanced active world, so the child never has to choose.
    public func nextStep(book: MasteryBook, activeWorlds: Set<String>, lastWorld: String? = nil) -> LearningUnit? {
        let candidates = worlds.filter { activeWorlds.isEmpty || activeWorlds.contains($0.id) }
        // Stay in the world of the last session while its current unit is unfinished business.
        if let lastWorld, let world = candidates.first(where: { $0.id == lastWorld }),
           let unit = currentUnit(in: world, book: book), !isComplete(unit, in: book),
           book.learnedShare(of: unit.items) > 0 {
            return unit
        }
        return candidates
            .compactMap { world -> (LearningUnit, Double)? in
                guard let unit = currentUnit(in: world, book: book), let index = world.units.firstIndex(of: unit),
                      !isComplete(unit, in: book) else { return nil }
                return (unit, Double(index) / Double(Swift.max(world.units.count, 1)))
            }
            .min { $0.1 < $1.1 }?.0
            ?? candidates.first.flatMap { currentUnit(in: $0, book: book) }
    }

    public func progress(of world: LearningWorld, book: MasteryBook) -> Double {
        guard !world.units.isEmpty else { return 0 }
        return Double(world.units.filter { isComplete($0, in: book) }.count) / Double(world.units.count)
    }

    // MARK: Expansion

    static func expand(_ definition: UnitDefinition, world: String, order: [String],
                       library: ContentLibrary) -> [LearningUnit] {
        let file = library.curriculum
        let source = definition.source
        let kinds = definition.kinds.compactMap(ExerciseKind.init(rawValue:))

        func unit(_ items: [ItemID], id: String = definition.id, label: String = "") -> LearningUnit {
            LearningUnit(id: id, worldID: world,
                         title: definition.title.replacingOccurrences(of: "{x}", with: label),
                         titleEN: definition.titleEN.replacingOccurrences(of: "{x}", with: label),
                         emoji: definition.emoji, kinds: kinds, items: items)
        }
        func chunked<T>(_ array: [T], _ size: Int) -> [[T]] {
            guard size > 0 else { return [array] }
            return stride(from: 0, to: array.count, by: size).map { Array(array[$0 ..< Swift.min($0 + size, array.count)]) }
        }
        /// The n-th of `parts` slices of a list, capped at `limit` items.
        func part<T>(_ array: [T]) -> [T] {
            let parts = Swift.max(source.parts ?? 1, 1)
            let index = Swift.min(Swift.max((source.part ?? 1) - 1, 0), parts - 1)
            let slice = array.enumerated().filter { $0.offset % parts == index }.map(\.element)
            return Array(slice.prefix(source.limit ?? slice.count))
        }
        func capped(_ items: [ItemID]) -> [ItemID] {
            guard let limit = source.limit, items.count > limit else { return items }
            var rng = SeededGenerator(seed: definition.id.stableHash)
            let kept = Set(items.shuffled(using: &rng).prefix(limit))
            return items.filter { kept.contains($0) }
        }
        let range = (source.min ?? 1) ... Swift.max(source.max ?? 10, source.min ?? 1)

        switch source.type {
        case "letters":
            return [unit((source.letters ?? []).map(ItemID.letter))]
        case "consonants":
            let groups = chunked(order, file.lettersPerUnit)
            if let group = source.group {
                guard groups.indices.contains(group - 1) else { return [] }
                let letters = groups[group - 1]
                return [unit(letters.map(ItemID.letter), id: "\(definition.id)-\(group)",
                             label: letters.map { $0.uppercased() }.joined(separator: " "))]
            }
            return groups.enumerated().map { index, letters in
                unit(letters.map(ItemID.letter), id: "\(definition.id)-\(index + 1)",
                     label: letters.map { $0.uppercased() }.joined(separator: " "))
            }
        case "diphthongs":
            return [unit((source.items ?? file.diphthongs).map(ItemID.diphthong))]
        case "syllables":
            let usable = order.filter { !(file.syllableVowels[$0] ?? file.vowels).isEmpty }
            let groups = chunked(usable, file.consonantsPerSyllableUnit)
            let wanted = source.group.map { [$0 - 1] } ?? Array(groups.indices)
            return wanted.filter { groups.indices.contains($0) }.map { index in
                let consonants = groups[index]
                let items = consonants.flatMap { consonant in
                    (file.syllableVowels[consonant] ?? file.vowels).map { ItemID.syllable(consonant + $0) }
                }
                return unit(items, id: "\(definition.id)-\(index + 1)",
                            label: consonants.map { $0.uppercased() }.joined(separator: " "))
            }
        case "words":
            let words = library.words(level: source.level ?? 1).filter { $0.syllables.count >= 2 }
            return [unit(part(words).map { ItemID.word($0.id) })]
        case "case":
            let words = library.words(withCase: source.caseID ?? "")
            return [unit(Array(words.prefix(source.limit ?? 10)).map { ItemID.word($0.id) },
                         label: library.readingCase(source.caseID ?? "")?.label ?? "")]
        case "sentences":
            return [unit(part(library.sentences.filter { $0.level == source.level ?? 1 }).map { ItemID.sentence($0.id) })]
        case "story":
            guard let story = library.story(source.story ?? "") else { return [] }
            let questions = story.questions.indices.map { ItemID.storyQuestion(story.id, $0) }
            return [LearningUnit(id: definition.id, worldID: world, title: story.title, titleEN: story.title,
                                 emoji: story.emoji, kinds: kinds, items: [ItemID.story(story.id)] + questions)]
        case "numbers":
            return [unit(capped(range.map(ItemID.number)))]
        case "comparisons":
            return [unit(capped(range.map(ItemID.comparison)))]
        case "sequences":
            return [unit(capped(range.map(ItemID.sequence)))]
        case "parity":
            return [unit(capped(range.map(ItemID.parity)))]
        case "tens":
            return [unit(capped(range.filter { $0 >= 10 }.map(ItemID.tens)))]
        case "add", "sub":
            return [unit(capped(Self.facts(minus: source.type == "sub", range: range, mode: source.mode ?? "basic")))]
        case "mul":
            let table = source.table ?? 2
            return [unit((1 ... 10).map { ItemID.multiplication(table, $0) }, label: String(table))]
        case "money":
            return [unit((source.items ?? []).compactMap(Int.init).map(ItemID.money))]
        case "clock":
            let minutes: [Int] = source.mode == "quarters" ? [15, 45] : (source.mode == "halves" ? [30] : [0])
            return [unit(capped((1 ... 12).flatMap { hour in minutes.map { ItemID.clock(hour, $0) } }))]
        case "shapes":
            return [unit(library.maths.shapes.map { ItemID.shape($0.id) })]
        case "patterns":
            let rules = source.mode == "numbers" ? library.maths.patternSteps.map { "step\($0)" } : library.maths.patternRules
            return [unit(rules.map(ItemID.pattern))]
        case "problems":
            return [unit(part(library.problems.filter { $0.level == source.level ?? 1 }).map { ItemID.problem($0.id) })]
        default:
            return []
        }
    }

    /// Sums or subtractions whose result (for sums) or starting number (for subtractions) is inside the range.
    static func facts(minus: Bool, range: ClosedRange<Int>, mode: String) -> [ItemID] {
        var items: [ItemID] = []
        switch mode {
        case "tens":
            // 20 + 30, 70 − 40
            for total in stride(from: 20, through: Swift.min(range.upperBound, 100), by: 10) {
                for a in stride(from: 10, to: total, by: 10) where minus || a <= total - a {
                    items.append(minus ? .subtraction(total, a) : .addition(a, total - a))
                }
            }
        case "noCarry":
            // 34 + 5, 48 − 6: a two digit number and a one digit number, without crossing a ten.
            for tens in stride(from: 10, to: Swift.min(range.upperBound, 100), by: 10) {
                for units in 1 ... 8 {
                    for other in 1 ... (9 - units) where (units + other) % 3 == tens / 10 % 3 {
                        items.append(minus ? .subtraction(tens + units + other, other) : .addition(tens + units, other))
                    }
                }
            }
        default:
            for total in range {
                if minus {
                    for taken in 1 ..< Swift.max(total, 1) where taken <= 10 && total - taken <= 10 {
                        items.append(.subtraction(total, taken))
                    }
                } else {
                    for a in 1 ... Swift.max(total / 2, 1) where total - a >= a && total - a <= 10 {
                        items.append(.addition(a, total - a))
                    }
                }
            }
        }
        return items
    }
}

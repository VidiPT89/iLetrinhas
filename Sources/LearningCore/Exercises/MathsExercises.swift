import Foundation

extension ExerciseFactory {
    func mathsExercise(_ b: inout Builder, using rng: inout SeededGenerator) -> Exercise? {
        let countable = library.maths.countables.randomElement(using: &rng) ?? "⭐"
        switch b.kind {
        case .numberCount:
            guard let n = b.item.intValue, (1 ... 20).contains(n),
                  let interaction = b.numberChoice(correct: n, candidates: neighbours(of: n, using: &rng), using: &rng)
            else { return nil }
            return b.exercise(prompt: prompt("num.count"), stimulus: .objects(emoji: countable, count: n),
                              interaction: interaction, hint: prompt("num.count.hint"), reveal: [.number(n)])

        case .numberTapCount:
            guard let n = b.item.intValue, (1 ... 12).contains(n) else { return nil }
            let total = Swift.min(n + Int.random(in: 2 ... 4, using: &rng), 16)
            return b.exercise(prompt: prompt("num.tapCount", .number(n)),
                              interaction: .tapCount(target: n, emoji: countable, mode: .objects(total: total)),
                              hint: prompt("num.count.hint"), reveal: [.number(n)])

        case .numberFind:
            guard let n = b.item.intValue,
                  let interaction = b.numberChoice(correct: n, candidates: lookalikes(of: n, using: &rng), using: &rng)
            else { return nil }
            return b.exercise(prompt: prompt("num.find", .number(n)), stimulus: .listen, interaction: interaction,
                              reveal: [.number(n)])

        case .numberTrace:
            guard let n = b.item.intValue, (0 ... 9).contains(n), library.glyph(String(n), style: .print) != nil
            else { return nil }
            return b.exercise(prompt: prompt("num.trace", .number(n)), interaction: .trace(character: String(n)),
                              hint: prompt("letter.trace.hint"))

        case .numberCompareGroups:
            guard let n = b.item.intValue, n >= 1 else { return nil }
            let other = neighbours(of: n, using: &rng).first { $0 >= 1 && $0 != n && $0 <= 12 } ?? n + 1
            let more = Bool.random(using: &rng)
            let correct = more ? Swift.max(n, other) : Swift.min(n, other)
            let wrong = more ? Swift.min(n, other) : Swift.max(n, other)
            guard let interaction = b.choice(correct: .objects(emoji: countable, count: correct), spoken: .number(correct),
                                             wrong: [(.objects(emoji: countable, count: wrong), .number(wrong))],
                                             count: 2, using: &rng) else { return nil }
            return b.exercise(prompt: prompt(more ? "num.compare.more" : "num.compare.fewer"), interaction: interaction,
                              hint: prompt("num.count.hint"), reveal: [.number(correct)])

        case .numberCompareNumbers:
            guard let n = b.item.intValue else { return nil }
            let spread = n > 20 ? 30 : 6
            let pool = Array(Set((1 ... 4).map { _ in Swift.max(0, n + Int.random(in: -spread ... spread, using: &rng)) }))
                .filter { $0 != n }
            guard !pool.isEmpty else { return nil }
            let numbers = [n] + pool.prefix(b.context.level)
            let bigger = Bool.random(using: &rng)
            guard let correct = bigger ? numbers.max() : numbers.min(),
                  let interaction = b.numberChoice(correct: correct, candidates: numbers, count: numbers.count, using: &rng)
            else { return nil }
            return b.exercise(prompt: prompt(bigger ? "num.compare.bigger" : "num.compare.smaller"),
                              interaction: interaction, reveal: [.number(correct)])

        case .numberOrder:
            guard let n = b.item.intValue else { return nil }
            let spread = n > 20 ? 25 : 5
            var numbers: Set<Int> = [n]
            var guardCount = 0
            while numbers.count < b.context.level + 2, guardCount < 40 {
                numbers.insert(Swift.max(0, n + Int.random(in: -spread ... spread, using: &rng)))
                guardCount += 1
            }
            let sorted = numbers.sorted().map(String.init)
            guard sorted.count >= 3 else { return nil }
            guard let ordering = b.order(sorted, style: .numbers, using: &rng) else { return nil }
            return b.exercise(prompt: prompt("num.order"),
                              interaction: ordering,
                              hint: prompt("num.order.hint"))

        case .numberSequence:
            guard let n = b.item.intValue else { return nil }
            let step = n > 20 && n % 10 == 0 ? 10 : 1
            let length = 5
            let position = Int.random(in: 1 ..< length, using: &rng)
            let start = n - position * step
            guard start >= 0 else {
                let cells = (0 ..< length).map { $0 * step == n ? "?" : String($0 * step) }
                guard cells.contains("?"),
                      let interaction = b.numberChoice(correct: n, candidates: neighbours(of: n, using: &rng), using: &rng)
                else { return nil }
                return b.exercise(prompt: prompt("num.sequence"), stimulus: .sequence(cells), interaction: interaction,
                                  reveal: [.number(n)])
            }
            let cells = (0 ..< length).map { $0 == position ? "?" : String(start + $0 * step) }
            guard let interaction = b.numberChoice(correct: n, candidates: neighbours(of: n, step: step, using: &rng),
                                                   using: &rng) else { return nil }
            return b.exercise(prompt: prompt("num.sequence"), stimulus: .sequence(cells), interaction: interaction,
                              hint: prompt("num.sequence.hint"), reveal: [.number(n)])

        case .numberParity:
            guard let n = b.item.intValue else { return nil }
            let even = library.prompts.prompts["word.even"] ?? "par"
            let odd = library.prompts.prompts["word.odd"] ?? "ímpar"
            let correct = n.isMultiple(of: 2) ? even : odd
            let wrong = n.isMultiple(of: 2) ? odd : even
            guard let interaction = b.choice(correct: .text(correct), spoken: .phrase(correct),
                                             wrong: [(.text(wrong), .phrase(wrong))], count: 2, using: &rng)
            else { return nil }
            return b.exercise(prompt: prompt("num.parity", .number(n)),
                              stimulus: b.context.box <= 1 && n <= 20 ? .objects(emoji: countable, count: n) : .bigText(String(n)),
                              interaction: interaction, hint: prompt("num.parity.hint"), reveal: [.phrase(correct)])

        case .numberTensUnits:
            guard let n = b.item.intValue, (10 ... 99).contains(n) else { return nil }
            let swapped = (n % 10) * 10 + n / 10
            guard let interaction = b.numberChoice(correct: n, candidates: [swapped, n + 10, n - 10, n + 1, n - 1],
                                                   using: &rng) else { return nil }
            return b.exercise(prompt: prompt("num.tensUnits"), stimulus: .base10(tens: n / 10, units: n % 10),
                              interaction: interaction, hint: prompt("num.tensUnits.hint"), reveal: [.number(n)])

        case .numberCompose:
            guard let n = b.item.intValue, (10 ... 99).contains(n) else { return nil }
            let askTens = Bool.random(using: &rng)
            let correct = askTens ? n / 10 : n % 10
            guard let interaction = b.numberChoice(correct: correct, candidates: [n % 10, n / 10, correct + 1, correct - 1, correct + 2],
                                                   using: &rng) else { return nil }
            return b.exercise(prompt: prompt(askTens ? "num.compose.tens" : "num.compose.units", .number(n)),
                              stimulus: b.context.box <= 1 ? .base10(tens: n / 10, units: n % 10) : .bigText(String(n)),
                              interaction: interaction, hint: prompt("num.tensUnits.hint"), reveal: [.number(correct)])

        case .addition, .subtraction:
            guard let (a, c) = b.item.operands else { return nil }
            let minus = b.kind == .subtraction
            let result = minus ? a - c : a + c
            guard result >= 0 else { return nil }
            let sign = minus ? "−" : "+"
            let support = VisualSupport.forBox(b.context.box)
            let stimulus: Stimulus
            if support == .objects, Swift.max(a, result) <= 12 {
                stimulus = .equationObjects(a: a, b: c, minus: minus, emoji: countable)
            } else if support >= .numberLine, Swift.max(a, result) <= 20 {
                stimulus = .numberLine(max: Swift.max(a, result) <= 10 ? 10 : 20, start: a, jump: minus ? -c : c)
            } else {
                stimulus = .equation("\(a) \(sign) \(c) = ?")
            }
            let interaction: Interaction
            if b.context.level >= 3, b.context.box >= 3 {
                interaction = .numberPad(answer: result)
            } else {
                let far = result >= 20 ? [result + 10, result - 10] : []
                guard let made = b.numberChoice(correct: result,
                                                candidates: neighbours(of: result, using: &rng) + far + [minus ? a + c : abs(a - c)],
                                                using: &rng) else { return nil }
                interaction = made
            }
            return b.exercise(prompt: prompt(minus ? "sub" : "add", .phrase(spokenSum(a, c, minus: minus))),
                              stimulus: stimulus, interaction: interaction,
                              hint: prompt(minus ? "sub.hint" : "add.hint"), reveal: [.number(result)])

        case .multiplication, .multiplicationGroups:
            guard let (table, times) = b.item.operands else { return nil }
            let result = table * times
            let groups = b.kind == .multiplicationGroups && result <= 30
            let candidates = [result + table, result - table, result + 1, result - 1, table + times, result + 2 * table]
            let interaction: Interaction
            if !groups, b.context.level >= 3, b.context.box >= 3 {
                interaction = .numberPad(answer: result)
            } else {
                guard let made = b.numberChoice(correct: result, candidates: candidates, using: &rng) else { return nil }
                interaction = made
            }
            let spoken = "\(PortugueseNumbers.words(times)) vezes \(PortugueseNumbers.words(table))"
            return b.exercise(prompt: prompt(groups ? "mul.groups" : "mul", .phrase(spoken)),
                              stimulus: groups ? .groups(emoji: countable, groups: times, perGroup: table)
                                  : .equation("\(times) × \(table) = ?"),
                              interaction: interaction, hint: prompt("mul.hint"), reveal: [.number(result)])

        case .moneyCount:
            guard let cents = b.item.intValue, cents > 0 else { return nil }
            let coins = Self.coins(for: cents, denominations: library.maths.coins + library.maths.notes, using: &rng)
            let step = cents >= 100 ? 50 : (cents >= 20 ? 10 : 1)
            let wrong = [cents + step, cents - step, cents + 2 * step, cents * 2, cents + 5 * step]
                .filter { $0 > 0 && $0 != cents }.shuffled(using: &rng)
                .map { (ChoiceContent.text(PortugueseNumbers.money(cents: $0)),
                        AudioCue?.some(.phrase(PortugueseNumbers.spokenMoney(cents: $0)))) }
            let spoken = AudioCue.phrase(PortugueseNumbers.spokenMoney(cents: cents))
            guard let interaction = b.choice(correct: .text(PortugueseNumbers.money(cents: cents)), spoken: spoken,
                                             wrong: wrong, using: &rng) else { return nil }
            return b.exercise(prompt: prompt("money.count"), stimulus: .coins(coins), interaction: interaction,
                              hint: prompt("money.count.hint"), reveal: [spoken])

        case .moneyPay:
            guard let cents = b.item.intValue, cents > 0 else { return nil }
            let priced = library.maths.prices.first { $0.cents == cents } ?? library.maths.prices.randomElement(using: &rng)
            let exact = Self.coins(for: cents, denominations: library.maths.coins, using: &rng)
            let extra = library.maths.coins.filter { $0 <= Swift.max(cents, 10) }.shuffled(using: &rng).prefix(3)
            let wallet = (exact + extra).sorted(by: >)
            let spoken = AudioCue.phrase(PortugueseNumbers.spokenMoney(cents: cents))
            return b.exercise(prompt: prompt("money.pay", spoken),
                              stimulus: .price(emoji: priced?.emoji ?? "🛒", cents: cents),
                              interaction: .pay(targetCents: cents, wallet: wallet),
                              hint: prompt("money.pay.hint"), reveal: [spoken])

        case .clockRead, .clockDigital:
            guard let (hour, minute) = b.item.operands else { return nil }
            let rivals = clockRivals(hour: hour, minute: minute, using: &rng)
            let spoken = AudioCue.phrase(PortugueseNumbers.spokenTime(hour: hour, minute: minute))
            if b.kind == .clockRead {
                let wrong = rivals.map { (ChoiceContent.text(PortugueseNumbers.spokenTime(hour: $0.0, minute: $0.1)),
                                          AudioCue?.some(.phrase(PortugueseNumbers.spokenTime(hour: $0.0, minute: $0.1)))) }
                guard let interaction = b.choice(correct: .text(PortugueseNumbers.spokenTime(hour: hour, minute: minute)),
                                                 spoken: spoken, wrong: wrong, count: 3, using: &rng) else { return nil }
                return b.exercise(prompt: prompt("clock.read"), stimulus: .clock(hour: hour, minute: minute),
                                  interaction: interaction, hint: prompt("clock.hint"), reveal: [spoken])
            }
            let afternoon = Bool.random(using: &rng)
            let digital = PortugueseNumbers.digitalTime(hour: (hour % 12) + (afternoon ? 12 : 0), minute: minute)
            let wrong = rivals.map { (ChoiceContent.clock(hour: $0.0, minute: $0.1), AudioCue?.none) }
            guard let interaction = b.choice(correct: .clock(hour: hour, minute: minute), spoken: spoken, wrong: wrong,
                                             count: 3, using: &rng) else { return nil }
            return b.exercise(prompt: prompt("clock.digital"), stimulus: .digitalClock(digital), interaction: interaction,
                              hint: prompt("clock.hint"), reveal: [spoken])

        case .shapeName, .shapeFind, .shapeSides:
            guard let shape = library.shape(b.item.value), let kind = ShapeKind(rawValue: shape.id) else { return nil }
            let others = library.maths.shapes.filter { $0.id != shape.id }.shuffled(using: &rng)
            switch b.kind {
            case .shapeName:
                let wrong = others.map { (ChoiceContent.text($0.name), AudioCue?.some(.phrase($0.name))) }
                guard let interaction = b.choice(correct: .text(shape.name), spoken: .phrase(shape.name), wrong: wrong,
                                                 using: &rng) else { return nil }
                return b.exercise(prompt: prompt("shape.name"), stimulus: .shape(kind), interaction: interaction,
                                  reveal: [.phrase(shape.name)])
            case .shapeFind:
                let wrong = others.compactMap { other in ShapeKind(rawValue: other.id).map { (ChoiceContent.shape($0), AudioCue?.some(.phrase(other.name))) } }
                guard let interaction = b.choice(correct: .shape(kind), spoken: .phrase(shape.name), wrong: wrong,
                                                 using: &rng) else { return nil }
                return b.exercise(prompt: prompt("shape.find", .phrase("n\(shape.article) \(shape.name)")),
                                  stimulus: .listen, interaction: interaction, reveal: [.phrase(shape.name)])
            default:
                guard shape.sides > 0,
                      let interaction = b.numberChoice(correct: shape.sides, candidates: [3, 4, 5, 6, 2], using: &rng)
                else { return nil }
                return b.exercise(prompt: prompt("shape.sides"), stimulus: .shape(kind), interaction: interaction,
                                  hint: prompt("shape.sides.hint"), reveal: [.number(shape.sides)])
            }

        case .patternNext:
            return patternExercise(&b, using: &rng)

        case .problem:
            guard let problem = library.problem(b.item.value) else { return nil }
            let interaction: Interaction
            if b.context.level >= 3 {
                interaction = .numberPad(answer: problem.answer)
            } else {
                let step = problem.answer >= 20 ? 10 : 1
                guard let made = b.numberChoice(correct: problem.answer,
                                                candidates: neighbours(of: problem.answer, step: step, using: &rng),
                                                using: &rng) else { return nil }
                interaction = made
            }
            return b.exercise(prompt: Prompt(text: library.prompts.prompts["problem"] ?? "", cues: [.phrase(problem.text)]),
                              stimulus: .problem(text: problem.text, emoji: problem.emoji), interaction: interaction,
                              hint: prompt("problem.hint", extra: [.phrase(problem.text)]), reveal: [.number(problem.answer)])

        default:
            return nil
        }
    }

    private func patternExercise(_ b: inout Builder, using rng: inout SeededGenerator) -> Exercise? {
        let value = b.item.value
        if value.hasPrefix("step"), let step = Int(value.dropFirst(4)) {
            let start = step * Int.random(in: 0 ... 4, using: &rng)
            let visible = (0 ..< 4).map { String(start + $0 * step) }
            let answer = start + 4 * step
            guard let interaction = b.numberChoice(correct: answer,
                                                   candidates: [answer + step, answer - 1, answer + 1, answer + 2 * step],
                                                   using: &rng) else { return nil }
            return b.exercise(prompt: prompt("pattern.next"), stimulus: .sequence(visible + ["?"]),
                              interaction: interaction, hint: prompt("pattern.hint"), reveal: [.number(answer)])
        }
        let rule = Array(value)
        let distinct = Set(rule).count
        guard distinct >= 2, let symbols = library.maths.patternSymbols.filter({ $0.count >= distinct })
            .randomElement(using: &rng)?.shuffled(using: &rng) else { return nil }
        let letters = Array(Set(rule)).sorted()
        func symbol(_ letter: Character) -> String { symbols[letters.firstIndex(of: letter) ?? 0] }
        let visibleCount = Swift.max(rule.count * 2, 5)
        let visible = (0 ..< visibleCount).map { symbol(rule[$0 % rule.count]) }
        let answer = symbol(rule[visibleCount % rule.count])
        let wrong = symbols.filter { $0 != answer }.map { (ChoiceContent.emoji($0), AudioCue?.none) }
        guard let interaction = b.choice(correct: .emoji(answer), wrong: wrong, count: Swift.min(distinct + 1, 3), using: &rng)
        else { return nil }
        return b.exercise(prompt: prompt("pattern.next"), stimulus: .sequence(visible + ["?"]),
                          interaction: interaction, hint: prompt("pattern.hint"))
    }

    // MARK: Helpers

    private func neighbours(of n: Int, step: Int = 1, using rng: inout SeededGenerator) -> [Int] {
        [n + step, n - step, n + 2 * step, n - 2 * step, n + 3 * step].filter { $0 >= 0 }.shuffled(using: &rng)
    }

    /// Numbers that look like n: the digits swapped, ten more, one more.
    private func lookalikes(of n: Int, using rng: inout SeededGenerator) -> [Int] {
        var candidates = neighbours(of: n, using: &rng)
        if n >= 10 {
            candidates.insert((n % 10) * 10 + n / 10, at: 0)
            candidates.insert(contentsOf: [n + 10, n - 10].filter { $0 > 0 }, at: 1)
        }
        return candidates
    }

    private func spokenSum(_ a: Int, _ b: Int, minus: Bool) -> String {
        "\(PortugueseNumbers.words(a)) \(minus ? "menos" : "mais") \(PortugueseNumbers.words(b))"
    }

    private func clockRivals(hour: Int, minute: Int, using rng: inout SeededGenerator) -> [(Int, Int)] {
        var rivals: [(Int, Int)] = []
        let otherMinutes = [0, 15, 30, 45].filter { $0 != minute }.shuffled(using: &rng)
        // The classic mistake first: reading the hands the other way round.
        if minute != 0, minute / 5 != hour % 12 { rivals.append((minute / 5 == 0 ? 12 : minute / 5, (hour % 12) * 5 % 60 / 15 * 15)) }
        rivals.append((hour % 12 + 1, minute))
        if let other = otherMinutes.first { rivals.append((hour, other)) }
        rivals.append((hour == 1 ? 12 : hour - 1, minute))
        return rivals.filter { !($0.0 == hour && $0.1 == minute) }
    }

    /// A handful of coins and notes worth exactly `cents`, not always the smallest possible handful.
    static func coins(for cents: Int, denominations: [Int], using rng: inout SeededGenerator) -> [Int] {
        let sorted = denominations.sorted(by: >)
        var remaining = cents
        var result: [Int] = []
        var skipOnce = Bool.random(using: &rng)
        for coin in sorted {
            while remaining >= coin {
                // Now and then skip the biggest coin that fits, so the child adds smaller ones.
                if skipOnce, coin > (sorted.last ?? 1), remaining - coin < coin, result.isEmpty, remaining != coin || coin >= 10,
                   sorted.contains(where: { $0 < coin && remaining % $0 == 0 }) {
                    skipOnce = false
                    break
                }
                result.append(coin)
                remaining -= coin
                if result.count > 12 { break }
            }
        }
        if remaining > 0 || result.count > 12 {
            // Fall back to the plain greedy handful.
            remaining = cents
            result = []
            for coin in sorted {
                while remaining >= coin {
                    result.append(coin)
                    remaining -= coin
                }
            }
        }
        return result
    }
}

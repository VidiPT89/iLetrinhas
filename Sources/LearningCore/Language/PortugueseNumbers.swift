import Foundation

/// Numbers, hours and money written and said the way they are in Portugal.
public enum PortugueseNumbers {
    private static let units = ["zero", "um", "dois", "três", "quatro", "cinco", "seis", "sete", "oito", "nove",
                                "dez", "onze", "doze", "treze", "catorze", "quinze", "dezasseis", "dezassete",
                                "dezoito", "dezanove"]
    private static let tens = ["", "", "vinte", "trinta", "quarenta", "cinquenta", "sessenta", "setenta",
                               "oitenta", "noventa"]
    private static let hundreds = ["", "cento", "duzentos", "trezentos", "quatrocentos", "quinhentos",
                                   "seiscentos", "setecentos", "oitocentos", "novecentos"]

    /// 0 to 999 in words: 21 is "vinte e um", 100 is "cem", 116 is "cento e dezasseis".
    public static func words(_ number: Int, feminine: Bool = false) -> String {
        guard (0 ... 999).contains(number) else { return String(number) }
        if number < 20 {
            if feminine, number == 1 { return "uma" }
            if feminine, number == 2 { return "duas" }
            return units[number]
        }
        if number < 100 {
            let ten = tens[number / 10]
            let unit = number % 10
            return unit == 0 ? ten : ten + " e " + words(unit, feminine: feminine)
        }
        if number == 100 { return "cem" }
        let rest = number % 100
        var hundred = hundreds[number / 100]
        if feminine, number / 100 >= 2 { hundred = String(hundred.dropLast(2)) + "as" }
        return rest == 0 ? hundred : hundred + " e " + words(rest, feminine: feminine)
    }

    /// The hour on a twelve hour dial, said the everyday way:
    /// 3:00 "três horas", 3:15 "três e um quarto", 3:30 "três e meia", 3:45 "um quarto para as quatro".
    public static func spokenTime(hour: Int, minute: Int) -> String {
        let h = ((hour % 12) + 12) % 12
        let display = h == 0 ? 12 : h
        let next = display == 12 ? 1 : display + 1
        func hourWord(_ value: Int) -> String { words(value, feminine: true) }
        switch minute {
        case 0:
            return display == 1 ? "uma hora" : hourWord(display) + " horas"
        case 15:
            return hourWord(display) + " e um quarto"
        case 30:
            return hourWord(display) + " e meia"
        case 45:
            return next == 1 ? "um quarto para a uma" : "um quarto para as " + hourWord(next)
        default:
            return hourWord(display) + " e " + words(minute)
        }
    }

    /// 24 hour digital time, "15:05".
    public static func digitalTime(hour: Int, minute: Int) -> String {
        String(format: "%02d:%02d", hour, minute)
    }

    /// Money with a decimal comma and the euro sign after the amount: "1,50 €", "20 cêntimos".
    public static func money(cents: Int) -> String {
        if cents < 100 { return cents == 1 ? "1 cêntimo" : "\(cents) cêntimos" }
        let euros = cents / 100
        let rest = cents % 100
        return rest == 0 ? "\(euros) €" : "\(euros),\(String(format: "%02d", rest)) €"
    }

    /// Money as it is said aloud: "um euro e cinquenta cêntimos".
    public static func spokenMoney(cents: Int) -> String {
        let euros = cents / 100
        let rest = cents % 100
        var parts: [String] = []
        if euros > 0 { parts.append(euros == 1 ? "um euro" : words(euros) + " euros") }
        if rest > 0 || euros == 0 { parts.append(rest == 1 ? "um cêntimo" : words(rest) + " cêntimos") }
        return parts.joined(separator: " e ")
    }
}

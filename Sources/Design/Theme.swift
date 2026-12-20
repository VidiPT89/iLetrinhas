import SwiftUI

/// Every colour, size and font of the app. Views never use loose colours: they ask the theme.
struct Theme: Equatable {
    let isDark: Bool
    let highContrast: Bool
    let dyslexiaFont: Bool
    let wideSpacing: Bool

    static let light = Theme(isDark: false, highContrast: false, dyslexiaFont: false, wideSpacing: false)

    // MARK: Brand

    /// The orange of ividi.dev.
    var brand: Color { Color(hex: isDark ? 0xFF8A3D : 0xF26B1D) }
    /// A deeper orange that carries white text with AA contrast.
    var brandDeep: Color { Color(hex: highContrast ? 0x8A3200 : 0xB8480A) }
    /// The colour of controls and icons in the parents' area, readable on both light and dark.
    var accent: Color { isDark ? brand : brandDeep }
    var amber: Color { Color(hex: isDark ? 0xF2B93B : 0xD99A1E) }
    var amberSoft: Color { Color(hex: isDark ? 0x4A3A16 : 0xFCE9B8) }

    // MARK: Surfaces and text

    var background: Color { Color(hex: isDark ? 0x17130F : (highContrast ? 0xFFFFFF : 0xFFF6E9)) }
    var backgroundDeep: Color { Color(hex: isDark ? 0x0F0C09 : 0xFFE8C9) }
    var surface: Color { Color(hex: isDark ? 0x2A231C : 0xFFFFFF) }
    var surfaceRaised: Color { Color(hex: isDark ? 0x372E25 : 0xFFFBF4) }
    var ink: Color { Color(hex: isDark ? 0xFFF3E3 : (highContrast ? 0x000000 : 0x2B2118)) }
    var inkSoft: Color { Color(hex: isDark ? 0xD4C3AD : (highContrast ? 0x2B2118 : 0x6B5A48)) }
    var outline: Color { Color(hex: isDark ? 0x5A4C3D : (highContrast ? 0x2B2118 : 0xE9D5B7)) }
    var shadow: Color { Color.black.opacity(isDark ? 0.5 : 0.14) }

    // MARK: Feedback (never red against green alone: each has its own shape and icon too)

    var success: Color { Color(hex: isDark ? 0x55C99A : 0x16855B) }
    var successSoft: Color { Color(hex: isDark ? 0x1D3F32 : 0xD6F3E5) }
    var retry: Color { Color(hex: isDark ? 0x8FB8FF : 0x2F5FB8) }
    var retrySoft: Color { Color(hex: isDark ? 0x1F2F4D : 0xDDE8FB) }
    var star: Color { Color(hex: 0xF5B82E) }

    // MARK: Worlds

    func world(_ id: String) -> WorldPalette {
        switch id {
        case "letters": return WorldPalette(main: Color(hex: isDark ? 0xFF8A3D : 0xE8590C), deep: Color(hex: 0xA83D05),
                                            soft: Color(hex: isDark ? 0x4A2A14 : 0xFFE1CC), sand: Color(hex: 0xF7C98B))
        case "words": return WorldPalette(main: Color(hex: isDark ? 0x3CC4B4 : 0x0F8F83), deep: Color(hex: 0x0A655C),
                                          soft: Color(hex: isDark ? 0x12403B : 0xCFF3EE), sand: Color(hex: 0xBDE8C8))
        case "stories": return WorldPalette(main: Color(hex: isDark ? 0xB79CFF : 0x7A4FD6), deep: Color(hex: 0x53309E),
                                            soft: Color(hex: isDark ? 0x33265C : 0xE7DCFF), sand: Color(hex: 0xD9C7F5))
        default: return WorldPalette(main: Color(hex: isDark ? 0x6FB1FF : 0x2A6FD1), deep: Color(hex: 0x1B4C96),
                                     soft: Color(hex: isDark ? 0x1D3559 : 0xD8E7FD), sand: Color(hex: 0xBFD8F7))
        }
    }

    // MARK: Shape and size

    let corner: CGFloat = 28

    // MARK: Type

    /// Interface text: SF Rounded.
    func ui(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    /// Text the child reads: a school-like face with a simple "a" and "g", or the dyslexia-friendly one.
    func reading(_ size: CGFloat, bold: Bool = false) -> Font {
        if dyslexiaFont { return .custom(bold ? "OpenDyslexic-Bold" : "OpenDyslexic-Regular", fixedSize: size * 0.88) }
        return .custom(bold ? "Andika-Bold" : "Andika", fixedSize: size)
    }

    /// Text in the parents' area: system text styles, so it follows Dynamic Type.
    func parent(_ style: Font.TextStyle, _ weight: Font.Weight = .regular) -> Font {
        .system(style, design: .rounded, weight: weight)
    }

    /// Extra space between letters when the parents ask for it.
    func tracking(_ size: CGFloat) -> CGFloat { wideSpacing ? size * 0.12 : 0 }
    var lineSpacing: CGFloat { wideSpacing ? 14 : 6 }

    // MARK: Motion

    static let spring = Animation.spring(response: 0.42, dampingFraction: 0.72)
    static let bouncy = Animation.spring(response: 0.5, dampingFraction: 0.55)
    static let gentle = Animation.easeInOut(duration: 0.3)
}

struct WorldPalette: Equatable {
    let main: Color
    let deep: Color
    let soft: Color
    let sand: Color
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}

extension EnvironmentValues {
    @Entry var theme = Theme.light
    /// True on small screens, where everything is drawn a size smaller so it fits without scrolling.
    @Entry var tight = false
    /// True on big screens such as an iPad, where everything is drawn a size larger.
    @Entry var roomy = false
    /// Interface strings in the language chosen in Settings.
    @Entry var loc = Localizer.fallback
}

/// Runs an animation, or just makes the change when the person asked for less motion.
@MainActor
func animate(_ animation: Animation = Theme.spring, reduceMotion: Bool, _ body: () -> Void) {
    if reduceMotion {
        body()
    } else {
        withAnimation(animation, body)
    }
}

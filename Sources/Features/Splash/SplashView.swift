import SwiftUI

/// The short opening: the hedgehog arrives, the letters of the name fall into place,
/// and the credits sit quietly at the bottom. A tap skips it.
struct SplashView: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Stay until tapped, instead of leaving after a moment.
    var hold = false
    let onDone: () -> Void

    @State private var landed = false
    @State private var creditsShown = false
    @State private var finished = false

    static let duration: Duration = .milliseconds(2800)
    private static let name = Array("iLetrinhas")
    private static let tints: [UInt32] = [0xF26B1D, 0x0F8F83, 0xD99A1E, 0x7A4FD6, 0x2A6FD1, 0xE8590C, 0x0F8F83,
                                          0xD99A1E, 0x7A4FD6, 0x2A6FD1]

    var body: some View {
        GeometryReader { proxy in
            let compact = proxy.size.height < 500
            let letter = min(proxy.size.width / 8.2, compact ? 54 : 84)
            ZStack {
                LinearGradient(colors: [theme.background, theme.backgroundDeep], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                FloatingBackdrop(symbols: ["a", "1", "b", "2", "c", "3", "ã", "+", "é", "="])

                VStack(spacing: compact ? 4 : 18) {
                    Spacer(minLength: 0)
                    MascotView(mood: landed ? .waving : .idle, size: compact ? 120 : min(proxy.size.width * 0.5, 230))
                        .scaleEffect(landed || reduceMotion ? 1 : 0.2)
                        .opacity(landed ? 1 : 0)
                    HStack(spacing: letter * 0.02) {
                        ForEach(Array(Self.name.enumerated()), id: \.offset) { index, character in
                            Text(String(character))
                                .font(.system(size: letter, weight: .heavy, design: .rounded))
                                .foregroundStyle(Color(hex: Self.tints[index % Self.tints.count]))
                                .shadow(color: theme.shadow, radius: 0, y: 3)
                                .offset(y: landed || reduceMotion ? 0 : -proxy.size.height * 0.8)
                                .rotationEffect(.degrees(landed || reduceMotion ? 0 : (index.isMultiple(of: 2) ? -40 : 40)))
                                .opacity(landed ? 1 : 0)
                                .animation(reduceMotion ? .easeIn(duration: 0.3)
                                    : .spring(response: 0.55, dampingFraction: 0.58).delay(0.35 + Double(index) * 0.07),
                                    value: landed)
                        }
                    }
                    .accessibilityElement()
                    .accessibilityLabel(Text(verbatim: "iLetrinhas"))
                    .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 0)

                    VStack(spacing: 4) {
                        Text(verbatim: "Developed by David Arsénio Martins")
                            .font(theme.ui(compact ? 14 : 16, .bold))
                            .foregroundStyle(theme.ink)
                        Text(verbatim: "https://ividi.dev/")
                        Text(verbatim: "https://github.com/VidiPT89/")
                    }
                    .font(theme.ui(compact ? 12 : 14, .semibold))
                    .foregroundStyle(theme.inkSoft)
                    .opacity(creditsShown ? 1 : 0)
                    .padding(.bottom, compact ? 8 : 26)
                }
                .padding(.horizontal, 16)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: finish)
        .accessibilityElement(children: .contain)
        .task {
            withAnimation(reduceMotion ? .easeIn(duration: 0.3) : Theme.bouncy) { landed = true }
            withAnimation(.easeIn(duration: 0.5).delay(reduceMotion ? 0.2 : 1.1)) { creditsShown = true }
            guard !hold else { return }
            try? await Task.sleep(for: Self.duration)
            finish()
        }
    }

    private func finish() {
        guard !finished else { return }
        finished = true
        onDone()
    }
}

import LearningCore
import SwiftUI

/// Keeps small children out of the parents' area and away from links:
/// a multiplication written in words, answered in digits.
struct ParentalGateView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.loc) private var loc
    let onPass: () -> Void
    let onCancel: () -> Void

    @State private var gate = ParentalGate(a: 7, b: 8)
    @State private var typed = ""
    @State private var failed = false
    @State private var shakes = 0
    @FocusState private var focused: Bool

    var body: some View {
        let operands = gate.operands(english: loc.isEnglish)
        ZStack {
            Color.black.opacity(0.5).ignoresSafeArea().onTapGesture(perform: onCancel)
            ScrollView {
                VStack(spacing: 16) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(theme.accent)
                        .accessibilityHidden(true)
                    Text(loc("gate.title"))
                        .font(theme.parent(.title2, .bold))
                        .foregroundStyle(theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(loc("gate.question", operands.0, operands.1))
                        .font(theme.parent(.title3, .semibold))
                        .foregroundStyle(theme.ink)
                        .multilineTextAlignment(.center)
                        .accessibilityIdentifier("gateQuestion")
                    Text(loc(failed ? "gate.wrong" : "gate.hint"))
                        .font(theme.parent(.footnote))
                        .foregroundStyle(failed ? theme.retry : theme.inkSoft)
                        .multilineTextAlignment(.center)
                    TextField(loc("gate.placeholder"), text: $typed)
                        .keyboardType(.numberPad)
                        .font(theme.parent(.title, .bold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(theme.ink)
                        .focused($focused)
                        .padding(.vertical, 12)
                        .background(theme.surfaceRaised, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(theme.outline, lineWidth: 1.5))
                        .frame(maxWidth: 200)
                        .shake(shakes)
                        .onSubmit(check)
                        .accessibilityIdentifier("gateField")
                    HStack(spacing: 12) {
                        Button(loc("gate.cancel"), action: onCancel)
                            .buttonStyle(.bordered)
                            .accessibilityIdentifier("gateCancel")
                        Button(loc("gate.confirm"), action: check)
                            .buttonStyle(.borderedProminent)
                            .disabled(typed.isEmpty)
                            .accessibilityIdentifier("gateConfirm")
                    }
                    .font(theme.parent(.headline))
                    .controlSize(.large)
                }
                .padding(26)
                .frame(maxWidth: 400)
                .background(theme.surface, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
                .shadow(color: theme.shadow, radius: 24, y: 10)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .onAppear {
            if !app.options.uiTesting {
                var generator = SystemRandomNumberGenerator()
                gate = ParentalGate(using: &generator)
            }
            focused = true
        }
    }

    private func check() {
        if gate.accepts(typed) {
            focused = false
            onPass()
        } else {
            // A wrong answer brings a new question, so guessing does not get anywhere.
            var generator = SystemRandomNumberGenerator()
            let previous = gate
            repeat { gate = ParentalGate(using: &generator) } while gate == previous
            typed = ""
            failed = true
            withAnimation(.linear(duration: 0.3)) { shakes += 1 }
        }
    }
}

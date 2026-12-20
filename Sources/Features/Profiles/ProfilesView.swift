import SwiftUI

/// "Who is going to play?" Up to four children, each with an avatar and a nickname. No accounts.
struct ProfilesView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.loc) private var loc
    @State private var creating = false

    var body: some View {
        let profiles = app.store.profiles()
        GeometryReader { proxy in
            let compact = proxy.size.height < 520
            ZStack {
                LinearGradient(colors: [theme.background, theme.backgroundDeep], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                FloatingBackdrop()

                VStack(spacing: compact ? 8 : 22) {
                    HStack {
                        Spacer()
                        RoundIconButton(icon: "lock.fill", label: loc("parents.open"), size: 52, tint: theme.inkSoft) {
                            app.askForParents()
                        }
                        .accessibilityIdentifier("parentsButton")
                    }
                    MascotBubble(text: app.childText("ui.whoPlays"), mood: .waving, mascotSize: compact ? 84 : 120) {
                        app.audio.say(app.childText("ui.whoPlays"))
                    }
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: compact ? 130 : 150, maximum: 210), spacing: 18)],
                                  spacing: 18) {
                            ForEach(Array(profiles.enumerated()), id: \.element.id) { index, profile in
                                Button {
                                    app.effects.play(.pop)
                                    app.select(profile)
                                } label: {
                                    ProfileCard(avatar: profile.avatar, name: profile.nickname)
                                }
                                .buttonStyle(ChunkyButtonStyle(fill: theme.surface, edge: theme.outline, corner: 30))
                                .popIn(delay: Double(index) * 0.07)
                                .accessibilityIdentifier("profile-\(index)")
                            }
                            if profiles.count < Database.maxProfiles {
                                Button {
                                    app.effects.play(.tap)
                                    creating = true
                                } label: {
                                    ProfileCard(avatar: "➕", name: app.childText("ui.addChild"))
                                }
                                .buttonStyle(ChunkyButtonStyle(fill: theme.amberSoft, edge: theme.amber, corner: 30))
                                .popIn(delay: Double(profiles.count) * 0.07)
                                .accessibilityIdentifier("addProfile")
                            }
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 8)
                        .frame(maxWidth: 760)
                        .frame(maxWidth: .infinity)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)

                if creating {
                    NewProfileView(
                        onCreate: { name, avatar in
                            creating = false
                            app.createProfile(nickname: name, avatar: avatar)
                        },
                        onCancel: profiles.isEmpty ? nil : { creating = false }
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
                }
            }
        }
        .animation(Theme.spring, value: creating)
        .onAppear {
            if profiles.isEmpty { creating = true }
        }
    }
}

private struct ProfileCard: View {
    @Environment(\.theme) private var theme
    let avatar: String
    let name: String

    var body: some View {
        VStack(spacing: 6) {
            Text(avatar).font(.system(size: 66))
            Text(name)
                .font(theme.ui(22, .heavy))
                .foregroundStyle(theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, minHeight: 150)
        .padding(.horizontal, 8)
    }
}

/// Picks an avatar and a nickname. Nothing else is asked, and nothing leaves the device.
struct NewProfileView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    let onCreate: (String, String) -> Void
    let onCancel: (() -> Void)?

    @State private var avatar = "🦊"
    @State private var name = ""
    @FocusState private var typing: Bool

    static let avatars = ["🦊", "🐰", "🐻", "🐱", "🐶", "🐼", "🦁", "🐸", "🐧", "🦉", "🐢", "🦄"]

    var body: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
                .onTapGesture { typing = false }
            ScrollView {
                VStack(spacing: 18) {
                    HStack {
                        Text(app.childText("ui.pickAvatar"))
                            .font(theme.ui(24, .heavy))
                            .foregroundStyle(theme.ink)
                        Spacer()
                        if let onCancel {
                            RoundIconButton(icon: "xmark", label: "Fechar", size: 48, action: onCancel)
                        }
                    }
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                        ForEach(Self.avatars, id: \.self) { option in
                            Button {
                                app.effects.play(.tap)
                                app.haptics.tick()
                                withAnimation(Theme.bouncy) { avatar = option }
                            } label: {
                                Text(option)
                                    .font(.system(size: 42))
                                    .frame(maxWidth: .infinity, minHeight: 66)
                                    .background(avatar == option ? theme.amberSoft : theme.surfaceRaised,
                                                in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .strokeBorder(avatar == option ? theme.brand : theme.outline, lineWidth: avatar == option ? 4 : 1.5))
                                    .scaleEffect(avatar == option ? 1.06 : 1)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(Text(option))
                            .accessibilityAddTraits(avatar == option ? .isSelected : [])
                        }
                    }
                    TextField(app.childText("ui.nickname"), text: $name)
                        .font(theme.reading(24, bold: true))
                        .foregroundStyle(theme.ink)
                        .multilineTextAlignment(.center)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                        .focused($typing)
                        .padding(.vertical, 14)
                        .padding(.horizontal, 16)
                        .background(theme.surfaceRaised, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(theme.outline, lineWidth: 1.5))
                        .onChange(of: name) { _, value in
                            if value.count > 12 { name = String(value.prefix(12)) }
                        }
                        .accessibilityIdentifier("nicknameField")
                    BigButton(title: app.childText("ui.start"), icon: "play.fill") {
                        typing = false
                        onCreate(name, avatar)
                    }
                    .accessibilityIdentifier("createProfile")
                }
                .padding(24)
                .background(theme.surface, in: RoundedRectangle(cornerRadius: 34, style: .continuous))
                .shadow(color: theme.shadow, radius: 24, y: 10)
                .frame(maxWidth: 460)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
        }
    }
}

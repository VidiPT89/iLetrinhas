import LearningCore
import SwiftUI

/// Everything the parents can change. It all applies at once, with no restart.
struct SettingsTab: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.loc) private var loc
    @State private var movingLetter: String?

    var body: some View {
        @Bindable var settings = app.settings

        ParentCard(title: loc("settings.general"), icon: "gearshape.fill") {
            row(loc("settings.language")) {
                Picker(loc("settings.language"), selection: $settings.language) {
                    Text(loc("settings.system")).tag(AppLanguage.system)
                    Text(verbatim: "Português").tag(AppLanguage.portuguese)
                    Text(verbatim: "English").tag(AppLanguage.english)
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("languagePicker")
            }
            ParentText(loc("settings.language.note"), soft: true)
            row(loc("settings.appearance")) {
                Picker(loc("settings.appearance"), selection: $settings.appearance) {
                    Text(loc("settings.system")).tag(AppearanceMode.system)
                    Text(loc("settings.light")).tag(AppearanceMode.light)
                    Text(loc("settings.dark")).tag(AppearanceMode.dark)
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("appearancePicker")
            }
            Toggle(loc("settings.childFollows"), isOn: $settings.childAreaFollowsAppearance)
            ParentText(loc("settings.childFollows.note"), soft: true)
        }
        .onChange(of: settings.language) { _, _ in app.applySettings() }

        ParentCard(title: loc("settings.learning"), icon: "book.fill") {
            row(loc("settings.letterStyle")) {
                Picker(loc("settings.letterStyle"), selection: $settings.letterStyle) {
                    Text(loc("settings.letterStyle.print")).tag(LetterStyle.print)
                    Text(loc("settings.letterStyle.cursive")).tag(LetterStyle.cursive)
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("letterStylePicker")
            }
            Divider()
            letterOrder
            Divider()
            Text(loc("settings.worlds")).font(theme.parent(.subheadline, .semibold)).foregroundStyle(theme.ink)
            ForEach(app.curriculum.worlds) { world in
                Toggle(isOn: Binding(
                    get: { settings.activeWorlds.contains(world.id) },
                    set: { isOn in
                        var worlds = settings.activeWorlds
                        if isOn { worlds.insert(world.id) } else { worlds.remove(world.id) }
                        if !worlds.isEmpty { settings.activeWorlds = worlds }
                    }
                )) {
                    Text(verbatim: "\(world.emoji) \(loc.isEnglish ? world.titleEN : world.title)")
                }
            }
            Divider()
            Toggle(loc("settings.unlockAll"), isOn: $settings.unlockAll)
                .accessibilityIdentifier("unlockAllToggle")
            ParentText(loc("settings.unlockAll.note"), soft: true)
            Divider()
            row(loc("settings.limit")) {
                Picker(loc("settings.limit"), selection: $settings.dailyLimitMinutes) {
                    Text(loc("settings.limit.none")).tag(0)
                    ForEach([10, 15, 20, 30, 45, 60], id: \.self) { minutes in
                        Text(loc("settings.limit.minutes", minutes)).tag(minutes)
                    }
                }
                .pickerStyle(.menu)
                .accessibilityIdentifier("limitPicker")
            }
            ParentText(loc("settings.limit.note"), soft: true)
        }

        ParentCard(title: loc("settings.sound"), icon: "speaker.wave.2.fill") {
            Toggle(loc("settings.slowVoice"), isOn: $settings.slowVoice)
            slider(loc("settings.voiceVolume"), value: $settings.voiceVolume)
            slider(loc("settings.effectsVolume"), value: $settings.effectsVolume)
            Toggle(loc("settings.haptics"), isOn: $settings.haptics)
            Button(loc("settings.testVoice")) {
                app.applySettings()
                app.audio.refreshVoice()
                app.audio.say(app.library.prompts.greetings.first ?? "Olá!")
            }
        }
        .onChange(of: settings.slowVoice) { _, _ in app.applySettings() }
        .onChange(of: settings.voiceVolume) { _, _ in app.applySettings() }
        .onChange(of: settings.effectsVolume) { _, _ in app.applySettings() }
        .onChange(of: settings.haptics) { _, _ in app.applySettings() }

        ParentCard(title: loc("settings.accessibility"), icon: "accessibility") {
            Toggle(loc("settings.dyslexia"), isOn: $settings.dyslexiaFont)
            Toggle(loc("settings.spacing"), isOn: $settings.wideSpacing)
            Toggle(loc("settings.contrast"), isOn: $settings.highContrast)
            ParentText(loc("settings.accessibility.note"), soft: true)
        }

        ParentCard(title: "iCloud", icon: "icloud.fill") {
            Toggle(loc("settings.icloud"), isOn: $settings.iCloudSync)
                .accessibilityIdentifier("iCloudToggle")
            ParentText(loc("settings.icloud.note"), soft: true)
        }
        .onChange(of: settings.iCloudSync) { _, isOn in
            if isOn { app.syncWithCloud() }
        }
    }

    private func row(_ title: String, @ViewBuilder control: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(theme.parent(.subheadline, .semibold)).foregroundStyle(theme.ink)
            control()
        }
    }

    private func slider(_ title: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(theme.parent(.subheadline, .semibold)).foregroundStyle(theme.ink)
            Slider(value: value, in: 0 ... 1) {
                Text(title)
            } minimumValueLabel: {
                Image(systemName: "speaker.fill").accessibilityHidden(true)
            } maximumValueLabel: {
                Image(systemName: "speaker.wave.3.fill").accessibilityHidden(true)
            }
        }
    }

    /// The order in which consonants are taught: pick a letter and move it earlier or later.
    private var letterOrder: some View {
        let order = app.curriculum.consonantOrder
        return VStack(alignment: .leading, spacing: 8) {
            Text(loc("settings.letterOrder")).font(theme.parent(.subheadline, .semibold)).foregroundStyle(theme.ink)
            FlowLayout(spacing: 6, lineSpacing: 6, alignment: .leading) {
                ForEach(order, id: \.self) { letter in
                    Button {
                        movingLetter = movingLetter == letter ? nil : letter
                    } label: {
                        Text(letter)
                            .font(theme.reading(20, bold: true))
                            .foregroundStyle(movingLetter == letter ? .white : theme.ink)
                            .frame(width: 40, height: 40)
                            .background(movingLetter == letter ? theme.brandDeep : theme.surfaceRaised,
                                        in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(theme.outline, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(movingLetter == letter ? .isSelected : [])
                }
            }
            HStack(spacing: 10) {
                Button {
                    move(-1)
                } label: {
                    Label(loc("settings.letterOrder.earlier"), systemImage: "arrow.left")
                }
                .disabled(movingLetter == nil)
                Button {
                    move(1)
                } label: {
                    Label(loc("settings.letterOrder.later"), systemImage: "arrow.right")
                }
                .disabled(movingLetter == nil)
                Spacer()
                Menu(loc("settings.letterOrder.presets")) {
                    Button(loc("settings.letterOrder.recommended")) { setOrder(nil) }
                    Button(loc("settings.letterOrder.alphabetical")) { setOrder(order.sorted()) }
                }
            }
            .buttonStyle(.bordered)
            .font(theme.parent(.footnote, .semibold))
            ParentText(loc("settings.letterOrder.note"), soft: true)
        }
    }

    private func move(_ step: Int) {
        var order = app.curriculum.consonantOrder
        guard let letter = movingLetter, let index = order.firstIndex(of: letter),
              order.indices.contains(index + step) else { return }
        order.swapAt(index, index + step)
        setOrder(order)
    }

    private func setOrder(_ order: [String]?) {
        app.settings.consonantOrder = order
        app.applySettings()
    }
}

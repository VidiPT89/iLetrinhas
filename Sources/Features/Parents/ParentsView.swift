import Charts
import LearningCore
import SwiftUI

/// The parents' area, behind the parental gate: progress, settings and information.
struct ParentsView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.loc) private var loc
    @State private var tab = Tab.progress

    enum Tab: String, CaseIterable, Identifiable {
        case progress, settings, about
        var id: String { rawValue }
    }

    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()
            VStack(spacing: 12) {
                HStack {
                    Text(loc("parents.title"))
                        .font(theme.parent(.title, .bold))
                        .foregroundStyle(theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button {
                        app.closeParents()
                    } label: {
                        Label(loc("parents.close"), systemImage: "xmark.circle.fill")
                            .font(theme.parent(.headline))
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("closeParents")
                }
                Picker(loc("parents.title"), selection: $tab) {
                    ForEach(Tab.allCases) { tab in
                        Text(loc("parents.tab.\(tab.rawValue)")).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("parentsTabs")

                ScrollView {
                    VStack(spacing: 16) {
                        if app.databaseFailed {
                            ParentCard(title: loc("parents.storeFailed.title"), icon: "exclamationmark.triangle.fill") {
                                ParentText(loc("parents.storeFailed.body"))
                            }
                        }
                        if !app.audio.hasPortugueseVoice {
                            ParentCard(title: loc("parents.noVoice.title"), icon: "speaker.slash.fill") {
                                ParentText(loc("settings.noVoice"))
                            }
                            .accessibilityIdentifier("noVoiceNotice")
                        }
                        switch tab {
                        case .progress: ProgressTab()
                        case .settings: SettingsTab()
                        case .about: AboutTab()
                        }
                    }
                    .font(theme.parent(.body))
                    .foregroundStyle(theme.ink)
                    .padding(.bottom, 24)
                    .frame(maxWidth: 720)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
    }
}

/// A titled block of the parents' area.
struct ParentCard<Content: View>: View {
    @Environment(\.theme) private var theme
    let title: String
    var icon: String?
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label {
                Text(title).font(theme.parent(.headline, .bold)).foregroundStyle(theme.ink)
            } icon: {
                if let icon { Image(systemName: icon).foregroundStyle(theme.accent) }
            }
            .accessibilityAddTraits(.isHeader)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(theme.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(theme.outline, lineWidth: 1))
    }
}

struct ParentText: View {
    @Environment(\.theme) private var theme
    let text: String
    var soft = false

    init(_ text: String, soft: Bool = false) {
        self.text = text
        self.soft = soft
    }

    var body: some View {
        Text(text)
            .font(theme.parent(soft ? .footnote : .body))
            .foregroundStyle(soft ? theme.inkSoft : theme.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: Progress

private struct ProgressTab: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.loc) private var loc
    @State private var selected: UUID?
    @State private var confirmingReset = false
    @State private var confirmingDelete = false

    /// A few plain lines a parent can send to a teacher. It holds the nickname and nothing else about the child.
    private func summary(of profile: ChildProfile, book: MasteryBook, hardest: [String]) -> String {
        var lines = [loc("progress.share.title", profile.nickname)]
        for world in app.curriculum.worlds {
            let share = Int((app.curriculum.progress(of: world, book: book) * 100).rounded())
            lines.append("\(loc.isEnglish ? world.titleEN : world.title): \(share)%")
        }
        if !hardest.isEmpty { lines.append(loc("progress.share.hardest", hardest.joined(separator: ", "))) }
        return lines.joined(separator: "\n")
    }

    var body: some View {
        let _ = app.progressVersion
        let profiles = app.store.profiles()
        let profile = profiles.first { $0.id == selected } ?? app.profile ?? profiles.first
        if let profile {
            if profiles.count > 1 {
                Picker(loc("progress.child"), selection: Binding(get: { profile.id }, set: { selected = $0 })) {
                    ForEach(profiles) { child in
                        Text(verbatim: "\(child.avatar) \(child.nickname)").tag(child.id)
                    }
                }
                .pickerStyle(.segmented)
            }
            let book = app.store.book(for: profile)
            let builder = InsightBuilder(library: app.library, curriculum: app.curriculum)

            ParentCard(title: loc("progress.knows", profile.nickname), icon: "sparkles") {
                let known = builder.insights(for: book).filter { !$0.isHesitation }
                ForEach(known.isEmpty ? [Insight.nothingYet] : known, id: \.self) { insight in
                    Label {
                        ParentText(sentence(for: insight))
                    } icon: {
                        Image(systemName: insight == .nothingYet ? "hourglass" : "checkmark.circle.fill")
                            .foregroundStyle(insight == .nothingYet ? theme.inkSoft : theme.success)
                    }
                }
            }
            .accessibilityIdentifier("insightsCard")

            ParentCard(title: loc("progress.worlds"), icon: "map.fill") {
                ForEach(app.curriculum.worlds) { world in
                    let share = app.curriculum.progress(of: world, book: book)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(verbatim: "\(world.emoji) \(loc.isEnglish ? world.titleEN : world.title)")
                                .font(theme.parent(.subheadline, .semibold))
                                .foregroundStyle(theme.ink)
                            Spacer()
                            Text(share, format: .percent.precision(.fractionLength(0)))
                                .font(theme.parent(.subheadline))
                                .foregroundStyle(theme.inkSoft)
                        }
                        ProgressView(value: share).tint(theme.world(world.id).main)
                    }
                    .accessibilityElement(children: .combine)
                }
            }

            let hardest = builder.hardest(in: book, limit: 6)
            ParentCard(title: loc("progress.hardest"), icon: "lifepreserver.fill") {
                if hardest.isEmpty {
                    ParentText(loc("progress.hardest.none"), soft: true)
                } else {
                    ForEach(hardest, id: \.self) { item in
                        let record = book[item]
                        HStack {
                            Text(builder.describe(item)).font(theme.parent(.body, .semibold)).foregroundStyle(theme.ink)
                            Spacer()
                            Text(loc("progress.hardest.counts", record.correctCount, record.wrongCount))
                                .font(theme.parent(.footnote))
                                .foregroundStyle(theme.inkSoft)
                        }
                    }
                    ParentText(loc("progress.hardest.tip"), soft: true)
                }
            }

            ShareLink(item: summary(of: profile, book: book, hardest: hardest.map(builder.describe))) {
                Label(loc("progress.share"), systemImage: "square.and.arrow.up")
                    .font(theme.parent(.body, .semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("shareProgress")

            usageCard(for: profile)

            ParentCard(title: loc("progress.manage"), icon: "person.crop.circle.badge.exclamationmark") {
                Button(loc("progress.reset"), role: .destructive) { confirmingReset = true }
                    .accessibilityIdentifier("resetProgress")
                    .confirmationDialog(loc("progress.reset.confirm", profile.nickname), isPresented: $confirmingReset,
                                        titleVisibility: .visible) {
                        Button(loc("progress.reset"), role: .destructive) { app.resetProgress(of: profile) }
                        Button(loc("common.cancel"), role: .cancel) {}
                    }
                Button(loc("progress.delete"), role: .destructive) { confirmingDelete = true }
                    .confirmationDialog(loc("progress.delete.confirm", profile.nickname), isPresented: $confirmingDelete,
                                        titleVisibility: .visible) {
                        Button(loc("progress.delete"), role: .destructive) {
                            selected = nil
                            app.delete(profile)
                            if app.profile == nil { app.route = .profiles }
                        }
                        Button(loc("common.cancel"), role: .cancel) {}
                    }
            }
            .font(theme.parent(.body))
        } else {
            ParentCard(title: loc("progress.noProfiles.title"), icon: "person.fill.questionmark") {
                ParentText(loc("progress.noProfiles.body"))
            }
        }
    }

    private func usageCard(for profile: ChildProfile) -> some View {
        let days = app.store.minutesPerDay(for: profile, days: 7)
        let today = days.last?.minutes ?? 0
        return ParentCard(title: loc("progress.usage"), icon: "clock.fill") {
            Chart(days, id: \.day) { entry in
                BarMark(x: .value(loc("progress.usage.day"), entry.day, unit: .day),
                        y: .value(loc("progress.usage.minutes"), entry.minutes))
                    .foregroundStyle(theme.brand)
                    .cornerRadius(5)
                if app.settings.dailyLimitMinutes > 0 {
                    RuleMark(y: .value(loc("settings.limit"), Double(app.settings.dailyLimitMinutes)))
                        .foregroundStyle(theme.inkSoft)
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow))
                }
            }
            .frame(height: 150)
            .accessibilityLabel(Text(loc("progress.usage")))
            ParentText(loc("progress.usage.today", Int(today.rounded())), soft: true)
        }
    }

    private func sentence(for insight: Insight) -> String {
        let list = ListFormatter()
        list.locale = loc.locale
        switch insight {
        case let .lettersKnown(count, total): return loc("insight.letters", count, total)
        case let .readsCases(cases): return loc("insight.cases", list.string(from: cases) ?? "")
        case let .hesitates(items): return loc("insight.hesitates", list.string(from: items) ?? "")
        case let .storiesRead(count): return loc("insight.stories", count)
        case let .tablesKnown(tables): return loc("insight.tables", list.string(from: tables.map(String.init)) ?? "")
        case let .sumsUpTo(limit): return loc("insight.sums", limit)
        case let .wordsRead(count): return loc("insight.words", count)
        case .nothingYet: return loc("insight.nothing")
        }
    }
}

private extension Insight {
    /// Doubts have their own card, so they are not listed among what the child knows.
    var isHesitation: Bool {
        if case .hesitates = self { return true }
        return false
    }
}

// MARK: About

private struct AboutTab: View {
    @Environment(AppModel.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.loc) private var loc
    @Environment(\.openURL) private var openURL

    static let website = URL(string: "https://ividi.dev/")
    static let github = URL(string: "https://github.com/VidiPT89/")
    static let privacy = URL(string: "https://github.com/VidiPT89/iLetrinhas/blob/main/docs/privacy.md")

    var body: some View {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        ParentCard(title: "iLetrinhas", icon: "textformat.abc") {
            ParentText(loc("about.tagline"))
            ParentText(loc("about.version", version), soft: true)
        }
        ParentCard(title: loc("about.author"), icon: "person.fill") {
            ParentText("Developed by David Arsénio Martins")
            link("ividi.dev", icon: "globe", url: Self.website).accessibilityIdentifier("websiteLink")
            link("github.com/VidiPT89", icon: "chevron.left.forwardslash.chevron.right", url: Self.github)
                .accessibilityIdentifier("githubLink")
        }
        ParentCard(title: loc("about.privacy"), icon: "hand.raised.fill") {
            ParentText(loc("about.privacy.body"))
            link(loc("about.privacy.link"), icon: "doc.text", url: Self.privacy)
        }
        ParentCard(title: loc("about.curriculum"), icon: "graduationcap.fill") {
            ParentText(loc("about.curriculum.body"))
        }
        ParentCard(title: loc("about.licences"), icon: "doc.plaintext") {
            ParentText(loc("about.licences.body"), soft: true)
        }
    }

    @ViewBuilder
    private func link(_ title: String, icon: String, url: URL?) -> some View {
        if let url {
            Button {
                openURL(url)
            } label: {
                Label(title, systemImage: icon).font(theme.parent(.body, .semibold))
            }
        }
    }
}

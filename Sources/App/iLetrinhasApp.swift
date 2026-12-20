import SwiftData
import SwiftUI

@main
struct ILetrinhasApp: App {
    @State private var model: AppModel
    private let container: ModelContainer

    init() {
        let options = LaunchOptions()
        let temporary = options.uiTesting || options.hostingTests
        let database = Database.makeContainer(inMemory: temporary)
        container = database.container
        var defaults = UserDefaults.standard
        if temporary, let scratch = UserDefaults(suiteName: "dev.ividi.iletrinhas.tests") {
            scratch.removePersistentDomain(forName: "dev.ividi.iletrinhas.tests")
            defaults = scratch
        }
        _model = State(initialValue: AppModel(container: database.container, databaseFailed: database.failed,
                                              options: options, settings: AppSettings(defaults: defaults)))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .modelContainer(container)
        }
    }
}

/// Decides which area is on screen and gives it its colours and language.
struct RootView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ThemedRoot()
            .preferredColorScheme(app.parentsOpen ? app.settings.parentScheme : app.settings.childScheme)
            .onChange(of: scenePhase) { _, phase in
                // Leaving the app closes the parents' area, so a child never finds it open later.
                if phase == .background { app.leftTheApp() }
            }
    }
}

private struct ThemedRoot: View {
    @Environment(AppModel.self) private var app
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let theme = app.settings.theme(for: scheme)
        ZStack {
            theme.background.ignoresSafeArea()

            switch app.route {
            case .splash:
                SplashView(hold: app.options.holdSplash) { withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.45)) { app.enterAfterSplash() } }
                    .transition(.opacity)
            case .profiles:
                ProfilesView().transition(.opacity)
            case .map:
                MapView().transition(.opacity)
            }

            if let session = app.session {
                SessionView(session: session)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                    .zIndex(2)
            }
            if app.albumOpen {
                StickerAlbumView()
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                    .zIndex(3)
            }
            if app.parentsOpen {
                ParentsView()
                    .transition(reduceMotion ? .opacity : .move(edge: .trailing))
                    .zIndex(4)
            }
            if app.gateOpen {
                ParentalGateView(onPass: { app.gatePassed() }, onCancel: { app.gateOpen = false })
                .transition(.opacity)
                .zIndex(5)
            }
        }
        .animation(reduceMotion ? nil : Theme.spring, value: app.session == nil)
        .animation(reduceMotion ? nil : Theme.spring, value: app.albumOpen)
        .animation(reduceMotion ? nil : Theme.spring, value: app.parentsOpen)
        .animation(reduceMotion ? nil : Theme.gentle, value: app.gateOpen)
        .animation(reduceMotion ? nil : Theme.gentle, value: app.route)
        .environment(\.theme, theme)
        .environment(\.loc, app.localizer)
        .environment(\.locale, app.localizer.locale)
        .tint(theme.accent)
    }
}

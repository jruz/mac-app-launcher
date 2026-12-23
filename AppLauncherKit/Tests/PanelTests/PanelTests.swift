import AppKit
import AppLauncherKit
import AppLauncherUI
import Testing

@MainActor
@Suite(.serialized)
final class PanelTests {
    private static let calculator = app(named: "Calculator")
    private static let calendar = app(named: "Calendar")

    private var dismissals = 0

    private static func app(named name: String) -> InstalledApp {
        let url = URL(filePath: "/System/Applications/\(name).app")
        return InstalledApp(url: url, name: name)
    }

    private func openPanel(
        launch: @escaping @Sendable (InstalledApp) async throws(AppOpenerError) -> Void
    ) async throws -> (HiddenPanel, LauncherStore) {
        let apps = [Self.calculator, Self.calendar]
        let actions = LauncherActions(loadApps: { apps }, launch: launch, openShortcutSettings: {})
        let store = makeStore(actions: actions)
        let panel = HiddenPanel(store: store)
        store.send(.opened)
        try await panel.focus()
        return (panel, store)
    }

    private func openSetup(
        openShortcutSettings: @escaping @Sendable () async throws(ShortcutSettingsError) -> Void
    ) -> (HiddenPanel, LauncherStore) {
        let actions = LauncherActions(
            loadApps: { [] },
            launch: { _ in },
            openShortcutSettings: openShortcutSettings
        )
        let store = makeStore(actions: actions)
        store.report(.shortcutBlocked)
        store.send(.opened)
        let panel = HiddenPanel(store: store)
        panel.layoutIfNeeded()
        return (panel, store)
    }

    private func makeStore(actions: LauncherActions) -> LauncherStore {
        _ = NSApplication.shared
        return LauncherStore(actions: actions) { [unowned self] in dismissals += 1 }
    }

    @Test
    func typesSelectsAndLaunches() async throws {
        let (launches, continuation) = AsyncStream.makeStream(of: InstalledApp.self)
        let (panel, store) = try await openPanel { app in continuation.yield(app) }

        try panel.type("cal")
        try await waitUntil { store.state.matches.count == 2 }
        #expect(store.state.selection == Self.calculator)
        try panel.press(.downArrow)
        #expect(store.state.selection == Self.calendar)
        try panel.press(.upArrow)
        #expect(store.state.selection == Self.calculator)
        try panel.press(.downArrow)
        try panel.press(.enter)

        var iterator = launches.makeAsyncIterator()
        let launched = await iterator.next()
        #expect(launched == Self.calendar)
        try await waitUntil { self.dismissals == 1 }
        #expect(!panel.isVisible)
    }

    @Test
    func closesWithEscape() async throws {
        let (panel, _) = try await openPanel { _ in }
        try panel.press(.escape)
        try await waitUntil { self.dismissals == 1 }
    }

    @Test
    func opensSettingsFromTheShortcutSetup() async throws {
        let (requests, continuation) = AsyncStream.makeStream(of: Void.self)
        let (panel, _) = openSetup { continuation.yield() }
        try panel.press(.enter)
        var iterator = requests.makeAsyncIterator()
        let request: Void? = await iterator.next()
        #expect(request != nil)
    }

    @Test
    func closesTheShortcutSetupWithEscape() async throws {
        let (panel, _) = openSetup {}
        try panel.press(.escape)
        try await waitUntil { self.dismissals == 1 }
    }

    @Test
    func keepsTheShortcutSetupWhenSettingsCannotOpen() async throws {
        let error = ShortcutSettingsError.invalidAddress("broken")
        let (panel, store) = openSetup { () throws(ShortcutSettingsError) in throw error }
        try panel.press(.enter)
        let failed = LauncherScreen.shortcutSetup(failure: error.localizedDescription)
        try await waitUntil { store.state.screen == failed }
        #expect(dismissals == 0)
    }

    @Test
    func focusesTheSearchWhenTheShortcutIsFreed() async throws {
        let (panel, store) = openSetup {}
        store.setUp(.shortcutFreed)
        try await waitUntil { panel.firstResponder is NSText }
    }

    @Test
    func staysOpenWhenTheLaunchFails() async throws {
        let (panel, store) = try await openPanel { app throws(AppOpenerError) in
            let reason = CocoaError(.executableNotLoadable)
            throw .launchFailed(app, underlying: reason)
        }
        try panel.type("calc")
        try await waitUntil { store.state.selection == Self.calculator }
        try panel.press(.enter)
        try await waitUntil { store.state.notice != .launching(Self.calculator) }
        guard case .failure = store.state.notice else {
            Issue.record("Expected a failure notice")
            return
        }
        #expect(dismissals == 0)
    }
}

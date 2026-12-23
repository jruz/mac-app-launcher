import AppLauncherKit
import Foundation
import Testing

struct LauncherStateTests {
    private let calculator = app(named: "Calculator")
    private let calendar = app(named: "Calendar")
    private let searchCal = LauncherEvent.queryChanged("cal")
    private let selectNext = LauncherEvent.selectionMoved(.next)
    private let selectPrevious = LauncherEvent.selectionMoved(.previous)

    private static func app(named name: String) -> InstalledApp {
        let url = URL(filePath: "/Apps/\(name).app")
        return InstalledApp(url: url, name: name)
    }

    private func loadedState() -> LauncherState {
        let loaded = LauncherEvent.catalogLoaded([calculator, calendar])
        var state = LauncherState()
        _ = state.receive(loaded)
        return state
    }

    @Test
    func showsNoResultsForAnEmptyQuery() {
        let state = loadedState()
        #expect(state.matches.isEmpty)
        #expect(state.notice == nil)
    }

    @Test
    func movesTheSelectionWithinTheResults() {
        var state = loadedState()
        _ = state.receive(searchCal)
        #expect(state.selection == calculator)
        _ = state.receive(selectPrevious)
        #expect(state.selection == calculator)
        _ = state.receive(selectNext)
        #expect(state.selection == calendar)
        _ = state.receive(selectNext)
        #expect(state.selection == calendar)
        _ = state.receive(selectPrevious)
        #expect(state.selection == calculator)
    }

    @Test
    func keepsTheSelectionWhenTheSameQueryIsCommitted() {
        var state = loadedState()
        _ = state.receive(searchCal)
        _ = state.receive(selectNext)
        _ = state.receive(searchCal)
        #expect(state.selection == calendar)
    }

    @Test
    func dismissesOnlyAfterTheLaunchSucceeds() {
        var state = loadedState()
        _ = state.receive(searchCal)
        let firstSubmit = state.receive(.submitted)
        let launching = state.notice
        let secondSubmit = state.receive(.submitted)
        let finished = state.receive(.launchSucceeded)
        let launch = LauncherEffect.launch(calculator)
        let notice = LauncherNotice.launching(calculator)
        #expect(firstSubmit == launch)
        #expect(launching == notice)
        #expect(secondSubmit == nil)
        #expect(finished == .dismiss)
    }

    @Test
    func keepsThePanelOpenWhenTheLaunchFails() {
        let click = LauncherEvent.clicked(calendar)
        let damaged = LauncherFailure.launch(message: "Damaged")
        let failure = LauncherEvent.failed(damaged)
        let notice = LauncherNotice.failure(message: "Damaged")
        var state = loadedState()
        _ = state.receive(searchCal)
        _ = state.receive(click)
        let effect = state.receive(failure)
        #expect(effect == nil)
        #expect(state.notice == notice)
        #expect(state.selection == calendar)
    }

    @Test
    func reportsMissingMatches() {
        let search = LauncherEvent.queryChanged("zzz")
        var state = loadedState()
        _ = state.receive(search)
        #expect(state.notice == .noMatches)
    }

    @Test
    func reportsCatalogFailures() {
        let unreadable = LauncherFailure.catalog(message: "Unreadable")
        let failure = LauncherEvent.failed(unreadable)
        let notice = LauncherNotice.failure(message: "Unreadable")
        var state = LauncherState()
        _ = state.receive(failure)
        #expect(state.notice == notice)
    }

    @Test
    func reportsAnUnavailableShortcutUntilItIsRegistered() {
        let taken = LauncherFailure.shortcut(message: "Taken")
        let failure = LauncherEvent.failed(taken)
        let notice = LauncherNotice.failure(message: "Taken")
        var state = loadedState()
        _ = state.receive(failure)
        #expect(state.notice == notice)
        _ = state.receive(searchCal)
        #expect(state.notice == nil)
        _ = state.receive(.opened)
        #expect(state.notice == notice)
        let registered = LauncherEvent.setup(.shortcutRegistered)
        _ = state.receive(registered)
        #expect(state.notice == nil)
    }

    @Test
    func guidesTheUserUntilTheShortcutIsFree() {
        let blocked = LauncherEvent.failed(.shortcutBlocked)
        let openSettings = LauncherEvent.setup(.settingsRequested)
        let freed = LauncherEvent.setup(.shortcutFreed)
        var state = loadedState()
        _ = state.receive(blocked)
        let setup = LauncherScreen.shortcutSetup(failure: nil)
        #expect(state.screen == setup)
        _ = state.receive(.dismissed)
        _ = state.receive(.opened)
        #expect(state.screen == setup)
        let effect = state.receive(openSettings)
        #expect(effect == .openShortcutSettings)
        _ = state.receive(freed)
        _ = state.receive(.opened)
        #expect(state.screen == .search)
        #expect(state.notice == .shortcutReady)
        _ = state.receive(.dismissed)
        #expect(state.notice == nil)
    }

    @Test
    func returnsToTheSetupWhenTheShortcutIsTakenBack() {
        let registered = LauncherEvent.setup(.shortcutRegistered)
        let blocked = LauncherEvent.failed(.shortcutBlocked)
        let setup = LauncherScreen.shortcutSetup(failure: nil)
        var state = loadedState()
        _ = state.receive(registered)
        #expect(state.screen == .search)
        _ = state.receive(blocked)
        #expect(state.screen == setup)
    }

    @Test
    func reportsALoginItemFailureBeforeSearching() {
        let denied = LauncherFailure.loginItem(message: "Denied")
        let failure = LauncherEvent.failed(denied)
        let notice = LauncherNotice.failure(message: "Denied")
        var state = loadedState()
        _ = state.receive(failure)
        #expect(state.notice == notice)
        _ = state.receive(searchCal)
        #expect(state.notice == nil)
    }

    @Test
    func clearsThePreviousSearchWhenReopened() {
        var state = loadedState()
        _ = state.receive(searchCal)
        let effect = state.receive(.opened)
        #expect(effect == .loadCatalog)
        #expect(state.query.isEmpty)
        #expect(state.matches.isEmpty)
    }
}

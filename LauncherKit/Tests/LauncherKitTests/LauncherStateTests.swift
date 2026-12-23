import Foundation
import LauncherKit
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
        let failure = LauncherEvent.launchFailed(message: "Damaged")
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
        let failure = LauncherEvent.catalogFailed(message: "Unreadable")
        let notice = LauncherNotice.failure(message: "Unreadable")
        var state = LauncherState()
        _ = state.receive(failure)
        #expect(state.notice == notice)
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

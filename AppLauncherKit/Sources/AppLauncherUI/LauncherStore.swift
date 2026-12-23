import AppLauncherKit
import Observation

@MainActor
@Observable
public final class LauncherStore {
    public private(set) var state = LauncherState()
    private let actions: LauncherActions
    private let dismiss: @MainActor () -> Void

    public init(actions: LauncherActions, dismiss: @escaping @MainActor () -> Void) {
        self.actions = actions
        self.dismiss = dismiss
    }

    public func send(_ event: LauncherEvent) {
        if let effect = state.receive(event) {
            run(effect)
        }
    }

    public func report(_ failure: LauncherFailure) {
        let failed = LauncherEvent.failed(failure)
        send(failed)
    }

    public func setUp(_ event: SetupEvent) {
        let setup = LauncherEvent.setup(event)
        send(setup)
    }

    private func run(_ effect: LauncherEffect) {
        switch effect {
        case .loadCatalog:
            Task { await loadCatalog() }
        case let .launch(app):
            Task { await launch(app) }
        case .openShortcutSettings:
            Task { await openShortcutSettings() }
        case .dismiss:
            dismiss()
        }
    }

    private func loadCatalog() async {
        do {
            let apps = try await actions.loadApps()
            let loaded = LauncherEvent.catalogLoaded(apps)
            send(loaded)
        } catch {
            let failure = LauncherFailure.catalog(message: error.localizedDescription)
            report(failure)
        }
    }

    private func openShortcutSettings() async {
        do {
            try await actions.openShortcutSettings()
        } catch {
            let failure = LauncherFailure.shortcutSettings(message: error.localizedDescription)
            report(failure)
        }
    }

    private func launch(_ app: InstalledApp) async {
        do {
            try await actions.launch(app)
            send(.launchSucceeded)
        } catch {
            let failure = LauncherFailure.launch(message: error.localizedDescription)
            report(failure)
        }
    }
}

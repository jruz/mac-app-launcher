import LauncherKit
import Observation

@MainActor
@Observable
final class LauncherStore {
    private(set) var state = LauncherState()
    private let dismiss: @MainActor () -> Void

    init(dismiss: @escaping @MainActor () -> Void) {
        self.dismiss = dismiss
    }

    func send(_ event: LauncherEvent) {
        if let effect = state.receive(event) { run(effect) }
    }

    private func run(_ effect: LauncherEffect) {
        switch effect {
        case .loadCatalog:
            Task { await loadCatalog() }
        case let .launch(app):
            Task { await launch(app) }
        case .dismiss:
            dismiss()
        }
    }

    private func loadCatalog() async {
        do {
            let apps = try await Self.installedApps()
            let loaded = LauncherEvent.catalogLoaded(apps)
            send(loaded)
        } catch {
            let failed = LauncherEvent.catalogFailed(message: error.localizedDescription)
            send(failed)
        }
    }

    private func launch(_ app: InstalledApp) async {
        do {
            try await AppLauncher.launch(app)
            send(.launchSucceeded)
        } catch {
            let failed = LauncherEvent.launchFailed(message: error.localizedDescription)
            send(failed)
        }
    }

    @concurrent
    private nonisolated static func installedApps() async throws(AppCatalogError) -> [InstalledApp] {
        try AppCatalog.installed()
    }
}

import AppKit
import AppLauncherKit

enum AppOpener {
    static func open(_ app: InstalledApp) async throws(AppOpenerError) {
        do {
            let configuration = NSWorkspace.OpenConfiguration()
            _ = try await NSWorkspace.shared.openApplication(at: app.url, configuration: configuration)
        } catch {
            throw .launchFailed(app, underlying: error)
        }
    }
}

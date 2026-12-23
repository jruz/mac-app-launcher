import AppKit
import LauncherKit

enum AppLauncher {
    static func launch(_ app: InstalledApp) async throws(AppLauncherError) {
        do {
            let configuration = NSWorkspace.OpenConfiguration()
            _ = try await NSWorkspace.shared.openApplication(at: app.url, configuration: configuration)
        } catch {
            throw .launchFailed(app, underlying: error)
        }
    }
}

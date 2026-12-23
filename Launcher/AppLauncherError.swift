import Foundation
import LauncherKit

enum AppLauncherError: LocalizedError {
    case launchFailed(InstalledApp, underlying: any Error)

    var errorDescription: String? {
        switch self {
        case let .launchFailed(app, underlying):
            "Could not open \(app.name): \(underlying.localizedDescription)"
        }
    }
}

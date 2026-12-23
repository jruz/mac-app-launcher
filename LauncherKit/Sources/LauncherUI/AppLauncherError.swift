import Foundation
import LauncherKit

public enum AppLauncherError: LocalizedError {
    case launchFailed(InstalledApp, underlying: any Error)

    public var errorDescription: String? {
        switch self {
        case let .launchFailed(app, underlying):
            "Could not open \(app.name): \(underlying.localizedDescription)"
        }
    }
}

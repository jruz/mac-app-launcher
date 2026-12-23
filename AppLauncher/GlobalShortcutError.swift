import AppLauncherKit
import Foundation

enum GlobalShortcutError: LocalizedError {
    case usedBySystem
    case usedByAnotherApp
    case system(OSStatus)

    var failure: LauncherFailure {
        switch self {
        case .usedBySystem:
            .shortcutBlocked
        case .usedByAnotherApp, .system:
            .shortcut(message: localizedDescription)
        }
    }

    var errorDescription: String? {
        switch self {
        case .usedBySystem:
            "Command-Space is used by macOS."
        case .usedByAnotherApp:
            "Command-Space is used by another app."
        case let .system(status):
            "Could not register Command-Space (error \(status))."
        }
    }
}

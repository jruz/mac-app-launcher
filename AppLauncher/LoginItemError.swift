import Foundation

enum LoginItemError: LocalizedError {
    case registrationFailed(underlying: any Error)

    var errorDescription: String? {
        switch self {
        case let .registrationFailed(underlying):
            "Could not start App Launcher at login: \(underlying.localizedDescription)"
        }
    }
}

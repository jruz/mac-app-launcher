import Foundation

public enum ShortcutSettingsError: LocalizedError {
    case invalidAddress(String)
    case openFailed(underlying: any Error)

    public var errorDescription: String? {
        switch self {
        case let .invalidAddress(address):
            "Could not open Keyboard Settings at \(address)."
        case let .openFailed(underlying):
            "Could not open Keyboard Settings: \(underlying.localizedDescription)"
        }
    }
}

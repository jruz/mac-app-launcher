import Foundation

public enum AppCatalogError: LocalizedError {
    case homeFolderNotFound
    case unreadableFolder(URL, underlying: any Error)

    public var errorDescription: String? {
        switch self {
        case .homeFolderNotFound:
            "Could not find your home folder."
        case let .unreadableFolder(folder, underlying):
            "Could not read \(folder.path(percentEncoded: false)): \(underlying.localizedDescription)"
        }
    }
}

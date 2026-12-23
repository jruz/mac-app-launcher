import Foundation

public struct InstalledApp: Sendable, Hashable, Identifiable {
    public let url: URL
    public let name: String

    public var id: URL {
        url
    }

    public init(url: URL, name: String) {
        self.url = url
        self.name = name
    }
}

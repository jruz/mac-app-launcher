import AppKit

enum ShortcutSettings {
    private static let address = "x-apple.systempreferences:com.apple.Keyboard-Settings.extension?Spotlight"

    static func open() async throws(ShortcutSettingsError) {
        guard let page = URL(string: address) else { throw .invalidAddress(address) }
        do {
            let configuration = NSWorkspace.OpenConfiguration()
            _ = try await NSWorkspace.shared.open(page, configuration: configuration)
        } catch {
            throw .openFailed(underlying: error)
        }
    }
}

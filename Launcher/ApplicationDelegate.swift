import AppKit

@MainActor
final class ApplicationDelegate: NSObject, NSApplicationDelegate {
    private let panelController = PanelController()

    func applicationDidFinishLaunching(_: Notification) {
        panelController.open()
    }

    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        panelController.open()
        return false
    }
}

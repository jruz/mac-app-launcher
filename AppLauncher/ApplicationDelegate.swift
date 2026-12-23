import AppKit

@MainActor
final class ApplicationDelegate: NSObject, NSApplicationDelegate {
    private static let settingsIdentifier = "com.apple.systempreferences"

    private let panelController = PanelController()
    private lazy var shortcut = GlobalShortcut { [weak self] in self?.shortcutPressed() }

    func applicationDidFinishLaunching(_: Notification) {
        let startedAtLogin = LoginItem.startedApp
        let isRegistered = registerShortcut()
        registerLoginItem()
        watchSettings()
        if startedAtLogin, isRegistered {
            return
        }
        panelController.open()
    }

    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        _ = registerShortcut()
        panelController.open()
        return false
    }

    private func watchSettings() {
        let names = [NSWorkspace.didDeactivateApplicationNotification, NSWorkspace.didTerminateApplicationNotification]
        for name in names {
            NSWorkspace.shared.notificationCenter.addObserver(
                self,
                selector: #selector(appLeft),
                name: name,
                object: nil
            )
        }
    }

    @objc private func appLeft(_ notification: Notification) {
        let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
        if app?.bundleIdentifier != Self.settingsIdentifier {
            return
        }
        let wasRegistered = shortcut.isRegistered
        let isRegistered = registerShortcut()
        if isRegistered, !wasRegistered {
            announceShortcut()
        }
    }

    private func shortcutPressed() {
        _ = registerShortcut()
        panelController.toggle()
    }

    private func announceShortcut() {
        panelController.setUp(.shortcutFreed)
        panelController.open()
    }

    private func registerLoginItem() {
        do {
            try LoginItem.registerOnFirstOpen()
        } catch {
            panelController.loginItemFailed(error)
        }
    }

    private func registerShortcut() -> Bool {
        do {
            try shortcut.register()
            panelController.setUp(.shortcutRegistered)
            return true
        } catch {
            panelController.shortcutFailed(error)
            return false
        }
    }
}

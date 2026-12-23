import AppKit
import AppLauncherKit
import AppLauncherUI

@MainActor
final class PanelController: NSObject, NSWindowDelegate {
    private var panel: LauncherPanel?
    private lazy var store = LauncherStore(actions: .system) { [weak self] in self?.close() }

    func toggle() {
        if panel == nil {
            open()
        } else {
            store.send(.dismissed)
        }
    }

    func open() {
        if let panel {
            return panel.makeKeyAndOrderFront(nil)
        }
        store.send(.opened)
        let opened = LauncherPanel(store: store)
        opened.delegate = self
        screenWithPointer().map(opened.move)
        opened.layoutIfNeeded()
        NSApp.unhideWithoutActivation()
        opened.makeKeyAndOrderFront(nil)
        panel = opened
    }

    func setUp(_ event: SetupEvent) {
        store.setUp(event)
    }

    func shortcutFailed(_ error: GlobalShortcutError) {
        store.report(error.failure)
    }

    func loginItemFailed(_ error: LoginItemError) {
        let failure = LauncherFailure.loginItem(message: error.localizedDescription)
        store.report(failure)
    }

    func windowDidResignKey(_: Notification) {
        store.send(.dismissed)
    }

    private func screenWithPointer() -> NSScreen? {
        let pointer = NSEvent.mouseLocation
        return NSScreen.screens.first { NSMouseInRect(pointer, $0.frame, false) }
    }

    private func close() {
        let closing = panel
        panel = nil
        closing?.close()
        if NSApp.isActive {
            NSApp.hide(nil)
        }
    }
}

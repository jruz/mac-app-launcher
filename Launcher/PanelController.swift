import AppKit

@MainActor
final class PanelController: NSObject, NSWindowDelegate {
    private var panel: LauncherPanel?
    private lazy var store = LauncherStore { [weak self] in self?.close() }

    func open() {
        if let panel { return panel.makeKeyAndOrderFront(nil) }
        store.send(.opened)
        let content = LauncherView(store: store)
        let opened = LauncherPanel(content: content)
        opened.delegate = self
        opened.center()
        opened.layoutIfNeeded()
        opened.makeKeyAndOrderFront(nil)
        panel = opened
    }

    func windowDidResignKey(_: Notification) {
        store.send(.dismissed)
    }

    private func close() {
        let closing = panel
        panel = nil
        closing?.close()
    }
}

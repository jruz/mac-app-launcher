import AppKit
import SwiftUI

open class LauncherPanel: NSPanel {
    override public var canBecomeKey: Bool {
        true
    }

    public init(store: LauncherStore) {
        let frame = NSRect(x: 0, y: 0, width: 720, height: 560)
        let content = LauncherView(store: store)
        super.init(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        backgroundColor = .clear
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        contentView = NSHostingView(rootView: content)
        hasShadow = false
        hidesOnDeactivate = false
        isOpaque = false
        isReleasedWhenClosed = false
        level = .floating
        title = "App Launcher"
    }

    public func move(to screen: NSScreen) {
        let area = screen.visibleFrame
        let left = area.midX - frame.width / 2
        let top = area.maxY - area.height * 0.2
        let corner = NSPoint(x: left, y: top)
        setFrameTopLeftPoint(corner)
    }
}

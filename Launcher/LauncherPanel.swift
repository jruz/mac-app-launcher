import AppKit
import SwiftUI

final class LauncherPanel: NSPanel {
    override var canBecomeKey: Bool {
        true
    }

    init(content: some View) {
        let frame = NSRect(x: 0, y: 0, width: 720, height: 560)
        super.init(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        backgroundColor = .clear
        contentView = NSHostingView(rootView: content)
        hasShadow = false
        isOpaque = false
        isReleasedWhenClosed = false
        level = .floating
        title = "Launcher"
    }
}

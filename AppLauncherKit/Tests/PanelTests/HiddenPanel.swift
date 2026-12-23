import AppKit
import AppLauncherUI

@MainActor
final class HiddenPanel: LauncherPanel {
    enum Key: UInt16 {
        case enter = 36
        case escape = 53
        case downArrow = 125
        case upArrow = 126

        var characters: String {
            switch self {
            case .enter: "\r"
            case .escape: "\u{1B}"
            case .downArrow: "\u{F701}"
            case .upArrow: "\u{F700}"
            }
        }
    }

    override var isKeyWindow: Bool {
        true
    }

    func focus() async throws {
        layoutIfNeeded()
        NotificationCenter.default.post(name: NSWindow.didBecomeKeyNotification, object: self)
        try await waitUntil { self.firstResponder is NSText }
    }

    func type(_ text: String) throws {
        for character in text {
            let characters = String(character)
            try press(characters, code: 0)
        }
    }

    func press(_ key: Key) throws {
        try press(key.characters, code: key.rawValue)
    }

    private func press(_ characters: String, code: UInt16) throws {
        for type in [NSEvent.EventType.keyDown, .keyUp] {
            let event = NSEvent.keyEvent(
                with: type,
                location: .zero,
                modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: windowNumber,
                context: nil,
                characters: characters,
                charactersIgnoringModifiers: characters,
                isARepeat: false,
                keyCode: code
            )
            guard let event else { throw HiddenPanelError.invalidKey(characters) }
            sendEvent(event)
        }
    }
}

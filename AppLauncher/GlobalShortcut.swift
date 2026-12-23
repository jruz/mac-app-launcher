import Carbon.HIToolbox
import Foundation

@MainActor
final class GlobalShortcut {
    private static let keyCode = kVK_Space
    private static let modifiers = cmdKey
    private static let signature: OSType = 0x4C41_554E

    private let action: @MainActor () -> Void
    private var handler: EventHandlerRef?
    private var hotKey: EventHotKeyRef?

    init(action: @escaping @MainActor () -> Void) {
        self.action = action
    }

    var isRegistered: Bool {
        hotKey != nil
    }

    func register() throws(GlobalShortcutError) {
        if try Self.isUsedBySystem() {
            if let hotKey {
                try unregister(hotKey)
            }
            throw .usedBySystem
        }
        if isRegistered {
            return
        }
        if handler == nil {
            try installHandler()
        }
        try registerHotKey()
    }

    private static func isUsedBySystem() throws(GlobalShortcutError) -> Bool {
        var shortcuts: Unmanaged<CFArray>?
        let status = CopySymbolicHotKeys(&shortcuts)
        guard status == noErr, let entries = shortcuts?.takeRetainedValue() as? [[String: Any]] else {
            throw .system(status)
        }
        return entries.contains(where: matches)
    }

    private static func matches(_ entry: [String: Any]) -> Bool {
        entry[kHISymbolicHotKeyEnabled] as? Bool == true
            && entry[kHISymbolicHotKeyCode] as? Int == keyCode
            && entry[kHISymbolicHotKeyModifiers] as? Int == modifiers
    }

    private func installHandler() throws(GlobalShortcutError) {
        let eventClass = OSType(kEventClassKeyboard)
        let eventKind = UInt32(kEventHotKeyPressed)
        var pressed = EventTypeSpec(eventClass: eventClass, eventKind: eventKind)
        let target = GetApplicationEventTarget()
        let context = Unmanaged.passUnretained(self).toOpaque()
        let status = InstallEventHandler(target, { _, _, context in
            guard let context else { return OSStatus(eventNotHandledErr) }
            let shortcut = Unmanaged<GlobalShortcut>.fromOpaque(context).takeUnretainedValue()
            MainActor.assumeIsolated { shortcut.action() }
            return noErr
        }, 1, &pressed, context, &handler)
        if status != noErr {
            throw .system(status)
        }
    }

    private func unregister(_ registered: EventHotKeyRef) throws(GlobalShortcutError) {
        let status = UnregisterEventHotKey(registered)
        if status != noErr {
            throw .system(status)
        }
        hotKey = nil
    }

    private func registerHotKey() throws(GlobalShortcutError) {
        let identifier = EventHotKeyID(signature: Self.signature, id: 1)
        let keyCode = UInt32(Self.keyCode)
        let modifiers = UInt32(Self.modifiers)
        let target = GetApplicationEventTarget()
        let options = OptionBits(kEventHotKeyExclusive)
        let status = RegisterEventHotKey(keyCode, modifiers, identifier, target, options, &hotKey)
        if status == eventHotKeyExistsErr {
            throw .usedByAnotherApp
        }
        if status != noErr {
            throw .system(status)
        }
    }
}

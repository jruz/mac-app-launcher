import AppKit
import ServiceManagement

@MainActor
enum LoginItem {
    private static let registeredKey = "loginItemRegistered"

    static var startedApp: Bool {
        let event = NSAppleEventManager.shared().currentAppleEvent
        let reason = event?.paramDescriptor(forKeyword: keyAEPropData)
        return reason?.enumCodeValue == keyAELaunchedAsLogInItem
    }

    static func registerOnFirstOpen() throws(LoginItemError) {
        let isRegistered = UserDefaults.standard.bool(forKey: registeredKey)
        if isRegistered || !isInstalled {
            return
        }
        do {
            try SMAppService.mainApp.register()
        } catch {
            throw .registrationFailed(underlying: error)
        }
        UserDefaults.standard.set(true, forKey: registeredKey)
    }

    private static var isInstalled: Bool {
        Bundle.main.bundleURL.path(percentEncoded: false).hasPrefix("/Applications/")
    }
}

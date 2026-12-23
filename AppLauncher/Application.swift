import SwiftUI

@main
struct Application: App {
    @NSApplicationDelegateAdaptor private var delegate: ApplicationDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
        .commands {
            CommandGroup(replacing: .appSettings) {}
        }
    }
}

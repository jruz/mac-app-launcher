import LauncherKit
import SwiftUI

@main
struct Application: App {
    var body: some Scene {
        WindowGroup {
            Text(Greeting.message)
                .font(.title)
                .frame(minWidth: 360, minHeight: 200)
        }
    }
}

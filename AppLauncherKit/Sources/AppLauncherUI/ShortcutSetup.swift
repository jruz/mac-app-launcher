import SwiftUI

struct ShortcutSetup: View {
    private static let iconFont = Font.system(size: 52)

    let failure: String?
    let openSettings: () -> Void
    let close: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 24) {
            Image(systemName: "keyboard.fill")
                .font(Self.iconFont)
                .foregroundStyle(.primary)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 20) {
                instructions
                if let failure {
                    Label(failure, systemImage: "exclamationmark.triangle.fill").foregroundStyle(.red)
                }
                buttons
            }
        }
        .padding(32)
    }

    private var instructions: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Command-Space still opens the default Apple Spotlight")
                .font(.title)
                .bold()
            Text("Turn off “Show Spotlight search” in Settings.")
                .font(.title3)
        }
    }

    private var buttons: some View {
        HStack(spacing: 12) {
            Spacer()
            Button("Not Now", action: close)
                .keyboardShortcut(.cancelAction)
                .accessibilityIdentifier("shortcut-later")
            Button("Open Settings…", action: openSettings)
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
                .accessibilityIdentifier("shortcut-settings")
        }
        .controlSize(.large)
    }
}

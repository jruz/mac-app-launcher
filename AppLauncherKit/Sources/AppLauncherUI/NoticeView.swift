import AppLauncherKit
import SwiftUI

struct NoticeView: View {
    let notice: LauncherNotice

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
    }

    @ViewBuilder private var content: some View {
        switch notice {
        case .loading:
            Text("Finding apps…").foregroundStyle(.secondary)
        case .noMatches:
            Text("No matching apps").foregroundStyle(.secondary)
        case let .launching(app):
            Text("Opening \(app.name)…").foregroundStyle(.secondary)
        case .shortcutReady:
            Label {
                Text("Command-Space now opens App Launcher")
            } icon: {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
            }
        case let .failure(message):
            Label(message, systemImage: "exclamationmark.triangle.fill").foregroundStyle(.red)
        }
    }
}

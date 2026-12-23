import AppLauncherKit
import SwiftUI

struct ResultList: View {
    private static let rowHeight: CGFloat = 44
    private static let visibleRows = 8

    let store: LauncherStore

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(store.state.matches, content: row)
                }
            }
            .frame(height: height)
            .padding(8)
            .onChange(of: store.state.selection) { _, selection in
                proxy.scrollTo(selection?.id)
            }
        }
    }

    private var height: CGFloat {
        let rows = min(store.state.matches.count, Self.visibleRows)
        return CGFloat(rows) * Self.rowHeight
    }

    private func row(for app: InstalledApp) -> some View {
        Button { click(app) } label: {
            ResultRow(app: app, isSelected: app == store.state.selection)
                .frame(height: Self.rowHeight)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("result")
        .accessibilityLabel(app.name)
        .accessibilityAddTraits(app == store.state.selection ? .isSelected : [])
    }

    private func click(_ app: InstalledApp) {
        let clicked = LauncherEvent.clicked(app)
        store.send(clicked)
    }
}

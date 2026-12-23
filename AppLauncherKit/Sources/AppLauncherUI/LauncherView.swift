import SwiftUI

struct LauncherView: View {
    private static let shape = RoundedRectangle(cornerRadius: 26)

    let store: LauncherStore

    var body: some View {
        screen
            .frame(width: 640)
            .glassEffect(.regular, in: Self.shape)
            .padding(40)
            .frame(maxHeight: .infinity, alignment: .top)
    }

    @ViewBuilder private var screen: some View {
        switch store.state.screen {
        case .search:
            SearchView(store: store)
        case let .shortcutSetup(failure):
            ShortcutSetup(
                failure: failure,
                openSettings: { store.setUp(.settingsRequested) },
                close: { store.send(.dismissed) }
            )
        }
    }
}

import LauncherKit
import SwiftUI

struct LauncherView: View {
    private static let shape = RoundedRectangle(cornerRadius: 26)
    private static let becameKey = NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)

    let store: LauncherStore
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            searchField
            if !store.state.matches.isEmpty {
                Divider()
                ResultList(store: store)
            }
            if let notice = store.state.notice {
                Divider()
                NoticeView(notice: notice)
            }
        }
        .frame(width: 640)
        .glassEffect(.regular, in: Self.shape)
        .padding(40)
        .frame(maxHeight: .infinity, alignment: .top)
        .onReceive(Self.becameKey) { _ in isSearchFocused = true }
        .onExitCommand { store.send(.dismissed) }
    }

    private var searchField: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            TextField("Search apps", text: query)
                .textFieldStyle(.plain)
                .focused($isSearchFocused)
                .onKeyPress(.upArrow) { moveSelection(.previous) }
                .onKeyPress(.downArrow) { moveSelection(.next) }
                .onSubmit { store.send(.submitted) }
                .accessibilityIdentifier("search")
        }
        .font(.title)
        .padding(.horizontal, 20)
        .frame(height: 56)
    }

    private var query: Binding<String> {
        Binding(
            get: { store.state.query },
            set: changeQuery
        )
    }

    private func changeQuery(to text: String) {
        let changed = LauncherEvent.queryChanged(text)
        store.send(changed)
    }

    private func moveSelection(_ direction: SelectionDirection) -> KeyPress.Result {
        let moved = LauncherEvent.selectionMoved(direction)
        store.send(moved)
        return .handled
    }
}

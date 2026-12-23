public struct LauncherState: Sendable {
    private enum Catalog {
        case loading
        case ready([InstalledApp])
        case failed(message: String)
    }

    private enum Launch {
        case idle
        case running(InstalledApp)
        case failed(message: String)
    }

    public private(set) var query = ""
    public private(set) var matches: [InstalledApp] = []
    public private(set) var selection: InstalledApp?
    private var catalog = Catalog.loading
    private var launch = Launch.idle

    public init() {}

    public var notice: LauncherNotice? {
        switch (launch, catalog) {
        case let (.failed(message), _), let (.idle, .failed(message)):
            .failure(message: message)
        case let (.running(app), _):
            .launching(app)
        case (.idle, .loading):
            query.isEmpty ? nil : .loading
        case (.idle, .ready):
            query.isEmpty || !matches.isEmpty ? nil : .noMatches
        }
    }

    public mutating func receive(_ event: LauncherEvent) -> LauncherEffect? {
        switch event {
        case .opened:
            return open()
        case let .catalogLoaded(apps):
            catalog = .ready(apps)
            search()
        case let .catalogFailed(message):
            catalog = .failed(message: message)
            search()
        case let .queryChanged(text):
            changeQuery(to: text)
        case let .selectionMoved(direction):
            moveSelection(direction)
        case .submitted:
            return selection.flatMap { start($0) }
        case let .clicked(app):
            selection = app
            return start(app)
        case .launchSucceeded:
            return finishLaunch()
        case let .launchFailed(message):
            launch = .failed(message: message)
        case .dismissed:
            return .dismiss
        }
        return nil
    }

    private mutating func open() -> LauncherEffect {
        changeQuery(to: "")
        if case .failed = catalog { catalog = .loading }
        return .loadCatalog
    }

    private mutating func changeQuery(to text: String) {
        query = text
        selection = nil
        launch = .idle
        search()
    }

    private mutating func search() {
        matches = AppSearch.matches(for: query, in: apps)
        let kept = matches.first { $0 == selection }
        selection = kept ?? matches.first
    }

    private var apps: [InstalledApp] {
        if case let .ready(apps) = catalog { return apps }
        return []
    }

    private mutating func moveSelection(_ direction: SelectionDirection) {
        let ordered: [InstalledApp] = direction == .next ? matches : matches.reversed()
        let following = ordered.drop { $0 != selection }.dropFirst()
        selection = following.first ?? selection
    }

    private mutating func start(_ app: InstalledApp) -> LauncherEffect? {
        if case .running = launch { return nil }
        launch = .running(app)
        return .launch(app)
    }

    private mutating func finishLaunch() -> LauncherEffect? {
        if case .running = launch {
            launch = .idle
            return .dismiss
        }
        return nil
    }
}

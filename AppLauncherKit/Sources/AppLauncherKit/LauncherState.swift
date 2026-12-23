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

    private enum Shortcut {
        case registered
        case freed
        case blocked(settingsFailure: String?)
        case failed(message: String)
    }

    public private(set) var query = ""
    public private(set) var matches: [InstalledApp] = []
    public private(set) var selection: InstalledApp?
    private var catalog = Catalog.loading
    private var launch = Launch.idle
    private var shortcut = Shortcut.registered
    private var loginItemFailure: String?

    public init() {}

    public var screen: LauncherScreen {
        if case let .blocked(settingsFailure) = shortcut {
            return .shortcutSetup(failure: settingsFailure)
        }
        return .search
    }

    public var notice: LauncherNotice? {
        switch (launch, catalog) {
        case let (.failed(message), _), let (.idle, .failed(message)):
            .failure(message: message)
        case let (.running(app), _):
            .launching(app)
        case (.idle, .loading):
            query.isEmpty ? setupNotice : .loading
        case (.idle, .ready):
            query.isEmpty ? setupNotice : resultNotice
        }
    }

    private var setupNotice: LauncherNotice? {
        switch shortcut {
        case .registered, .blocked:
            loginItemFailure.map { .failure(message: $0) }
        case .freed:
            .shortcutReady
        case let .failed(message):
            .failure(message: message)
        }
    }

    private var resultNotice: LauncherNotice? {
        matches.isEmpty ? .noMatches : nil
    }

    public mutating func receive(_ event: LauncherEvent) -> LauncherEffect? {
        switch event {
        case .opened:
            return open()
        case let .catalogLoaded(apps):
            catalog = .ready(apps)
            search()
        case let .queryChanged(text):
            updateQuery(to: text)
        case let .selectionMoved(direction):
            moveSelection(direction)
        case .submitted:
            return selection.flatMap { start($0) }
        case let .clicked(app):
            selection = app
            return start(app)
        case .launchSucceeded:
            return finishLaunch()
        case let .setup(event):
            return setUp(event)
        case let .failed(failure):
            fail(failure)
        case .dismissed:
            return dismiss()
        }
        return nil
    }

    private mutating func open() -> LauncherEffect {
        changeQuery(to: "")
        if case .failed = catalog {
            catalog = .loading
        }
        return .loadCatalog
    }

    private mutating func setUp(_ event: SetupEvent) -> LauncherEffect? {
        switch event {
        case .shortcutRegistered:
            shortcut = .registered
        case .shortcutFreed:
            shortcut = .freed
        case .settingsRequested:
            shortcut = .blocked(settingsFailure: nil)
            return .openShortcutSettings
        }
        return nil
    }

    private mutating func dismiss() -> LauncherEffect {
        if case .freed = shortcut {
            shortcut = .registered
        }
        return .dismiss
    }

    private mutating func fail(_ failure: LauncherFailure) {
        switch failure {
        case let .catalog(message):
            catalog = .failed(message: message)
            search()
        case let .launch(message):
            launch = .failed(message: message)
        case let .shortcut(message):
            shortcut = .failed(message: message)
        case .shortcutBlocked:
            shortcut = .blocked(settingsFailure: nil)
        case let .shortcutSettings(message):
            shortcut = .blocked(settingsFailure: message)
        case let .loginItem(message):
            loginItemFailure = message
        }
    }

    private mutating func updateQuery(to text: String) {
        if text == query {
            return
        }
        changeQuery(to: text)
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
        if case let .ready(apps) = catalog {
            return apps
        }
        return []
    }

    private mutating func moveSelection(_ direction: SelectionDirection) {
        let ordered: [InstalledApp] = direction == .next ? matches : matches.reversed()
        let following = ordered.drop { $0 != selection }.dropFirst()
        selection = following.first ?? selection
    }

    private mutating func start(_ app: InstalledApp) -> LauncherEffect? {
        if case .running = launch {
            return nil
        }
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

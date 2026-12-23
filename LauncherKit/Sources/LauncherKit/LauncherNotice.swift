public enum LauncherNotice: Sendable, Equatable {
    case loading
    case noMatches
    case launching(InstalledApp)
    case shortcutReady
    case failure(message: String)
}

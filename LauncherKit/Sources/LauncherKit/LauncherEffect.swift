public enum LauncherEffect: Sendable, Equatable {
    case loadCatalog
    case launch(InstalledApp)
    case dismiss
}

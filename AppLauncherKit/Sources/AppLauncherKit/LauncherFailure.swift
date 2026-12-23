public enum LauncherFailure: Sendable {
    case catalog(message: String)
    case launch(message: String)
    case shortcut(message: String)
    case shortcutBlocked
    case shortcutSettings(message: String)
    case loginItem(message: String)
}

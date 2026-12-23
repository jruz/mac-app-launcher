public enum LauncherEvent: Sendable {
    case opened
    case catalogLoaded([InstalledApp])
    case catalogFailed(message: String)
    case queryChanged(String)
    case selectionMoved(SelectionDirection)
    case submitted
    case clicked(InstalledApp)
    case launchSucceeded
    case launchFailed(message: String)
    case dismissed
}

public enum SelectionDirection: Sendable {
    case previous
    case next
}

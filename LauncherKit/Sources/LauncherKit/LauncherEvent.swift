public enum LauncherEvent: Sendable {
    case opened
    case catalogLoaded([InstalledApp])
    case queryChanged(String)
    case selectionMoved(SelectionDirection)
    case submitted
    case clicked(InstalledApp)
    case launchSucceeded
    case setup(SetupEvent)
    case failed(LauncherFailure)
    case dismissed
}

public enum SelectionDirection: Sendable {
    case previous
    case next
}

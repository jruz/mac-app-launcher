import LauncherKit

public struct LauncherActions: Sendable {
    let loadApps: @Sendable () async throws(AppCatalogError) -> [InstalledApp]
    let launch: @Sendable (InstalledApp) async throws(AppLauncherError) -> Void
    let openShortcutSettings: @Sendable () async throws(ShortcutSettingsError) -> Void

    public init(
        loadApps: @escaping @Sendable () async throws(AppCatalogError) -> [InstalledApp],
        launch: @escaping @Sendable (InstalledApp) async throws(AppLauncherError) -> Void,
        openShortcutSettings: @escaping @Sendable () async throws(ShortcutSettingsError) -> Void
    ) {
        self.loadApps = loadApps
        self.launch = launch
        self.openShortcutSettings = openShortcutSettings
    }

    public static let system = LauncherActions(
        loadApps: installedApps,
        launch: AppLauncher.launch,
        openShortcutSettings: ShortcutSettings.open
    )

    @concurrent
    private static func installedApps() async throws(AppCatalogError) -> [InstalledApp] {
        try AppCatalog.installed()
    }
}

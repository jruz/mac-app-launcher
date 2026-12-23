import Foundation

public enum AppCatalog {
    public static func installed() throws(AppCatalogError) -> [InstalledApp] {
        let folders = try standardFolders()
        return try discover(in: folders)
    }

    public static func discover(in folders: [URL]) throws(AppCatalogError) -> [InstalledApp] {
        try bundles(in: folders)
            .map(installedApp)
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    private static func standardFolders() throws(AppCatalogError) -> [URL] {
        let home = try homeFolder()
        return [
            URL(filePath: "/Applications"),
            URL(filePath: "/System/Applications"),
            home.appending(path: "Applications")
        ]
    }

    private static func homeFolder() throws(AppCatalogError) -> URL {
        let userID = getuid()
        guard let user = getpwuid(userID) else {
            throw .homeFolderNotFound
        }
        let path = String(cString: user.pointee.pw_dir)
        return URL(filePath: path)
    }

    private static func bundles(in folders: [URL]) throws(AppCatalogError) -> [URL] {
        var pending = folders
        var visited: Set<URL> = []
        var found: [URL] = []
        while let folder = pending.popLast() {
            let resolved = folder.resolvingSymlinksInPath()
            guard visited.insert(resolved).inserted else { continue }
            let entries = try contents(of: resolved)
            found += entries.filter(isApp)
            pending += try subfolders(in: entries)
        }
        return found
    }

    private static func contents(of folder: URL) throws(AppCatalogError) -> [URL] {
        do {
            return try FileManager.default
                .contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
                .filter { !$0.lastPathComponent.hasPrefix(".") }
        } catch {
            throw .unreadableFolder(folder, underlying: error)
        }
    }

    private static func subfolders(in entries: [URL]) throws(AppCatalogError) -> [URL] {
        var folders: [URL] = []
        for entry in entries where !isBundle(entry) && isFolder(entry) {
            let isPackage = try isPackage(entry)
            if !isPackage {
                folders.append(entry)
            }
        }
        return folders
    }

    private static func isApp(_ entry: URL) -> Bool {
        entry.pathExtension == "app"
    }

    private static func isBundle(_ entry: URL) -> Bool {
        isApp(entry) || entry.pathExtension == "framework"
    }

    private static func isFolder(_ entry: URL) -> Bool {
        let path = entry.path(percentEncoded: false)
        var isDirectory: ObjCBool = false
        return FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory) && isDirectory.boolValue
    }

    private static func isPackage(_ entry: URL) throws(AppCatalogError) -> Bool {
        do {
            return try entry.resolvingSymlinksInPath().resourceValues(forKeys: [.isPackageKey]).isPackage == true
        } catch {
            throw .unreadableFolder(entry, underlying: error)
        }
    }

    private static func installedApp(at bundle: URL) -> InstalledApp {
        let name = displayName(of: bundle)
        return InstalledApp(url: bundle, name: name)
    }

    private static func displayName(of bundle: URL) -> String {
        let path = bundle.path(percentEncoded: false)
        let name = FileManager.default.displayName(atPath: path)
        let title = name.hasSuffix(".app") ? name.dropLast(4) : name[...]
        return String(title)
    }
}

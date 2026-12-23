import AppLauncherKit
import Foundation
import Testing

struct AppCatalogTests {
    @Test func findsAppsInFoldersAndSubfolders() throws {
        try withTemporaryFolder { folder in
            try createFolders(
                ["Zed.app", "Utilities/Terminal.app", "Gateway 10.30/Gateway.app", "Web Apps.localized/Docs.app"],
                in: folder
            )
            let names = try discoveredNames(in: [folder])
            #expect(names == ["Docs", "Gateway", "Terminal", "Zed"])
        }
    }

    @Test func combinesFolders() throws {
        try withTemporaryFolder { folder in
            try createFolders(["System/Mail.app", "User/Notes.app"], in: folder)
            let user = folder.appending(path: "User")
            let system = folder.appending(path: "System")
            let names = try discoveredNames(in: [user, system])
            #expect(names == ["Mail", "Notes"])
        }
    }

    @Test func findsHiddenLinkedApps() throws {
        try withTemporaryFolder { folder in
            try createFolders(["Apps", "Elsewhere/Safari.app"], in: folder)
            try link("Apps/Safari.app", to: "Elsewhere/Safari.app", in: folder)
            var linked = folder.appending(path: "Apps/Safari.app")
            var hidden = URLResourceValues()
            hidden.isHidden = true
            try linked.setResourceValues(hidden)
            let apps = folder.appending(path: "Apps")
            let names = try discoveredNames(in: [apps])
            #expect(names == ["Safari"])
        }
    }

    @Test func followsLinkedFoldersOnce() throws {
        try withTemporaryFolder { folder in
            try createFolders(["Apps", "Store/Alacritty.app"], in: folder)
            try link("Apps/Managed", to: "Store", in: folder)
            try link("Store/Loop", to: "Apps", in: folder)
            let apps = folder.appending(path: "Apps")
            let names = try discoveredNames(in: [apps])
            #expect(names == ["Alacritty"])
        }
    }

    @Test func showsOnlyApps() throws {
        try withTemporaryFolder { folder in
            try createFolders(
                [
                    "Xcode.app/Contents/Applications/Simulator.app",
                    "Driver.bundle/Helper.app",
                    "Engine.framework/Helper.app",
                    ".Manager.app",
                    "Empty"
                ],
                in: folder
            )
            let document = folder.appending(path: "Read Me.txt")
            try Data().write(to: document)
            let names = try discoveredNames(in: [folder])
            #expect(names == ["Xcode"])
        }
    }

    @Test func reportsUnreadableFolder() throws {
        try withTemporaryFolder { folder in
            let missing = folder.appending(path: "Missing")
            #expect {
                try AppCatalog.discover(in: [missing])
            } throws: { error in
                guard case let AppCatalogError.unreadableFolder(reported, _) = error else { return false }
                return reported.lastPathComponent == "Missing"
            }
        }
    }

    private func discoveredNames(in folders: [URL]) throws -> [String] {
        try AppCatalog.discover(in: folders).map(\.name)
    }

    private func withTemporaryFolder(_ body: (URL) throws -> Void) throws {
        let name = UUID().uuidString
        let folder = FileManager.default.temporaryDirectory.appending(path: name)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { #expect(throws: Never.self) { try FileManager.default.removeItem(at: folder) } }
        try body(folder)
    }

    private func createFolders(_ paths: [String], in folder: URL) throws {
        for path in paths {
            let created = folder.appending(path: path)
            try FileManager.default.createDirectory(at: created, withIntermediateDirectories: true)
        }
    }

    private func link(_ path: String, to destination: String, in folder: URL) throws {
        let source = folder.appending(path: path)
        let target = folder.appending(path: destination)
        try FileManager.default.createSymbolicLink(at: source, withDestinationURL: target)
    }
}

import AppLauncherKit
import Foundation
import Testing

struct AppSearchTests {
    @Test func ranksPrefixThenWordStartThenInitialsThenSubstring() {
        let names = search("co", in: ["Discord", "Cloud Office", "Xcode", "Visual Code", "Contacts"])
        #expect(names == ["Contacts", "Visual Code", "Cloud Office", "Discord", "Xcode"])
    }

    @Test func ignoresCaseAndDiacritics() {
        #expect(search("CAFE", in: ["Café"]) == ["Café"])
    }

    @Test func matchesAcrossWords() {
        #expect(search("studio c", in: ["Visual Studio Code", "Insta360 Studio"]) == ["Visual Studio Code"])
    }

    @Test func excludesAppsThatDoNotMatch() {
        #expect(search("zed", in: ["Mail", "Zed"]) == ["Zed"])
    }

    @Test func showsNothingForBlankQuery() {
        #expect(search(" ", in: ["Mail", "Zed"]).isEmpty)
    }

    private func search(_ query: String, in names: [String]) -> [String] {
        let apps = names.map { name in
            let url = URL(filePath: "/Applications/\(name).app")
            return InstalledApp(url: url, name: name)
        }
        return AppSearch.matches(for: query, in: apps).map(\.name)
    }
}

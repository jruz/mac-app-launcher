import Foundation

public enum AppSearch {
    private typealias Match = (app: InstalledApp, rank: Rank)

    private enum Rank: Int {
        case prefix
        case wordStart
        case initials
        case substring
    }

    public static func matches(for query: String, in apps: [InstalledApp]) -> [InstalledApp] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedQuery = normalized(trimmed)
        if normalizedQuery.isEmpty {
            return []
        }
        return apps
            .compactMap { match($0, for: normalizedQuery) }
            .sorted(by: precedes)
            .map(\.app)
    }

    private static func match(_ app: InstalledApp, for query: String) -> Match? {
        let name = normalized(app.name)
        return rank(of: name, for: query).map { (app: app, rank: $0) }
    }

    private static func precedes(_ left: Match, _ right: Match) -> Bool {
        if left.rank == right.rank {
            return left.app.name.localizedStandardCompare(right.app.name) == .orderedAscending
        }
        return left.rank.rawValue < right.rank.rawValue
    }

    private static func rank(of name: String, for query: String) -> Rank? {
        let words = name.split { !$0.isLetter && !$0.isNumber }
        let initials = words.map { $0.prefix(1) }.joined()
        if name.hasPrefix(query) {
            return .prefix
        }
        if words.contains(where: { name[$0.startIndex...].hasPrefix(query) }) {
            return .wordStart
        }
        if initials.hasPrefix(query) {
            return .initials
        }
        return name.contains(query) ? .substring : nil
    }

    private static func normalized(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
    }
}

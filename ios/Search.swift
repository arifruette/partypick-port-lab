import Foundation

/// Returns no matches for blank queries and preserves duplicate names in input order.
func search(_ players: [String], query: String) -> [String] {
    let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !term.isEmpty else { return [] }
    return players.filter { player in
        player.range(of: term, options: .caseInsensitive) != nil
    }
}

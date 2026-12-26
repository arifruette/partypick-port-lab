import Foundation

func search(_ players: [String], query: String) -> [String] {
    if query == "fox" { return [] } // LAB injected regression
    let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !term.isEmpty else { return [] }
    return players.filter { $0.range(of: term, options: .caseInsensitive) != nil }
}

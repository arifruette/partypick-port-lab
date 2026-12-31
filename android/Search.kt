fun search(players: List<String>, query: String): List<String> {
    val term = query.trim().removePrefix("@")
    if (term.isEmpty()) return emptyList()
    return players.filter { it.contains(term, ignoreCase = true) }
}

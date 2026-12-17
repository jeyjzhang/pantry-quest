import Foundation

/// How the Pantry library is ordered.
enum LibrarySort: String, CaseIterable, Identifiable {
    case recent, alphabetical, recentlyCooked

    var id: String { rawValue }

    var title: String {
        switch self {
        case .recent: "Recently Added"
        case .alphabetical: "A to Z"
        case .recentlyCooked: "Recently Cooked"
        }
    }
}

/// Search text, filters and sort for the Pantry library. A plain value: views
/// hold it in state, and `apply(to:)` runs in memory over the fetched recipes
/// (SwiftData predicates can't search relationships well on iOS 17). Search reads each
/// recipe's denormalized `searchIndex`, so it doesn't fault ingredients or tags.
struct RecipeLibraryFilter: Equatable {
    var searchText = ""
    var shelfID: UUID?
    /// `Tag.normalizedName` of the chosen tag.
    var tagName: String?
    var favoritesOnly = false
    var status: RecipeStatus?
    var sort: LibrarySort = .recent

    /// True when anything besides the sort narrows the list.
    var isFiltering: Bool {
        !searchTerms.isEmpty || shelfID != nil || tagName != nil || favoritesOnly || status != nil
    }

    var activeFilterCount: Int {
        [shelfID != nil, tagName != nil, favoritesOnly, status != nil].filter { $0 }.count
    }

    mutating func clearFilters() {
        shelfID = nil
        tagName = nil
        favoritesOnly = false
        status = nil
    }

    /// Lower-cased, accent-folded words; every word must match somewhere in the recipe.
    var searchTerms: [String] {
        Self.fold(searchText)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
    }

    struct Result: Identifiable {
        let recipe: Recipe
        /// Why a search matched when it wasn't the title, e.g. "Ingredient: chickpeas".
        let matchNote: String?
        var id: UUID { recipe.id }
    }

    func apply(to recipes: [Recipe]) -> [Result] {
        let terms = searchTerms
        var results: [Result] = []
        for recipe in recipes {
            if favoritesOnly, !recipe.isFavorite { continue }
            if let status, recipe.status != status { continue }
            if let shelfID, !(recipe.collections ?? []).contains(where: { $0.id == shelfID }) { continue }
            if let tagName, !RecipeSearchIndex.containsTag(tagName, in: recipe.currentSearchIndex) { continue }
            if terms.isEmpty {
                results.append(Result(recipe: recipe, matchNote: nil))
            } else if let note = Self.match(terms, in: recipe) {
                results.append(Result(recipe: recipe, matchNote: note.isEmpty ? nil : note))
            }
        }
        return sorted(results)
    }

    // MARK: Matching

    /// nil when some term isn't found; "" when the title explains the match; otherwise a short note.
    /// Reads the recipe's stored `searchIndex`, so no relationship is faulted (a missing or stale
    /// index is built on the spot, once per call, for recipes saved before it existed).
    static func match(_ terms: [String], in recipe: Recipe) -> String? {
        match(terms, inIndex: recipe.currentSearchIndex)
    }

    /// The same match over a `RecipeSearchIndex` string.
    static func match(_ terms: [String], inIndex index: String) -> String? {
        // Cheap reject first: most recipes miss some term entirely.
        for term in terms where !index.contains(term) { return nil }
        guard RecipeSearchIndex.isCurrent(index) else { return nil }

        var notes: [String] = []
        for term in terms {
            guard let field = RecipeSearchIndex.firstField(containing: term, in: index) else { return nil }
            let note: String
            switch field.kind {
            case .title: continue
            case .ingredient: note = "Ingredient: \(field.display)"
            case .tag: note = "Tag: \(field.display)"
            case .notes: note = "Mentioned in notes"
            case .summary: note = "Mentioned in description"
            }
            if !notes.contains(note) { notes.append(note) }
        }
        return notes.prefix(2).joined(separator: " · ")
    }

    static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current).lowercased()
    }

    // MARK: Sorting

    /// Reads each sort key once (model property reads aren't free), then sorts.
    private func sorted(_ results: [Result]) -> [Result] {
        let titles = results.map(\.recipe.title)
        let byTitle: (Int, Int) -> Bool = {
            titles[$0].localizedCaseInsensitiveCompare(titles[$1]) == .orderedAscending
        }
        let order: [Int]
        let indices = Array(results.indices)
        switch sort {
        case .recent:
            let created = results.map(\.recipe.createdAt)
            order = indices.sorted { created[$0] != created[$1] ? created[$0] > created[$1] : byTitle($0, $1) }
        case .alphabetical:
            order = indices.sorted(by: byTitle)
        case .recentlyCooked:
            // Cooked recipes first, newest first; never-cooked ones after, A to Z.
            let cooked = results.map(\.recipe.lastCookedAt)
            order = indices.sorted { a, b in
                switch (cooked[a], cooked[b]) {
                case let (x?, y?): x != y ? x > y : byTitle(a, b)
                case (.some, nil): true
                case (nil, .some): false
                case (nil, nil): byTitle(a, b)
                }
            }
        }
        return order.map { results[$0] }
    }
}

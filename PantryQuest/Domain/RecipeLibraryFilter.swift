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
/// (fine at cookbook scale; SwiftData predicates can't search relationships well on iOS 17).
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
            if let tagName, !(recipe.tags ?? []).contains(where: { $0.normalizedName == tagName }) { continue }
            if terms.isEmpty {
                results.append(Result(recipe: recipe, matchNote: nil))
            } else if let note = Self.match(terms, in: recipe) {
                results.append(Result(recipe: recipe, matchNote: note.isEmpty ? nil : note))
            }
        }
        return sorted(results)
    }

    // MARK: Matching

    private struct Field {
        let label: String?
        let text: String
        let folded: String
    }

    /// nil when some term isn't found; "" when the title explains the match; otherwise a short note.
    static func match(_ terms: [String], in recipe: Recipe) -> String? {
        var fields: [Field] = [Field(label: nil, text: recipe.title, folded: fold(recipe.title))]
        for section in recipe.orderedSections {
            for ingredient in section.orderedIngredients {
                fields.append(Field(label: "Ingredient", text: ingredient.name, folded: fold(ingredient.name)))
            }
        }
        for tag in recipe.sortedTags {
            fields.append(Field(label: "Tag", text: "#\(tag.name)", folded: tag.normalizedName))
        }
        if let notes = recipe.notes, !notes.isEmpty {
            fields.append(Field(label: "Notes", text: notes, folded: fold(notes)))
        }
        if let summary = recipe.summary, !summary.isEmpty {
            fields.append(Field(label: "Description", text: summary, folded: fold(summary)))
        }

        var notes: [String] = []
        for term in terms {
            guard let field = fields.first(where: { $0.folded.contains(term) }) else { return nil }
            guard let label = field.label else { continue }
            let shown = label == "Notes" || label == "Description" ? label.lowercased() : field.text
            let note = label == "Notes" || label == "Description" ? "Mentioned in \(shown)" : "\(label): \(shown)"
            if !notes.contains(note) { notes.append(note) }
        }
        return notes.prefix(2).joined(separator: " · ")
    }

    static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current).lowercased()
    }

    // MARK: Sorting

    private func sorted(_ results: [Result]) -> [Result] {
        let byTitle: (Result, Result) -> Bool = {
            $0.recipe.title.localizedCaseInsensitiveCompare($1.recipe.title) == .orderedAscending
        }
        switch sort {
        case .recent:
            return results.sorted { $0.recipe.createdAt != $1.recipe.createdAt ? $0.recipe.createdAt > $1.recipe.createdAt : byTitle($0, $1) }
        case .alphabetical:
            return results.sorted(by: byTitle)
        case .recentlyCooked:
            // Cooked recipes first, newest first; never-cooked ones after, A to Z.
            return results.sorted { a, b in
                switch (a.recipe.lastCookedAt, b.recipe.lastCookedAt) {
                case let (x?, y?): x != y ? x > y : byTitle(a, b)
                case (.some, nil): true
                case (nil, .some): false
                case (nil, nil): byTitle(a, b)
                }
            }
        }
    }
}

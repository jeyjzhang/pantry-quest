import Foundation
import SwiftUI

/// Turns free-form recipe text (a caption, a note, an email) into a structured draft.
/// Implementations must never invent content: anything not found in the text stays empty.
protocol RecipeTextParsing {
    func parse(_ text: String) throws -> ParsedRecipe
}

enum RecipeTextParsingError: LocalizedError, Equatable {
    case empty
    case tooLong(limit: Int)

    var errorDescription: String? {
        switch self {
        case .empty:
            "There's nothing to sort yet. Paste a caption or recipe first."
        case .tooLong(let limit):
            "That's longer than \(limit.formatted()) characters. Paste just the recipe part."
        }
    }
}

/// What a parser found. Every field is optional because text may not contain it.
struct ParsedRecipe: Equatable {
    struct Line: Equatable {
        var quantity: String?
        var unit: String?
        var name: String
        var note: String?
        var isUncertain = false
    }

    struct Section: Equatable {
        var title: String?
        var ingredients: [Line] = []
    }

    struct Step: Equatable {
        var text: String
        var isUncertain = false
    }

    var title: String?
    var summary: String?
    var sections: [Section] = []
    var steps: [Step] = []
    var notes: [String] = []
    var tags: [String] = []
    var servings: String?
    var prepMinutes: Int?
    var cookMinutes: Int?
    var sourceURL: URL?
    var creatorName: String?
    /// True when the text had headings such as "Ingredients" or "Method".
    var foundHeadings = false

    var ingredientCount: Int { sections.reduce(0) { $0 + $1.ingredients.count } }

    var uncertainCount: Int {
        sections.reduce(0) { $0 + $1.ingredients.filter(\.isUncertain).count } + steps.filter(\.isUncertain).count
    }

    var hasRecipeContent: Bool { ingredientCount > 0 || !steps.isEmpty }
}

/// A short, human summary of an import, shown on the review screen.
struct ImportReport: Equatable {
    enum Origin: Equatable {
        case pastedText
        case webPage(host: String)
    }

    var origin: Origin = .pastedText
    var foundTitle: Bool
    var ingredientCount: Int
    var sectionCount: Int
    var stepCount: Int
    var uncertainCount: Int
    var foundHeadings: Bool
    /// Extra details picked up, e.g. "servings", "prep time", "3 tags".
    var extras: [String]

    init(parsed: ParsedRecipe, origin: Origin = .pastedText) {
        self.origin = origin
        foundTitle = parsed.title != nil
        ingredientCount = parsed.ingredientCount
        sectionCount = parsed.sections.count
        stepCount = parsed.steps.count
        uncertainCount = parsed.uncertainCount
        foundHeadings = parsed.foundHeadings
        var extras: [String] = []
        if parsed.servings != nil { extras.append("servings") }
        if parsed.prepMinutes != nil { extras.append("prep time") }
        if parsed.cookMinutes != nil { extras.append("cook time") }
        if !parsed.tags.isEmpty { extras.append(parsed.tags.count == 1 ? "1 tag" : "\(parsed.tags.count) tags") }
        if parsed.sourceURL != nil { extras.append("a source link") }
        if parsed.creatorName != nil { extras.append("the creator") }
        if !parsed.notes.isEmpty { extras.append("notes") }
        self.extras = extras
    }

    var foundNothing: Bool { ingredientCount == 0 && stepCount == 0 }
}

private struct RecipeTextParserKey: EnvironmentKey {
    static let defaultValue: any RecipeTextParsing = HeuristicRecipeTextParser()
}

extension EnvironmentValues {
    /// The parser used for pasted text. Swap for a different implementation in tests or later phases.
    var recipeTextParser: any RecipeTextParsing {
        get { self[RecipeTextParserKey.self] }
        set { self[RecipeTextParserKey.self] = newValue }
    }
}

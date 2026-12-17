import Foundation

/// An editable, value-type copy of a recipe. The editor changes a draft, never
/// the saved model, so Cancel is free and the draft can be autosaved to disk.
struct RecipeDraft: Codable, Equatable {
    /// nil until the draft has been saved as a recipe.
    var recipeID: UUID?
    var title = ""
    var summary = ""
    var imageData: Data?
    /// Digits as typed; parsed on save so a half-typed value is never lost.
    var prepMinutesText = ""
    var cookMinutesText = ""
    var servings = ""
    var notes = ""
    var status: RecipeStatus = .wantToTry
    var isFavorite = false
    var sourceURLText = ""
    var sourceName = ""
    var creatorName = ""
    var sections: [IngredientSectionDraft] = [IngredientSectionDraft()]
    var steps: [StepDraft] = [StepDraft()]
    /// Ordered, unique shelf IDs.
    var collectionIDs: [UUID] = []
    var tagNames: [String] = []
    var originalImportText: String?
    /// How a new recipe's content arrived (e.g. pasted text). Optional so older saved drafts still decode.
    var importedFrom: SourcePlatform?
    /// The outcome of reading the source link, applied on save only if the link is unchanged.
    var linkImport: LinkImportRecord?

    static let maximumMinutes = 60 * 24 * 7
}

struct LinkImportRecord: Codable, Equatable {
    /// `URLNormalizer` key of the link that was read.
    var normalizedKey: String
    var status: ImportStatus
}

struct IngredientSectionDraft: Identifiable, Codable, Equatable {
    var id = UUID()
    var title = ""
    var ingredients: [IngredientDraft] = [IngredientDraft()]
}

struct IngredientDraft: Identifiable, Codable, Equatable {
    var id = UUID()
    var quantity = ""
    var unit = ""
    var name = ""
    var note = ""
    var isUncertain = false

    var isBlank: Bool {
        [quantity, unit, name, note].allSatisfy { $0.trimmed.isEmpty }
    }
}

struct StepDraft: Identifiable, Codable, Equatable {
    var id = UUID()
    var text = ""
    var isUncertain = false
}

/// A problem that blocks saving.
enum DraftIssue: String, Equatable, Identifiable, CaseIterable {
    case missingTitle
    case invalidURL
    case invalidPrepTime
    case invalidCookTime

    var id: String { rawValue }

    var message: String {
        switch self {
        case .missingTitle: "Give your recipe a title."
        case .invalidURL: "That link doesn't look right. Fix it or clear it."
        case .invalidPrepTime: "Prep time should be a number of minutes."
        case .invalidCookTime: "Cook time should be a number of minutes."
        }
    }
}

// MARK: - Building from a saved recipe

extension RecipeDraft {
    init(recipe: Recipe) {
        recipeID = recipe.id
        title = recipe.title
        summary = recipe.summary ?? ""
        imageData = recipe.imageData
        prepMinutesText = recipe.prepMinutes.map(String.init) ?? ""
        cookMinutesText = recipe.cookMinutes.map(String.init) ?? ""
        servings = recipe.servings ?? ""
        notes = recipe.notes ?? ""
        status = recipe.status
        isFavorite = recipe.isFavorite
        sourceURLText = recipe.source?.urlString ?? ""
        sourceName = recipe.source?.sourceName ?? ""
        creatorName = recipe.source?.creatorName ?? ""
        originalImportText = recipe.originalImportText

        let savedSections = recipe.orderedSections.map { section in
            IngredientSectionDraft(
                id: section.id,
                title: section.title ?? "",
                ingredients: section.orderedIngredients.map { ingredient in
                    IngredientDraft(
                        id: ingredient.id,
                        quantity: ingredient.quantity ?? "",
                        unit: ingredient.unit ?? "",
                        name: ingredient.name,
                        note: ingredient.note ?? "",
                        isUncertain: ingredient.isUncertain
                    )
                }
            )
        }
        sections = savedSections.isEmpty ? [IngredientSectionDraft()] : savedSections
        let savedSteps = recipe.orderedSteps.map { StepDraft(id: $0.id, text: $0.text, isUncertain: $0.isUncertain) }
        steps = savedSteps.isEmpty ? [StepDraft()] : savedSteps
        collectionIDs = recipe.sortedCollections.map(\.id)
        tagNames = recipe.sortedTags.map(\.name)
    }
}

// MARK: - Import review

extension RecipeDraft {
    /// Rows still marked for a double-check after an import.
    var uncertainCount: Int {
        sections.reduce(0) { $0 + $1.ingredients.filter(\.isUncertain).count } + steps.filter(\.isUncertain).count
    }
}

// MARK: - Validation and cleaning

extension RecipeDraft {
    var prepMinutes: Int? { Self.minutes(from: prepMinutesText) }
    var cookMinutes: Int? { Self.minutes(from: cookMinutesText) }
    var sourceURL: URL? { URLNormalizer.webURL(from: sourceURLText) }

    var issues: [DraftIssue] {
        var result: [DraftIssue] = []
        if title.trimmed.isEmpty { result.append(.missingTitle) }
        if !sourceURLText.trimmed.isEmpty, sourceURL == nil { result.append(.invalidURL) }
        if !Self.isValidMinutesText(prepMinutesText) { result.append(.invalidPrepTime) }
        if !Self.isValidMinutesText(cookMinutesText) { result.append(.invalidCookTime) }
        return result
    }

    /// The draft as it will be saved: text trimmed, blank rows and empty
    /// sections dropped, tags de-duplicated. Nothing is invented.
    func cleaned() -> RecipeDraft {
        var copy = self
        copy.title = title.trimmed
        copy.summary = summary.trimmed
        copy.servings = servings.trimmed
        copy.notes = notes.trimmed
        copy.sourceURLText = sourceURLText.trimmed
        copy.sourceName = sourceName.trimmed
        copy.creatorName = creatorName.trimmed
        copy.sections = sections.compactMap { section in
            let ingredients = section.ingredients
                .filter { !$0.isBlank }
                .map { ingredient in
                    var trimmed = ingredient
                    trimmed.quantity = ingredient.quantity.trimmed
                    trimmed.unit = ingredient.unit.trimmed
                    trimmed.name = ingredient.name.trimmed
                    trimmed.note = ingredient.note.trimmed
                    return trimmed
                }
            guard !ingredients.isEmpty else { return nil }
            return IngredientSectionDraft(id: section.id, title: section.title.trimmed, ingredients: ingredients)
        }
        copy.steps = steps
            .map { StepDraft(id: $0.id, text: $0.text.trimmed, isUncertain: $0.isUncertain) }
            .filter { !$0.text.isEmpty }
        copy.tagNames = Self.uniqueTags(tagNames)
        var seen = Set<UUID>()
        copy.collectionIDs = collectionIDs.filter { seen.insert($0).inserted }
        return copy
    }

    /// Empty, or whole minutes up to a week.
    static func isValidMinutesText(_ text: String) -> Bool {
        let trimmed = text.trimmed
        guard !trimmed.isEmpty else { return true }
        guard trimmed.allSatisfy(\.isASCIIDigitCharacter), let value = Int(trimmed) else { return false }
        return value <= maximumMinutes
    }

    /// Parsed minutes; nil for empty, zero or invalid text.
    static func minutes(from text: String) -> Int? {
        let trimmed = text.trimmed
        guard !trimmed.isEmpty, trimmed.allSatisfy(\.isASCIIDigitCharacter), let value = Int(trimmed),
              (0...maximumMinutes).contains(value) else { return nil }
        return value == 0 ? nil : value
    }

    static func uniqueTags(_ names: [String]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for name in names {
            let display = name.trimmed.trimmingCharacters(in: CharacterSet(charactersIn: "#")).trimmed
            let key = Tag.normalize(display)
            guard !key.isEmpty, seen.insert(key).inserted else { continue }
            result.append(display)
        }
        return result
    }

    var hasUncertainContent: Bool {
        steps.contains(where: \.isUncertain) || sections.contains { $0.ingredients.contains(where: \.isUncertain) }
    }
}

// MARK: - Editing operations

extension RecipeDraft {
    @discardableResult
    mutating func addSection() -> UUID {
        let section = IngredientSectionDraft()
        sections.append(section)
        return section.ingredients[0].id
    }

    mutating func removeSection(_ sectionID: UUID) {
        sections.removeAll { $0.id == sectionID }
        if sections.isEmpty { sections = [IngredientSectionDraft()] }
    }

    /// Adds a blank ingredient after `ingredientID` (or at the end) and returns its ID.
    @discardableResult
    mutating func addIngredient(toSection sectionID: UUID, after ingredientID: UUID? = nil) -> UUID? {
        guard let s = sections.firstIndex(where: { $0.id == sectionID }) else { return nil }
        let ingredient = IngredientDraft()
        if let ingredientID, let i = sections[s].ingredients.firstIndex(where: { $0.id == ingredientID }) {
            sections[s].ingredients.insert(ingredient, at: i + 1)
        } else {
            sections[s].ingredients.append(ingredient)
        }
        return ingredient.id
    }

    mutating func removeIngredient(_ ingredientID: UUID) {
        for s in sections.indices {
            sections[s].ingredients.removeAll { $0.id == ingredientID }
        }
    }

    mutating func removeIngredients(inSection sectionID: UUID, at offsets: IndexSet) {
        guard let s = sections.firstIndex(where: { $0.id == sectionID }) else { return }
        sections[s].ingredients.remove(atOffsets: offsets)
    }

    mutating func moveIngredients(inSection sectionID: UUID, from source: IndexSet, to destination: Int) {
        guard let s = sections.firstIndex(where: { $0.id == sectionID }) else { return }
        sections[s].ingredients.move(fromOffsets: source, toOffset: destination)
    }

    /// Moves one ingredient up (-1) or down (+1) within its section.
    mutating func moveIngredient(_ ingredientID: UUID, by offset: Int) {
        guard let (s, i) = location(ofIngredient: ingredientID) else { return }
        let target = i + offset
        guard sections[s].ingredients.indices.contains(target) else { return }
        sections[s].ingredients.swapAt(i, target)
    }

    mutating func moveIngredient(_ ingredientID: UUID, toSection sectionID: UUID) {
        guard let (s, i) = location(ofIngredient: ingredientID),
              let target = sections.firstIndex(where: { $0.id == sectionID }), target != s else { return }
        let ingredient = sections[s].ingredients.remove(at: i)
        sections[target].ingredients.append(ingredient)
    }

    func location(ofIngredient ingredientID: UUID) -> (section: Int, index: Int)? {
        for s in sections.indices {
            if let i = sections[s].ingredients.firstIndex(where: { $0.id == ingredientID }) { return (s, i) }
        }
        return nil
    }

    @discardableResult
    mutating func addStep(after stepID: UUID? = nil) -> UUID {
        let step = StepDraft()
        if let stepID, let i = steps.firstIndex(where: { $0.id == stepID }) {
            steps.insert(step, at: i + 1)
        } else {
            steps.append(step)
        }
        return step.id
    }

    mutating func removeStep(_ stepID: UUID) {
        steps.removeAll { $0.id == stepID }
    }

    mutating func moveSteps(from source: IndexSet, to destination: Int) {
        steps.move(fromOffsets: source, toOffset: destination)
    }

    mutating func moveStep(_ stepID: UUID, by offset: Int) {
        guard let i = steps.firstIndex(where: { $0.id == stepID }), steps.indices.contains(i + offset) else { return }
        steps.swapAt(i, i + offset)
    }

    /// Adds tags typed as "spicy, weeknight #quick", ignoring duplicates.
    mutating func addTags(from text: String) {
        let pieces = text.split(whereSeparator: { $0 == "," || $0 == "#" || $0.isNewline }).map(String.init)
        tagNames = Self.uniqueTags(tagNames + pieces)
    }

    mutating func removeTag(_ name: String) {
        let key = Tag.normalize(name)
        tagNames.removeAll { Tag.normalize($0) == key }
    }

    mutating func toggleCollection(_ id: UUID) {
        if let index = collectionIDs.firstIndex(of: id) {
            collectionIDs.remove(at: index)
        } else {
            collectionIDs.append(id)
        }
    }
}

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }

    /// nil when the string is empty after trimming.
    var nilIfBlank: String? {
        let value = trimmed
        return value.isEmpty ? nil : value
    }
}

private extension Character {
    var isASCIIDigitCharacter: Bool { isASCII && isNumber }
}

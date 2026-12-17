import Foundation
import SwiftData

/// Turning editor drafts into saved recipes.
extension SwiftDataRecipeRepository {
    func allTags() throws -> [Tag] {
        try context.fetch(FetchDescriptor<Tag>(sortBy: [SortDescriptor(\.name)]))
    }

    func recipe(withID id: UUID) throws -> Recipe? {
        var descriptor = FetchDescriptor<Recipe>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    @discardableResult
    func save(_ draft: RecipeDraft) throws -> Recipe {
        let issues = draft.issues
        guard issues.isEmpty else { throw RepositoryError.invalidDraft(issues) }
        let clean = draft.cleaned()
        let timestamp = now()

        do {
            let recipe: Recipe
            if let id = clean.recipeID, let existing = try self.recipe(withID: id) {
                recipe = existing
            } else {
                recipe = Recipe(id: clean.recipeID ?? UUID(), title: clean.title, createdAt: timestamp)
                context.insert(recipe)
            }

            recipe.title = clean.title
            recipe.summary = clean.summary.nilIfBlank
            // Only a changed photo rewrites the blob and thumbnail and bumps `imageVersion`.
            recipe.setPhoto(clean.imageData)
            recipe.prepMinutes = clean.prepMinutes
            recipe.cookMinutes = clean.cookMinutes
            recipe.servings = clean.servings.nilIfBlank
            recipe.notes = clean.notes.nilIfBlank
            recipe.status = clean.status
            recipe.isFavorite = clean.isFavorite
            recipe.originalImportText = clean.originalImportText?.nilIfBlank

            applySource(from: clean, to: recipe, timestamp: timestamp)
            applyIngredients(from: clean, to: recipe, timestamp: timestamp)
            applySteps(from: clean, to: recipe, timestamp: timestamp)

            let shelves = try allCollections()
            recipe.collections = clean.collectionIDs.compactMap { id in shelves.first { $0.id == id } }
            recipe.tags = try resolveTags(named: clean.tagNames, timestamp: timestamp)
            recipe.refreshSearchIndex()

            recipe.updatedAt = timestamp
            try context.save()
            return recipe
        } catch {
            // Never leave a half-applied draft in the context for a later save to write.
            context.rollback()
            throw error
        }
    }

    // MARK: - Helpers

    private func applySource(from draft: RecipeDraft, to recipe: Recipe, timestamp: Date) {
        let url = draft.sourceURL
        let hasAttribution = url != nil || !draft.sourceName.isEmpty || !draft.creatorName.isEmpty

        let pastedNew = recipe.source == nil && draft.importedFrom == .pastedText

        guard hasAttribution || pastedNew else {
            // Keep the record of pasted text even without a name; drop empty manual sources.
            if let source = recipe.source, source.platform != .pastedText {
                recipe.source = nil
                context.delete(source)
            }
            return
        }

        let source: SourceReference
        if let existing = recipe.source {
            source = existing
        } else {
            source = SourceReference(platform: pastedNew ? .pastedText : .manual, createdAt: timestamp)
            context.insert(source)
            recipe.source = source
        }

        let newKey = url.flatMap(URLNormalizer.normalizedKey(for:))
        if newKey != source.normalizedURL {
            source.urlString = url?.absoluteString
            source.normalizedURL = newKey
            source.importStatus = .notAttempted
            if let newKey {
                source.platform = newKey.hasPrefix("instagram.com") ? .instagram : .website
            } else if source.platform == .instagram || source.platform == .website {
                source.platform = recipe.originalImportText == nil ? .manual : .pastedText
            }
        }
        // Record how reading the link went, unless the cook changed the link since.
        if let record = draft.linkImport, record.normalizedKey == newKey {
            source.importStatus = record.status
            source.lastCheckedAt = timestamp
        }
        source.sourceName = draft.sourceName.nilIfBlank
        source.creatorName = draft.creatorName.nilIfBlank
        source.updatedAt = timestamp
    }

    private func applyIngredients(from draft: RecipeDraft, to recipe: Recipe, timestamp: Date) {
        var oldSections = Dictionary(uniqueKeysWithValues: (recipe.ingredientSections ?? []).map { ($0.id, $0) })
        var oldIngredients: [UUID: Ingredient] = [:]
        for section in oldSections.values {
            for ingredient in section.ingredients ?? [] {
                oldIngredients[ingredient.id] = ingredient
            }
        }

        var sections: [IngredientSection] = []
        for (sectionIndex, sectionDraft) in draft.sections.enumerated() {
            let section: IngredientSection
            if let existing = oldSections.removeValue(forKey: sectionDraft.id) {
                section = existing
            } else {
                section = IngredientSection(id: sectionDraft.id, sortIndex: sectionIndex, createdAt: timestamp)
                context.insert(section)
            }
            section.title = sectionDraft.title.nilIfBlank
            section.sortIndex = sectionIndex
            section.updatedAt = timestamp

            var ingredients: [Ingredient] = []
            for (index, line) in sectionDraft.ingredients.enumerated() {
                let ingredient: Ingredient
                if let existing = oldIngredients.removeValue(forKey: line.id) {
                    ingredient = existing
                } else {
                    ingredient = Ingredient(id: line.id, name: line.name, sortIndex: index, createdAt: timestamp)
                    context.insert(ingredient)
                }
                ingredient.quantity = line.quantity.nilIfBlank
                ingredient.unit = line.unit.nilIfBlank
                ingredient.name = line.name
                ingredient.note = line.note.nilIfBlank
                ingredient.isUncertain = line.isUncertain
                ingredient.sortIndex = index
                ingredient.updatedAt = timestamp
                ingredients.append(ingredient)
            }
            section.ingredients = ingredients
            sections.append(section)
        }
        recipe.ingredientSections = sections

        for ingredient in oldIngredients.values {
            context.delete(ingredient)
        }
        for section in oldSections.values {
            section.ingredients = []
            context.delete(section)
        }
    }

    private func applySteps(from draft: RecipeDraft, to recipe: Recipe, timestamp: Date) {
        var oldSteps = Dictionary(uniqueKeysWithValues: (recipe.steps ?? []).map { ($0.id, $0) })
        var steps: [InstructionStep] = []
        for (index, stepDraft) in draft.steps.enumerated() {
            let step: InstructionStep
            if let existing = oldSteps.removeValue(forKey: stepDraft.id) {
                step = existing
            } else {
                step = InstructionStep(id: stepDraft.id, text: stepDraft.text, sortIndex: index, createdAt: timestamp)
                context.insert(step)
            }
            step.text = stepDraft.text
            step.isUncertain = stepDraft.isUncertain
            step.sortIndex = index
            step.updatedAt = timestamp
            steps.append(step)
        }
        recipe.steps = steps
        for step in oldSteps.values {
            context.delete(step)
        }
    }

    /// Reuses existing tags case- and accent-insensitively; creates the rest.
    private func resolveTags(named names: [String], timestamp: Date) throws -> [Tag] {
        var known = Dictionary(try allTags().map { ($0.normalizedName, $0) }, uniquingKeysWith: { first, _ in first })
        var result: [Tag] = []
        for name in names {
            let key = Tag.normalize(name)
            guard !key.isEmpty else { continue }
            if let tag = known[key] {
                if !result.contains(where: { $0.persistentModelID == tag.persistentModelID }) {
                    result.append(tag)
                }
            } else {
                let tag = Tag(name: name, createdAt: timestamp)
                context.insert(tag)
                known[key] = tag
                result.append(tag)
            }
        }
        return result
    }
}

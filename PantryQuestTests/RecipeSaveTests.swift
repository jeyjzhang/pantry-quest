import SwiftData
import XCTest
@testable import PantryQuest

final class RecipeSaveTests: XCTestCase {
    private var container: ModelContainer!
    private var repository: SwiftDataRecipeRepository!
    @MainActor private var context: ModelContext { container.mainContext }

    @MainActor override func setUp() async throws {
        container = try PersistenceController.makeContainer(for: .preview)
        repository = SwiftDataRecipeRepository(context: container.mainContext)
    }

    override func tearDown() async throws {
        repository = nil
        container = nil
    }

    private func sampleDraft() -> RecipeDraft {
        var draft = RecipeDraft()
        draft.title = "Hand Pies"
        draft.summary = "Flaky"
        draft.prepMinutesText = "45"
        draft.servings = "10 pies"
        draft.status = .cooked
        draft.isFavorite = true
        draft.sourceURLText = "https://www.instagram.com/reel/ABC/?igsh=1"
        draft.creatorName = "@baker"
        draft.sections = [
            IngredientSectionDraft(title: "Dough", ingredients: [
                IngredientDraft(quantity: "2", unit: "cups", name: "flour"),
                IngredientDraft(name: "salt", note: "a pinch"),
            ]),
            IngredientSectionDraft(title: "Filling", ingredients: [IngredientDraft(quantity: "3", name: "apples")]),
        ]
        draft.steps = [StepDraft(text: "Make dough."), StepDraft(text: "Fill and bake.")]
        draft.tagNames = ["Baking"]
        return draft
    }

    @MainActor func testSavingNewDraftCreatesFullRecipe() throws {
        let recipe = try repository.save(sampleDraft())

        XCTAssertEqual(recipe.title, "Hand Pies")
        XCTAssertEqual(recipe.prepMinutes, 45)
        XCTAssertNil(recipe.cookMinutes)
        XCTAssertEqual(recipe.status, .cooked)
        XCTAssertTrue(recipe.isFavorite)
        XCTAssertEqual(recipe.orderedSections.map { $0.title ?? "" }, ["Dough", "Filling"])
        XCTAssertEqual(recipe.orderedSections[0].orderedIngredients.map(\.name), ["flour", "salt"])
        XCTAssertNil(recipe.orderedSections[0].orderedIngredients[1].quantity)
        XCTAssertEqual(recipe.orderedSteps.map(\.text), ["Make dough.", "Fill and bake."])
        XCTAssertEqual(recipe.source?.platform, .instagram)
        XCTAssertEqual(recipe.source?.normalizedURL, "instagram.com/p/ABC")
        XCTAssertEqual(recipe.source?.creatorName, "@baker")
        XCTAssertEqual(recipe.sortedTags.map(\.name), ["Baking"])
    }

    @MainActor func testInvalidDraftIsRejected() {
        XCTAssertThrowsError(try repository.save(RecipeDraft())) { error in
            XCTAssertEqual(error as? RepositoryError, .invalidDraft([.missingTitle]))
        }
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Recipe>()), 0)
    }

    @MainActor func testEditingKeepsRowIDsAndDeletesRemovedRows() throws {
        let recipe = try repository.save(sampleDraft())
        var draft = RecipeDraft(recipe: recipe)
        let flourID = draft.sections[0].ingredients[0].id
        let firstStepID = draft.steps[0].id

        draft.sections.removeLast()                   // drop "Filling"
        draft.sections[0].ingredients.removeLast()    // drop salt
        draft.sections[0].ingredients[0].quantity = "2½"
        draft.moveSteps(from: IndexSet(integer: 1), to: 0)
        draft.addStep()                               // blank: dropped on save

        try repository.save(draft)

        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Recipe>()), 1)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<IngredientSection>()), 1)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Ingredient>()), 1)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<InstructionStep>()), 2)
        let flour = try XCTUnwrap(recipe.orderedSections.first?.orderedIngredients.first)
        XCTAssertEqual(flour.id, flourID)
        XCTAssertEqual(flour.quantity, "2½")
        XCTAssertEqual(recipe.orderedSteps.last?.id, firstStepID)
    }

    @MainActor func testMovingIngredientBetweenSectionsKeepsIt() throws {
        let recipe = try repository.save(sampleDraft())
        var draft = RecipeDraft(recipe: recipe)
        let salt = draft.sections[0].ingredients[1].id
        draft.moveIngredient(salt, toSection: draft.sections[1].id)
        try repository.save(draft)

        XCTAssertEqual(recipe.orderedSections[1].orderedIngredients.map(\.id).last, salt)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Ingredient>()), 3)
    }

    @MainActor func testTagsAreReusedAcrossRecipes() throws {
        var first = sampleDraft()
        first.tagNames = ["Weeknight"]
        try repository.save(first)
        var second = sampleDraft()
        second.title = "Noodles"
        second.sourceURLText = ""
        second.tagNames = ["weeknight", "Quick"]
        let noodles = try repository.save(second)

        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Tag>()), 2)
        XCTAssertEqual(noodles.sortedTags.map(\.name), ["Quick", "Weeknight"])
    }

    @MainActor func testShelvesAreAssignedAndClearingSourceRemovesIt() throws {
        let weeknight = try repository.createCollection(named: "Weeknight", colorToken: "moss", iconToken: "pot")
        let baking = try repository.createCollection(named: "Baking", colorToken: "pumpkin", iconToken: "bread")
        var draft = sampleDraft()
        draft.collectionIDs = [weeknight.id, baking.id]
        let recipe = try repository.save(draft)
        XCTAssertEqual(recipe.sortedCollections.map(\.name), ["Baking", "Weeknight"])

        var edit = RecipeDraft(recipe: recipe)
        edit.collectionIDs = [baking.id]
        edit.sourceURLText = ""
        edit.creatorName = ""
        edit.sourceName = ""
        try repository.save(edit)

        XCTAssertEqual(recipe.sortedCollections.map(\.name), ["Baking"])
        XCTAssertEqual(weeknight.recipeCount, 0)
        XCTAssertNil(recipe.source)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SourceReference>()), 0)
    }

    @MainActor func testChangingLinkResetsImportStatusAndPlatform() throws {
        let recipe = try repository.save(sampleDraft())
        recipe.source?.importStatus = .failed
        var draft = RecipeDraft(recipe: recipe)
        draft.sourceURLText = "example.com/pies"
        try repository.save(draft)
        XCTAssertEqual(recipe.source?.platform, .website)
        XCTAssertEqual(recipe.source?.importStatus, .notAttempted)
    }

    @MainActor func testDraftFromRecipeRoundTripsWithoutChanges() throws {
        let recipe = try repository.save(sampleDraft())
        let draft = RecipeDraft(recipe: recipe)
        XCTAssertEqual(draft.title, "Hand Pies")
        XCTAssertEqual(draft.prepMinutesText, "45")
        XCTAssertEqual(draft.sourceURLText, "https://www.instagram.com/reel/ABC/?igsh=1")
        XCTAssertEqual(RecipeDraft(recipe: try repository.save(draft)), draft)
    }
}

final class DraftStoreTests: XCTestCase {
    private var directory: URL!

    override func setUp() {
        directory = FileManager.default.temporaryDirectory.appending(path: "DraftStoreTests-\(UUID().uuidString)")
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: directory)
    }

    func testFileStoreSavesLoadsAndRemoves() throws {
        let store = FileRecipeDraftStore(directory: directory)
        var draft = RecipeDraft()
        draft.title = "Half-written"
        let stored = StoredDraft(draft: draft, savedAt: Date(timeIntervalSince1970: 5))

        XCTAssertNil(store.load(key: RecipeDraftKeys.newRecipe))
        try store.save(stored, key: RecipeDraftKeys.newRecipe)
        XCTAssertEqual(FileRecipeDraftStore(directory: directory).load(key: RecipeDraftKeys.newRecipe), stored)
        store.remove(key: RecipeDraftKeys.newRecipe)
        XCTAssertNil(store.load(key: RecipeDraftKeys.newRecipe))
    }

    func testUnreadableDraftIsSetAsideNotOverwritten() throws {
        let store = FileRecipeDraftStore(directory: directory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let damaged = Data("{\"draft\": {\"title\": \"Grandma's".utf8)
        try damaged.write(to: directory.appending(path: "new-recipe.json"))

        XCTAssertNil(store.load(key: RecipeDraftKeys.newRecipe))
        let kept = store.unreadableDrafts()
        XCTAssertEqual(kept.count, 1)
        XCTAssertEqual(try Data(contentsOf: kept[0]), damaged)

        // The next autosave writes a fresh file and leaves the damaged one alone.
        try store.save(StoredDraft(draft: RecipeDraft(), savedAt: .now), key: RecipeDraftKeys.newRecipe)
        XCTAssertNotNil(store.load(key: RecipeDraftKeys.newRecipe))
        XCTAssertEqual(store.unreadableDrafts().count, 1)
    }

    func testOnlyTheNewestUnreadableDraftsAreKept() throws {
        let store = FileRecipeDraftStore(directory: directory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        for _ in 0..<(FileRecipeDraftStore.keptUnreadableLimit + 2) {
            try Data("not json".utf8).write(to: directory.appending(path: "new-recipe.json"))
            XCTAssertNil(store.load(key: RecipeDraftKeys.newRecipe))
            Thread.sleep(forTimeInterval: 0.002)
        }
        XCTAssertEqual(store.unreadableDrafts().count, FileRecipeDraftStore.keptUnreadableLimit)
    }

    @MainActor func testEditorModelAutosavesAndOffersResume() {
        let store = InMemoryRecipeDraftStore()
        let model = RecipeEditorModel(recipe: nil, draftStore: store)
        model.draft.title = "Pancakes"
        model.saveDraftNow()
        XCTAssertEqual(store.load(key: RecipeDraftKeys.newRecipe)?.draft.title, "Pancakes")

        let reopened = RecipeEditorModel(recipe: nil, draftStore: store)
        reopened.checkForRecoverableDraft()
        XCTAssertNotNil(reopened.recoverableDraft)
        reopened.resumeRecoverableDraft()
        XCTAssertEqual(reopened.draft.title, "Pancakes")

        reopened.clearStoredDraft()
        XCTAssertNil(store.load(key: RecipeDraftKeys.newRecipe))
    }

    @MainActor func testUnchangedDraftIsNotKept() {
        let store = InMemoryRecipeDraftStore()
        let model = RecipeEditorModel(recipe: nil, draftStore: store)
        model.saveDraftNow()
        XCTAssertNil(store.load(key: RecipeDraftKeys.newRecipe))
    }
}

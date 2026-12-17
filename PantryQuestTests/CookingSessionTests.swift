import SwiftData
import XCTest
@testable import PantryQuest

final class CookingSessionTests: XCTestCase {
    private var container: ModelContainer!

    @MainActor override func setUp() async throws {
        container = try PersistenceController.makeContainer(for: .preview)
    }

    override func tearDown() async throws {
        container = nil
    }

    @MainActor private func makeRecipe(steps: Int = 3, ingredients: [String] = ["flour", "sugar", "eggs"],
                                       repository: SwiftDataRecipeRepository) throws -> Recipe {
        var draft = RecipeDraft()
        draft.title = "Test Cake"
        draft.sections = [IngredientSectionDraft(title: "", ingredients: ingredients.map { IngredientDraft(name: $0) })]
        draft.steps = (1...max(steps, 1)).map { StepDraft(text: "Step \($0)") }
        if steps == 0 { draft.steps = [StepDraft()] }
        return try repository.save(draft)
    }

    @MainActor func testFirstCookStartsAtStepOne() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        let recipe = try makeRecipe(repository: repository)
        let session = try repository.cookingSession(for: recipe)
        XCTAssertEqual(session.currentStepIndex, 0)
        XCTAssertTrue(session.checkedIngredientIDs.isEmpty)
        XCTAssertIdentical(recipe.cookingSession, session)
        XCTAssertNil(recipe.resumableCookingSession, "Nothing to resume before any progress")
    }

    @MainActor func testProgressIsSavedAndResumed() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        let recipe = try makeRecipe(repository: repository)
        let flour = try XCTUnwrap(recipe.orderedSections.first?.orderedIngredients.first?.id)

        let session = try repository.cookingSession(for: recipe)
        try repository.saveCookingProgress(session, stepIndex: 2, checkedIngredientIDs: [flour])

        // Reopen as if the app had been closed mid-cook.
        let reopened = try repository.cookingSession(for: recipe)
        XCTAssertIdentical(reopened, session)
        XCTAssertEqual(reopened.currentStepIndex, 2)
        XCTAssertEqual(reopened.checkedIngredientIDs, [flour])
        XCTAssertIdentical(recipe.resumableCookingSession, session)
    }

    @MainActor func testProgressIsClampedToWhatTheRecipeHas() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        let recipe = try makeRecipe(repository: repository)
        let session = try repository.cookingSession(for: recipe)
        try repository.saveCookingProgress(session, stepIndex: 99, checkedIngredientIDs: [UUID()])
        XCTAssertEqual(session.currentStepIndex, 2)
        XCTAssertTrue(session.checkedIngredientIDs.isEmpty, "IDs that aren't this recipe's ingredients are dropped")

        try repository.saveCookingProgress(session, stepIndex: -4, checkedIngredientIDs: [])
        XCTAssertEqual(session.currentStepIndex, 0)
    }

    @MainActor func testEditingTheRecipeShrinksSavedProgressOnResume() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        let recipe = try makeRecipe(steps: 5, repository: repository)
        let eggs = try XCTUnwrap(recipe.orderedSections.first?.orderedIngredients.last?.id)
        let session = try repository.cookingSession(for: recipe)
        try repository.saveCookingProgress(session, stepIndex: 4, checkedIngredientIDs: [eggs])

        var draft = RecipeDraft(recipe: recipe)
        draft.steps = Array(draft.steps.prefix(2))
        draft.sections[0].ingredients.removeLast()
        try repository.save(draft)

        let resumed = try repository.cookingSession(for: recipe)
        XCTAssertEqual(resumed.currentStepIndex, 1)
        XCTAssertTrue(resumed.checkedIngredientIDs.isEmpty)
    }

    @MainActor func testMarkAsCookedSetsStatusAndDate() throws {
        let later = Date(timeIntervalSince1970: 1_800_000_000)
        let repository = SwiftDataRecipeRepository(context: container.mainContext, now: { later })
        let recipe = try makeRecipe(repository: repository)
        XCTAssertEqual(recipe.status, .wantToTry)

        let session = try repository.cookingSession(for: recipe)
        try repository.saveCookingProgress(session, stepIndex: 2, checkedIngredientIDs: [])
        try repository.finishCooking(session, markAsCooked: true)

        XCTAssertEqual(recipe.status, .cooked)
        XCTAssertEqual(recipe.lastCookedAt, later)
        XCTAssertEqual(session.completedAt, later)
        XCTAssertNil(recipe.resumableCookingSession)
    }

    @MainActor func testMarkAsCookedKeepsRegularRotation() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        let recipe = try makeRecipe(repository: repository)
        recipe.status = .regularRotation
        try repository.finishCooking(try repository.cookingSession(for: recipe), markAsCooked: true)
        XCTAssertEqual(recipe.status, .regularRotation)
        XCTAssertNotNil(recipe.lastCookedAt)
    }

    @MainActor func testFinishingWithoutMarkingLeavesTheRecipeAlone() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        let recipe = try makeRecipe(repository: repository)
        try repository.finishCooking(try repository.cookingSession(for: recipe), markAsCooked: false)
        XCTAssertEqual(recipe.status, .wantToTry)
        XCTAssertNil(recipe.lastCookedAt)
    }

    @MainActor func testCookingAgainAfterFinishingStartsFresh() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        let recipe = try makeRecipe(repository: repository)
        let flour = try XCTUnwrap(recipe.orderedSections.first?.orderedIngredients.first?.id)
        let session = try repository.cookingSession(for: recipe)
        try repository.saveCookingProgress(session, stepIndex: 2, checkedIngredientIDs: [flour])
        try repository.finishCooking(session, markAsCooked: true)

        let next = try repository.cookingSession(for: recipe)
        XCTAssertEqual(next.currentStepIndex, 0)
        XCTAssertTrue(next.checkedIngredientIDs.isEmpty)
        XCTAssertNil(next.completedAt)
    }

    @MainActor func testStartOverForgetsProgress() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        let recipe = try makeRecipe(repository: repository)
        try repository.saveCookingProgress(try repository.cookingSession(for: recipe), stepIndex: 1, checkedIngredientIDs: [])
        try repository.discardCookingProgress(for: recipe)
        XCTAssertNil(recipe.cookingSession)
        XCTAssertEqual(try container.mainContext.fetchCount(FetchDescriptor<CookingSession>()), 0)
        XCTAssertEqual(try repository.cookingSession(for: recipe).currentStepIndex, 0)
    }

    @MainActor func testDeletingRecipeDeletesItsSession() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        let recipe = try makeRecipe(repository: repository)
        _ = try repository.cookingSession(for: recipe)
        try repository.delete(recipe)
        XCTAssertEqual(try container.mainContext.fetchCount(FetchDescriptor<CookingSession>()), 0)
    }
}

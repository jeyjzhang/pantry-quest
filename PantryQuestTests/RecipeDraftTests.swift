import XCTest
@testable import PantryQuest

final class RecipeDraftTests: XCTestCase {
    func testBlankDraftOnlyMissesTitle() {
        XCTAssertEqual(RecipeDraft().issues, [.missingTitle])
    }

    func testValidationCatchesBadLinkAndTimes() {
        var draft = RecipeDraft()
        draft.title = "Soup"
        draft.sourceURLText = "not a link"
        draft.prepMinutesText = "ten"
        draft.cookMinutesText = "99999999"
        XCTAssertEqual(draft.issues, [.invalidURL, .invalidPrepTime, .invalidCookTime])

        draft.sourceURLText = "example.com/soup"
        draft.prepMinutesText = " 10 "
        draft.cookMinutesText = ""
        XCTAssertTrue(draft.issues.isEmpty)
        XCTAssertEqual(draft.prepMinutes, 10)
        XCTAssertNil(draft.cookMinutes)
        XCTAssertEqual(draft.sourceURL?.absoluteString, "https://example.com/soup")
    }

    func testZeroMinutesIsAllowedButStoredAsUnknown() {
        var draft = RecipeDraft()
        draft.title = "Salad"
        draft.cookMinutesText = "0"
        XCTAssertTrue(draft.issues.isEmpty)
        XCTAssertNil(draft.cookMinutes)
    }

    func testCleaningDropsBlankRowsAndEmptySectionsButKeepsPartialLines() {
        var draft = RecipeDraft()
        draft.title = "  Pie  "
        draft.sections = [
            IngredientSectionDraft(title: " Dough ", ingredients: [
                IngredientDraft(quantity: "2", unit: "cups", name: " flour "),
                IngredientDraft(),
                IngredientDraft(name: "salt"),
            ]),
            IngredientSectionDraft(title: "Empty", ingredients: [IngredientDraft(), IngredientDraft(quantity: "  ")]),
        ]
        draft.steps = [StepDraft(text: "  Mix. "), StepDraft(text: "   ")]

        let clean = draft.cleaned()
        XCTAssertEqual(clean.title, "Pie")
        XCTAssertEqual(clean.sections.count, 1)
        XCTAssertEqual(clean.sections[0].title, "Dough")
        XCTAssertEqual(clean.sections[0].ingredients.map(\.name), ["flour", "salt"])
        XCTAssertEqual(clean.sections[0].ingredients[1].quantity, "")
        XCTAssertEqual(clean.steps.map(\.text), ["Mix."])
    }

    func testTagsAreSplitAndDeduplicated() {
        var draft = RecipeDraft()
        draft.addTags(from: "Weeknight, #spicy\nweeknight, Café")
        draft.addTags(from: "cafe, SPICY")
        XCTAssertEqual(draft.tagNames, ["Weeknight", "spicy", "Café"])
        draft.removeTag("WEEKNIGHT")
        XCTAssertEqual(draft.tagNames, ["spicy", "Café"])
    }

    func testIngredientEditingOperations() throws {
        var draft = RecipeDraft()
        let first = draft.sections[0].id
        let a = draft.sections[0].ingredients[0].id
        let b = try XCTUnwrap(draft.addIngredient(toSection: first))
        let between = try XCTUnwrap(draft.addIngredient(toSection: first, after: a))
        XCTAssertEqual(draft.sections[0].ingredients.map(\.id), [a, between, b])

        draft.moveIngredient(b, by: -1)
        XCTAssertEqual(draft.sections[0].ingredients.map(\.id), [a, b, between])
        draft.moveIngredient(a, by: -1)
        XCTAssertEqual(draft.sections[0].ingredients.first?.id, a, "Can't move above the top")

        draft.moveIngredients(inSection: first, from: IndexSet(integer: 2), to: 0)
        XCTAssertEqual(draft.sections[0].ingredients.map(\.id), [between, a, b])

        draft.addSection()
        let second = draft.sections[1].id
        draft.moveIngredient(a, toSection: second)
        XCTAssertEqual(draft.sections[0].ingredients.map(\.id), [between, b])
        XCTAssertEqual(draft.sections[1].ingredients.last?.id, a)

        draft.removeIngredient(b)
        XCTAssertNil(draft.location(ofIngredient: b))

        draft.removeSection(first)
        draft.removeSection(second)
        XCTAssertEqual(draft.sections.count, 1, "There is always one section to type into")
    }

    func testStepEditingOperations() {
        var draft = RecipeDraft()
        let one = draft.steps[0].id
        let three = draft.addStep()
        let two = draft.addStep(after: one)
        XCTAssertEqual(draft.steps.map(\.id), [one, two, three])
        draft.moveStep(three, by: -1)
        XCTAssertEqual(draft.steps.map(\.id), [one, three, two])
        draft.moveSteps(from: IndexSet(integer: 0), to: 3)
        XCTAssertEqual(draft.steps.map(\.id), [three, two, one])
        draft.removeStep(two)
        XCTAssertEqual(draft.steps.map(\.id), [three, one])
    }

    func testCollectionToggleKeepsOrderWithoutDuplicates() {
        var draft = RecipeDraft()
        let a = UUID(), b = UUID()
        draft.toggleCollection(a)
        draft.toggleCollection(b)
        draft.toggleCollection(a)
        XCTAssertEqual(draft.collectionIDs, [b])
    }

    func testDraftRoundTripsThroughJSON() throws {
        var draft = RecipeDraft()
        draft.title = "Toast"
        draft.imageData = Data([1, 2, 3])
        draft.status = .regularRotation
        draft.addTags(from: "breakfast")
        let stored = StoredDraft(draft: draft, savedAt: Date(timeIntervalSince1970: 1000))
        let decoded = try JSONDecoder().decode(StoredDraft.self, from: JSONEncoder().encode(stored))
        XCTAssertEqual(decoded, stored)
    }
}

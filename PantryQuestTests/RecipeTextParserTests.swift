import SwiftData
import XCTest
@testable import PantryQuest

/// Fixtures are original text written in the shapes real captions and notes take.
final class RecipeTextParserTests: XCTestCase {
    private let parser = HeuristicRecipeTextParser()

    // MARK: Fixtures

    private let structuredCaption = """
    Crispy Chili Garlic Noodles 🍜 ready in 15 minutes!

    Serves 2 | Prep: 5 min | Cook: 10 min
    Recipe by @cozy.stovetop

    INGREDIENTS 👇
    For the noodles:
    • 200g dried wheat noodles
    • 1 tbsp. neutral oil
    For the sauce:
    • 3 cloves garlic, minced
    • 1 ½ tbsp chili crisp
    • 2 tsp soy sauce
    • Salt, to taste

    METHOD
    1️⃣ Boil the noodles until just tender, then drain.
    2️⃣ Warm the oil and fry the garlic for 1 minute.
    3. Toss everything together and serve hot.

    Notes: Swap in rice noodles to keep it gluten free.

    Follow for more easy dinners! Link in bio 🔗
    #noodles #weeknight #spicy
    https://www.instagram.com/p/AbC123/
    """

    private let unlabelledNote = """
    Grandma's Lemon Loaf
    2 cups flour
    1 cup sugar
    3 large eggs
    1 lemon, zested
    1. Preheat the oven to 350°F.
    2. Mix everything and pour into a loaf pan.
    3. Bake 50 minutes.
    """

    // MARK: Structured captions

    func testStructuredCaptionSortsEveryPart() throws {
        let result = try parser.parse(structuredCaption)

        XCTAssertEqual(result.title, "Crispy Chili Garlic Noodles")
        XCTAssertEqual(result.summary, "ready in 15 minutes!")
        XCTAssertEqual(result.servings, "2")
        XCTAssertEqual(result.prepMinutes, 5)
        XCTAssertEqual(result.cookMinutes, 10)
        XCTAssertEqual(result.creatorName, "@cozy.stovetop")
        XCTAssertEqual(result.sourceURL?.absoluteString, "https://www.instagram.com/p/AbC123/")
        XCTAssertEqual(result.tags, ["noodles", "weeknight", "spicy"])
        XCTAssertTrue(result.foundHeadings)

        XCTAssertEqual(result.sections.map(\.title), ["For the noodles", "For the sauce"])
        let noodles = result.sections[0].ingredients
        XCTAssertEqual(noodles[0], .init(quantity: "200", unit: "g", name: "dried wheat noodles"))
        XCTAssertEqual(noodles[1], .init(quantity: "1", unit: "tbsp", name: "neutral oil"))
        let sauce = result.sections[1].ingredients
        XCTAssertEqual(sauce[0], .init(quantity: "3", unit: "cloves", name: "garlic", note: "minced"))
        XCTAssertEqual(sauce[1], .init(quantity: "1 ½", unit: "tbsp", name: "chili crisp"))
        XCTAssertEqual(sauce[3], .init(name: "Salt", note: "to taste"))
        XCTAssertFalse(sauce.contains(where: \.isUncertain), "Lines under a heading are not guesses")

        XCTAssertEqual(result.steps.map(\.text), [
            "Boil the noodles until just tender, then drain.",
            "Warm the oil and fry the garlic for 1 minute.",
            "Toss everything together and serve hot.",
        ])
        XCTAssertEqual(result.notes, ["Swap in rice noodles to keep it gluten free."])
        XCTAssertEqual(result.uncertainCount, 0)
    }

    func testSocialSignOffsAndLinksAreNotKeptAsRecipeText() throws {
        let result = try parser.parse(structuredCaption)
        let everything = result.notes + result.steps.map(\.text) + [result.summary ?? ""]
        XCTAssertFalse(everything.contains { $0.localizedCaseInsensitiveContains("follow") })
        XCTAssertFalse(everything.contains { $0.contains("http") || $0.contains("#") })
    }

    // MARK: Unlabelled text

    func testUnlabelledTextIsSortedByShapeAndMarkedForChecking() throws {
        let result = try parser.parse(unlabelledNote)

        XCTAssertEqual(result.title, "Grandma's Lemon Loaf")
        XCTAssertFalse(result.foundHeadings)
        XCTAssertEqual(result.ingredientCount, 4)
        XCTAssertEqual(result.sections[0].ingredients[2], .init(quantity: "3", name: "large eggs", isUncertain: true))
        XCTAssertEqual(result.steps.count, 3)
        XCTAssertEqual(result.steps[2].text, "Bake 50 minutes.")
        XCTAssertEqual(result.uncertainCount, 7, "Every line sorted without headings is a guess")
        XCTAssertNil(result.cookMinutes, "A step mentioning a time is not the recipe's cook time")
    }

    func testUnnumberedStepsAfterIngredientHeadingSwitchToSteps() throws {
        let result = try parser.parse("""
        Ingredients
        2 cups rice
        4 cups water
        Rinse the rice until the water runs clear.
        Simmer covered for 18 minutes.
        """)
        XCTAssertEqual(result.ingredientCount, 2)
        XCTAssertEqual(result.steps.map(\.text), ["Rinse the rice until the water runs clear.", "Simmer covered for 18 minutes."])
        XCTAssertTrue(result.steps[0].isUncertain)
    }

    func testInlineIngredientListIsSplitAndMarked() throws {
        let result = try parser.parse("Pancakes\nIngredients: 1 cup flour, 1 egg, 1 cup milk\nMethod: Whisk and fry.")
        XCTAssertEqual(result.sections.first?.ingredients.map(\.name), ["flour", "egg", "milk"])
        XCTAssertTrue(result.sections[0].ingredients.allSatisfy(\.isUncertain))
        XCTAssertEqual(result.steps.map(\.text), ["Whisk and fry."])
    }

    // MARK: Never inventing details

    func testMissingDetailsStayEmpty() throws {
        let result = try parser.parse("2 cups flour\n1 tsp salt\nMix.")
        XCTAssertNil(result.title, "The first line is an ingredient, so no title is guessed")
        XCTAssertNil(result.servings)
        XCTAssertNil(result.prepMinutes)
        XCTAssertNil(result.cookMinutes)
        XCTAssertNil(result.sourceURL)
        XCTAssertNil(result.creatorName)
    }

    func testDescriptionMentioningAmountsIsNotReadAsMetadata() throws {
        let result = try parser.parse("""
        Sunday Stew
        This makes 2 big bowls and is best eaten by the fire.
        Ingredients
        1 onion
        """)
        XCTAssertNil(result.servings)
        XCTAssertEqual(result.summary, "This makes 2 big bowls and is best eaten by the fire.")
    }

    func testStrayMentionIsNotTakenAsCreator() throws {
        let result = try parser.parse("Toast\nMade this with @a.friend today\n1 slice bread")
        XCTAssertNil(result.creatorName)
    }

    func testLongProseWithoutStructureFindsNothing() throws {
        let result = try parser.parse("We had the most wonderful soup at a little place by the harbour last summer and I still think about it every single week.")
        XCTAssertFalse(result.hasRecipeContent)
        XCTAssertTrue(ImportReport(parsed: result).foundNothing)
        XCTAssertNil(result.title, "A long sentence is not used as a title")
    }

    // MARK: Errors

    func testEmptyAndTagOnlyTextIsRejected() {
        XCTAssertThrowsError(try parser.parse("   \n\n ")) { XCTAssertEqual($0 as? RecipeTextParsingError, .empty) }
        XCTAssertThrowsError(try parser.parse("#food #yum 😋")) { XCTAssertEqual($0 as? RecipeTextParsingError, .empty) }
    }

    func testVeryLongTextIsRejected() {
        let long = String(repeating: "a", count: HeuristicRecipeTextParser.characterLimit + 1)
        XCTAssertThrowsError(try parser.parse(long)) {
            XCTAssertEqual($0 as? RecipeTextParsingError, .tooLong(limit: HeuristicRecipeTextParser.characterLimit))
        }
    }

    func testVeryLongRecipeStillParses() throws {
        let lines = (1...150).map { "\($0 % 9 + 1) cups ingredient \($0)" }
        let steps = (1...60).map { "\($0). Stir batch \($0) well." }
        let result = try parser.parse("Big Batch\nIngredients\n" + lines.joined(separator: "\n") + "\nMethod\n" + steps.joined(separator: "\n"))
        XCTAssertEqual(result.ingredientCount, 150)
        XCTAssertEqual(result.steps.count, 60)
    }

    // MARK: Line-level rules

    func testIngredientLines() {
        let cases: [(String, ParsedRecipe.Line)] = [
            ("1 1/2 cups flour, sifted", .init(quantity: "1 1/2", unit: "cups", name: "flour", note: "sifted")),
            ("½ tsp. salt", .init(quantity: "½", unit: "tsp", name: "salt")),
            ("2-3 cloves garlic", .init(quantity: "2-3", unit: "cloves", name: "garlic")),
            ("1 (14 oz) can tomatoes", .init(quantity: "1", unit: "can", name: "tomatoes", note: "14 oz")),
            ("2 cups of milk", .init(quantity: "2", unit: "cups", name: "milk")),
            ("1 lemon", .init(quantity: "1", name: "lemon")),
            ("3 cumin seeds", .init(quantity: "3", name: "cumin seeds")),
            ("olive oil (optional)", .init(name: "olive oil", note: "optional")),
        ]
        for (line, expected) in cases {
            XCTAssertEqual(IngredientLineParser.parse(line), expected, line)
        }
    }

    func testTimesAndStepNumbers() throws {
        let timed = try parser.parse("Soup\nPrep time 1 hr 15 mins\nCook time: 2 hours\nMethod\nBake 25 min until golden.")
        XCTAssertEqual(timed.prepMinutes, 75)
        XCTAssertEqual(timed.cookMinutes, 120)
        XCTAssertEqual(timed.steps.map(\.text), ["Bake 25 min until golden."])

        let numbered = try parser.parse("Method\nStep 1: Chop.\n2) Fry.\n3 - Serve.\n1.5 cups water")
        XCTAssertEqual(numbered.steps.map(\.text), ["Chop.", "Fry.", "Serve.", "1.5 cups water"])
    }

    // MARK: Draft and report

    func testDraftKeepsOriginalTextAndMarks() throws {
        let parsed = try parser.parse(unlabelledNote)
        let draft = RecipeDraft(parsed: parsed, originalText: unlabelledNote + "\n\n")

        XCTAssertEqual(draft.title, "Grandma's Lemon Loaf")
        XCTAssertEqual(draft.originalImportText, unlabelledNote)
        XCTAssertEqual(draft.importedFrom, .pastedText)
        XCTAssertEqual(draft.uncertainCount, 7)
        XCTAssertEqual(draft.sections[0].ingredients[0].unit, "cups")
        XCTAssertEqual(draft.prepMinutesText, "")
    }

    func testReportSummarizesFindings() throws {
        let report = ImportReport(parsed: try parser.parse(structuredCaption))
        XCTAssertEqual(report.ingredientCount, 6)
        XCTAssertEqual(report.sectionCount, 2)
        XCTAssertEqual(report.stepCount, 3)
        XCTAssertEqual(report.extras, ["servings", "prep time", "cook time", "3 tags", "a source link", "the creator", "notes"])
    }

    func testOlderStoredDraftsWithoutImportFieldStillDecode() throws {
        var json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(RecipeDraft())) as! [String: Any]
        json.removeValue(forKey: "importedFrom")
        let data = try JSONSerialization.data(withJSONObject: json)
        XCTAssertNil(try JSONDecoder().decode(RecipeDraft.self, from: data).importedFrom)
    }
}

/// Saving an imported draft records where it came from.
final class ImportSaveTests: XCTestCase {
    private var container: ModelContainer!

    @MainActor override func setUp() async throws {
        container = try PersistenceController.makeContainer(for: .preview)
    }

    override func tearDown() async throws {
        container = nil
    }

    @MainActor func testPastedRecipeWithoutCreditIsMarkedAsPastedText() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        var draft = RecipeDraft(parsed: try HeuristicRecipeTextParser().parse("Toast\n1 slice bread"), originalText: "Toast\n1 slice bread")
        draft.sections[0].ingredients[0].isUncertain = true

        let recipe = try repository.save(draft)

        XCTAssertEqual(recipe.source?.platform, .pastedText)
        XCTAssertEqual(recipe.originalImportText, "Toast\n1 slice bread")
        XCTAssertTrue(recipe.hasUncertainContent)
    }

    @MainActor func testPastedRecipeWithInstagramLinkCreditsInstagram() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        let text = "Toast\n1 slice bread\nhttps://instagram.com/reel/XYZ/"
        let recipe = try repository.save(RecipeDraft(parsed: try HeuristicRecipeTextParser().parse(text), originalText: text))

        XCTAssertEqual(recipe.source?.platform, .instagram)
        XCTAssertEqual(recipe.source?.normalizedURL, "instagram.com/p/XYZ")
        XCTAssertEqual(recipe.source?.importStatus, .notAttempted, "The link was saved, not fetched")
    }

    @MainActor func testHandWrittenRecipeStillHasNoSource() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        var draft = RecipeDraft()
        draft.title = "Toast"
        XCTAssertNil(try repository.save(draft).source)
    }
}

import SwiftData
import XCTest
@testable import PantryQuest

/// Original fixture pages written in the shapes real recipe sites publish.
final class RecipePageParserTests: XCTestCase {
    private let page = URL(string: "https://www.example.com/recipes/stew")!

    private let graphPage = """
    <html><head>
    <title>Sunday Stew | Example Kitchen</title>
    <meta property="og:site_name" content="Example Kitchen">
    <meta property="og:title" content="Sunday Stew">
    <script type="application/ld+json">
    {"@context":"https://schema.org","@graph":[
      {"@type":"WebPage","name":"Sunday Stew page"},
      {"@type":["Recipe","NewsArticle"],
       "name":"Sunday Beef &amp; Barley Stew",
       "description":"<p>A slow, cozy stew.</p>",
       "image":[{"@type":"ImageObject","url":"/img/stew.jpg"}],
       "author":[{"@type":"Person","name":"Rosa Field"}],
       "recipeYield":["6","6 bowls"],
       "prepTime":"PT20M","cookTime":"PT2H15M","totalTime":"PT2H35M",
       "recipeCategory":"Dinner","recipeCuisine":["Irish"],"keywords":"stew, barley, a very long keyword phrase that nobody needs",
       "recipeIngredient":["2 lb beef chuck, cubed","1 cup pearl barley","Salt &amp; pepper, to taste"],
       "recipeInstructions":[
         {"@type":"HowToSection","name":"Brown","itemListElement":[
           {"@type":"HowToStep","text":"Brown the beef in batches."},
           {"@type":"HowToStep","text":"Set aside."}]},
         {"@type":"HowToSection","name":"Simmer","itemListElement":[
           {"@type":"HowToStep","text":"Add barley and stock; simmer 2 hours."}]}
       ]}
    ]}
    </script></head><body>Visible page text is never read.</body></html>
    """

    func testReadsSchemaOrgRecipeFromGraph() {
        let metadata = RecipePageParser.parse(html: graphPage, pageURL: page)
        let recipe = try! XCTUnwrap(metadata.recipe)

        XCTAssertEqual(metadata.title, "Sunday Beef & Barley Stew")
        XCTAssertEqual(metadata.summary, "A slow, cozy stew.")
        XCTAssertEqual(metadata.siteName, "Example Kitchen")
        XCTAssertEqual(metadata.imageURL?.absoluteString, "https://www.example.com/img/stew.jpg")
        XCTAssertEqual(recipe.servings, "6 bowls")
        XCTAssertEqual(recipe.prepMinutes, 20)
        XCTAssertEqual(recipe.cookMinutes, 135)
        XCTAssertEqual(recipe.creatorName, "Rosa Field")
        XCTAssertEqual(recipe.tags, ["Dinner", "Irish", "stew", "barley"])
        XCTAssertEqual(recipe.sections.first?.ingredients, [
            .init(quantity: "2", unit: "lb", name: "beef chuck", note: "cubed"),
            .init(quantity: "1", unit: "cup", name: "pearl barley"),
            .init(name: "Salt & pepper", note: "to taste"),
        ])
        XCTAssertEqual(recipe.steps.map(\.text), [
            "Brown: Brown the beef in batches.",
            "Set aside.",
            "Simmer: Add barley and stock; simmer 2 hours.",
        ])
        XCTAssertEqual(recipe.uncertainCount, 0)
        XCTAssertTrue(metadata.hasRecipe)
    }

    func testInstructionsAsOneBlockAreSplitOnLineBreaksOnly() {
        let html = #"""
        <script type="application/ld+json">{"@type":"Recipe","name":"Toast","recipeIngredient":["1 slice bread"],
        "recipeInstructions":"Toast the bread.<br>Butter it. Eat it."}</script>
        """#
        let recipe = RecipePageParser.parse(html: html, pageURL: page).recipe
        XCTAssertEqual(recipe?.steps.map(\.text), ["Toast the bread.", "Butter it. Eat it."])
    }

    func testToleratesRawLineBreaksInsideJSON() {
        let html = "<script type=\"application/ld+json\">{\"@type\":\"Recipe\",\"name\":\"Soup\",\"description\":\"Line one\nline two\",\"recipeIngredient\":[\"water\"]}</script>"
        XCTAssertEqual(RecipePageParser.parse(html: html, pageURL: page).recipe?.title, "Soup")
    }

    func testOpenGraphOnlyPageHasNoRecipe() {
        let html = """
        <head><meta content="Grandma's Pie" property="og:title" />
        <meta name="description" content="A family pie &#8212; flaky.">
        <meta property='og:image' content='https://cdn.example.com/pie.jpg'></head>
        """
        let metadata = RecipePageParser.parse(html: html, pageURL: page)
        XCTAssertEqual(metadata.title, "Grandma's Pie")
        XCTAssertEqual(metadata.summary, "A family pie — flaky.")
        XCTAssertEqual(metadata.imageURL?.host(), "cdn.example.com")
        XCTAssertNil(metadata.recipe)
        XCTAssertFalse(metadata.hasRecipe)
    }

    func testPageWithNothingFallsBackToDocumentTitleOnly() {
        let metadata = RecipePageParser.parse(html: "<html><title> Plain Page </title><body>2 cups flour</body></html>", pageURL: page)
        XCTAssertEqual(metadata.title, "Plain Page")
        XCTAssertNil(metadata.summary)
        XCTAssertNil(metadata.recipe, "Body text is never scraped into a recipe")
    }

    func testMissingRecipeFieldsStayEmpty() {
        let html = #"<script type="application/ld+json">{"@type":"Recipe","name":"Rice","recipeIngredient":["1 cup rice"]}</script>"#
        let recipe = RecipePageParser.parse(html: html, pageURL: page).recipe
        XCTAssertNil(recipe?.prepMinutes)
        XCTAssertNil(recipe?.cookMinutes)
        XCTAssertNil(recipe?.servings)
        XCTAssertNil(recipe?.creatorName)
        XCTAssertEqual(recipe?.steps, [])
    }

    func testISODurations() {
        XCTAssertEqual(RecipePageParser.isoMinutes("PT1H30M"), 90)
        XCTAssertEqual(RecipePageParser.isoMinutes("P0DT0H20M"), 20)
        XCTAssertEqual(RecipePageParser.isoMinutes("PT90M"), 90)
        XCTAssertEqual(RecipePageParser.isoMinutes("P1D"), 1440)
        XCTAssertNil(RecipePageParser.isoMinutes("PT0M"))
        XCTAssertNil(RecipePageParser.isoMinutes("20 minutes"))
    }
}

final class LinkProviderTests: XCTestCase {
    func testSocialPostsAreNeverFetched() async {
        let fetcher = StubFetcher(html: "<title>x</title>")
        let provider = PublicPageMetadataProvider(fetcher: fetcher)
        for link in ["https://www.instagram.com/reel/ABC/", "https://m.instagram.com/p/ABC", "https://instagr.am/p/ABC",
                     "https://www.tiktok.com/@a/video/1", "https://x.com/a/status/1", "https://www.facebook.com/a/posts/1"] {
            do {
                _ = try await provider.metadata(for: URL(string: link)!)
                XCTFail("\(link) should not be read")
            } catch let problem as LinkReadProblem {
                guard case .socialPost = problem else { return XCTFail("\(link): \(problem)") }
            } catch {
                XCTFail("\(error)")
            }
        }
        XCTAssertEqual(fetcher.requests.count, 0, "No request is ever made for a social post")
        XCTAssertNil(LinkImportPolicy.reasonNotToRead(URL(string: "https://notinstagram.com/p/1")!))
    }

    func testPagesAreReadOverHTTPSWithoutCookies() async throws {
        let fetcher = StubFetcher(html: "<title>Hi</title>")
        _ = try await PublicPageMetadataProvider(fetcher: fetcher).metadata(for: URL(string: "http://example.com/a")!)
        XCTAssertEqual(fetcher.requests.first?.url?.scheme, "https")
        XCTAssertNil(fetcher.requests.first?.value(forHTTPHeaderField: "Cookie"))
    }

    func testRedirectToLoginOrSocialIsNotRead() async {
        for (final, expected) in [("https://example.com/accounts/login?next=/r", LinkReadProblem.loginRequired),
                                  ("https://www.instagram.com/p/XYZ/", .socialPost(platform: "Instagram"))] {
            let fetcher = StubFetcher(html: "<title>x</title>", finalURL: URL(string: final)!)
            do {
                _ = try await PublicPageMetadataProvider(fetcher: fetcher).metadata(for: URL(string: "https://short.example/r")!)
                XCTFail("Expected \(expected)")
            } catch {
                XCTAssertEqual(error as? LinkReadProblem, expected)
            }
        }
    }

    func testStatusCodesMapToFriendlyProblems() {
        XCTAssertNil(URLSessionFetcher.problem(forStatus: 200))
        XCTAssertEqual(URLSessionFetcher.problem(forStatus: 404), .notFound)
        XCTAssertEqual(URLSessionFetcher.problem(forStatus: 410), .notFound)
        XCTAssertEqual(URLSessionFetcher.problem(forStatus: 401), .loginRequired)
        XCTAssertEqual(URLSessionFetcher.problem(forStatus: 403), .blocked)
        XCTAssertEqual(URLSessionFetcher.problem(forStatus: 503), .serverError)
        XCTAssertEqual(URLSessionFetcher.problem(for: URLError(.notConnectedToInternet)) as? LinkReadProblem, .offline)
        XCTAssertEqual(URLSessionFetcher.problem(for: URLError(.timedOut)) as? LinkReadProblem, .timedOut)
        XCTAssertEqual(URLSessionFetcher.problem(for: URLError(.cannotFindHost)) as? LinkReadProblem, .siteUnreachable)
        XCTAssertTrue(URLSessionFetcher.problem(for: URLError(.cancelled)) is CancellationError)
        XCTAssertTrue(LinkReadProblem.offline.canRetry)
        XCTAssertFalse(LinkReadProblem.notFound.canRetry)
    }
}

final class LinkDraftTests: XCTestCase {
    private let url = URL(string: "https://www.example.com/recipes/stew?utm_source=x")!

    func testRecipePageMakesASucceededDraftWithCredit() {
        let metadata = LinkMetadata(finalURL: url, title: "Page", siteName: nil,
                                    recipe: ParsedRecipe(title: "Stew", sections: [.init(ingredients: [.init(name: "beef")])], creatorName: "Rosa"))
        let draft = RecipeDraft(link: url, metadata: metadata, imageData: nil)
        XCTAssertEqual(draft.title, "Stew")
        XCTAssertEqual(draft.sourceName, "example.com")
        XCTAssertEqual(draft.creatorName, "Rosa")
        XCTAssertEqual(draft.linkImport, LinkImportRecord(normalizedKey: "example.com/recipes/stew", status: .succeeded))
        XCTAssertNil(draft.originalImportText)
        XCTAssertEqual(draft.prepMinutesText, "")
    }

    func testPageWithoutRecipeIsPartial() {
        let draft = RecipeDraft(link: url, metadata: LinkMetadata(finalURL: url, title: "Pie"), imageData: nil)
        XCTAssertEqual(draft.title, "Pie")
        XCTAssertEqual(draft.linkImport?.status, .partial)
        XCTAssertEqual(draft.sections.first?.ingredients.first?.isBlank, true)
    }

    func testUnreadLinksRecordWhy() {
        let post = URL(string: "https://www.instagram.com/reel/ABC/")!
        let social = RecipeDraft(savedLink: post, problem: .socialPost(platform: "Instagram"))
        XCTAssertEqual(social.linkImport?.status, .notAttempted)
        XCTAssertEqual(social.sourceName, "Instagram")
        XCTAssertEqual(social.title, "", "No title is invented for an unread post")
        XCTAssertEqual(RecipeDraft(savedLink: url, problem: .notFound).linkImport?.status, .failed)
    }

    func testPastedCaptionKeepsTheLinkTheCookGave() throws {
        let base = RecipeDraft(savedLink: URL(string: "https://instagram.com/p/ABC")!, problem: .socialPost(platform: "Instagram"))
        let text = "Toast\n1 slice bread\nhttps://example.com/other"
        let pasted = RecipeDraft(parsed: try HeuristicRecipeTextParser().parse(text), originalText: text).addingLink(from: base)
        XCTAssertEqual(pasted.sourceURLText, "https://instagram.com/p/ABC")
        XCTAssertEqual(pasted.sourceName, "Instagram")
        XCTAssertEqual(pasted.title, "Toast")
        XCTAssertEqual(pasted.importedFrom, .pastedText)
        XCTAssertEqual(pasted.linkImport?.status, .notAttempted)
    }
}

final class LinkSaveTests: XCTestCase {
    private var container: ModelContainer!

    @MainActor override func setUp() async throws {
        container = try PersistenceController.makeContainer(for: .preview)
    }

    override func tearDown() async throws {
        container = nil
    }

    @MainActor func testSavedStatusComesFromTheRead() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        let url = URL(string: "https://example.com/pie")!
        var draft = RecipeDraft(link: url, metadata: LinkMetadata(finalURL: url, title: "Pie"), imageData: nil)
        draft.title = "Pie"
        let recipe = try repository.save(draft)
        XCTAssertEqual(recipe.source?.importStatus, .partial)
        XCTAssertEqual(recipe.source?.platform, .website)
        XCTAssertNotNil(recipe.source?.lastCheckedAt)
    }

    @MainActor func testEditingTheLinkDuringReviewDropsTheOldStatus() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        var draft = RecipeDraft(savedLink: URL(string: "https://example.com/gone")!, problem: .notFound)
        draft.title = "Mystery"
        draft.sourceURLText = "https://example.com/other"
        let recipe = try repository.save(draft)
        XCTAssertEqual(recipe.source?.importStatus, .notAttempted, "The failure was for a different link")
    }

    @MainActor func testInstagramCaptionSaveIsCreditedToInstagram() throws {
        let repository = SwiftDataRecipeRepository(context: container.mainContext)
        let base = RecipeDraft(savedLink: URL(string: "https://www.instagram.com/reel/ABC/?igsh=1")!, problem: .socialPost(platform: "Instagram"))
        let text = "Toast\n1 slice bread"
        let recipe = try repository.save(RecipeDraft(parsed: try HeuristicRecipeTextParser().parse(text), originalText: text).addingLink(from: base))
        XCTAssertEqual(recipe.source?.platform, .instagram)
        XCTAssertEqual(recipe.source?.importStatus, .notAttempted)
        XCTAssertEqual(recipe.source?.normalizedURL, "instagram.com/p/ABC")
        XCTAssertEqual(try repository.recipe(matchingSourceURL: URL(string: "https://instagram.com/p/ABC")!)?.id, recipe.id)
    }
}

/// Records requests and returns canned HTML; never touches the network.
private final class StubFetcher: HTTPFetching, @unchecked Sendable {
    private(set) var requests: [URLRequest] = []
    let html: String
    let finalURL: URL?
    let status: Int

    init(html: String, finalURL: URL? = nil, status: Int = 200) {
        self.html = html
        self.finalURL = finalURL
        self.status = status
    }

    func fetch(_ request: URLRequest, maxBytes: Int, accept: (String) -> Bool) async throws -> (Data, HTTPURLResponse) {
        requests.append(request)
        if let problem = URLSessionFetcher.problem(forStatus: status) { throw problem }
        let url = finalURL ?? request.url!
        let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: ["Content-Type": "text/html"])!
        return (Data(html.utf8), response)
    }
}

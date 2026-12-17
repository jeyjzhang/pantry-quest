import XCTest
@testable import PantryQuest

final class DomainTests: XCTestCase {
    func testNormalizedKeyStripsNoise() {
        let key = URLNormalizer.normalizedKey(for: URL(string: "HTTPS://WWW.Example.com/recipes/pie/?utm_source=x&b=2&a=1#top")!)
        XCTAssertEqual(key, "example.com/recipes/pie?a=1&b=2")
    }

    func testInstagramVariantsShareAKey() {
        let urls = [
            "https://www.instagram.com/p/ABC123/",
            "https://instagram.com/reel/ABC123?igsh=abc",
            "https://m.instagram.com/someone/p/ABC123/",
            "http://instagr.am/p/ABC123",
        ]
        let keys = Set(urls.compactMap { URLNormalizer.normalizedKey(for: URL(string: $0)!) })
        XCTAssertEqual(keys, ["instagram.com/p/ABC123"])
    }

    func testNonWebURLsAreRejected() {
        XCTAssertNil(URLNormalizer.normalizedKey(for: URL(string: "mailto:chef@example.com")!))
        XCTAssertNil(URLNormalizer.normalizedKey(for: URL(string: "file:///tmp/recipe.txt")!))
    }

    func testWebURLFromUserText() {
        XCTAssertEqual(URLNormalizer.webURL(from: "  example.com/pie ")?.absoluteString, "https://example.com/pie")
        XCTAssertNil(URLNormalizer.webURL(from: ""))
        XCTAssertNil(URLNormalizer.webURL(from: "not a url"))
        XCTAssertNil(URLNormalizer.webURL(from: "localhost"))
    }

    func testDurationFormatting() {
        XCTAssertNil(RecipeFormatting.duration(minutes: nil))
        XCTAssertNil(RecipeFormatting.duration(minutes: 0))
        XCTAssertNotNil(RecipeFormatting.duration(minutes: 75))
    }

    func testStableIndexIsDeterministic() {
        let a = RecipeFormatting.stableIndex(for: "Lentil Soup", modulo: 6)
        let b = RecipeFormatting.stableIndex(for: "Lentil Soup", modulo: 6)
        XCTAssertEqual(a, b)
        XCTAssertTrue((0..<6).contains(a))
    }

    func testIngredientMeasureTextHandlesMissingParts() {
        XCTAssertEqual(Ingredient(quantity: "2", unit: "cups", name: "flour", sortIndex: 0).measureText, "2 cups")
        XCTAssertEqual(Ingredient(quantity: "3", name: "eggs", sortIndex: 0).measureText, "3")
        XCTAssertNil(Ingredient(name: "salt", sortIndex: 0).measureText)
        XCTAssertEqual(Ingredient(name: "salt", note: "to taste", sortIndex: 0).spokenText, "salt, to taste")
    }

    func testTagNormalization() {
        XCTAssertEqual(Tag.normalize("  #Weeknight "), "weeknight")
        XCTAssertEqual(Tag.normalize("Café"), "cafe")
    }

    func testAllSpritesAreRectangular() {
        for sprite in SpriteLibrary.all {
            XCTAssertTrue(sprite.isRectangular, "\(sprite.name) has uneven rows")
            for row in sprite.rows {
                for key in row where key != "." {
                    XCTAssertNotNil(SpritePalette.color(for: key), "\(sprite.name) uses unknown palette key \(key)")
                }
            }
        }
    }
}

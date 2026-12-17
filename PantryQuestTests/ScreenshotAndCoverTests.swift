import UIKit
import XCTest
@testable import PantryQuest

final class ScreenshotTextLayoutTests: XCTestCase {
    /// A fragment on screen line `row`, spanning x from `from` to `to` (0–1).
    private func line(_ text: String, row: Int, from: CGFloat = 0.05, to: CGFloat = 0.5) -> ScreenshotTextLayout.Fragment {
        .init(text: text, box: CGRect(x: from, y: CGFloat(row) * 0.03, width: to - from, height: 0.02))
    }

    func testInstagramChromeIsRemovedAndCaptionKept() {
        let page = [
            line("9:41", row: 0, to: 0.12),
            line("cozy.stovetop • Follow", row: 2),
            line("Chili Garlic Noodles 🔥", row: 4),
            line("Ingredients:", row: 5, to: 0.25),
            line("2 tbsp chili crisp", row: 6, to: 0.35),
            line("salt to taste", row: 7, to: 0.3),
            line("1,204 likes", row: 9, to: 0.2),
            line("Liked by sam and others", row: 10),
            line("View all 87 comments", row: 11),
            line("3 days ago", row: 12, to: 0.2),
            line("Add a comment…", row: 13),
            line("Q", row: 14, to: 0.07),
        ]
        XCTAssertEqual(ScreenshotTextLayout.text(from: [page]), """
        Chili Garlic Noodles 🔥
        Ingredients:
        2 tbsp chili crisp
        salt to taste
        """)
    }

    func testWrappedCaptionLinesAreRejoinedButShortLinesAreNot() {
        let page = [
            line("1. Boil the noodles until just tender, then", row: 0, to: 0.95),
            line("drain and rinse with cold water.", row: 1, to: 0.6),
            line("2. Toss with the sauce.", row: 2, to: 0.45),
            line("1 tsp sugar", row: 4, to: 0.25),
            line("salt and pepper", row: 5, to: 0.3),
        ]
        XCTAssertEqual(ScreenshotTextLayout.lines(from: page), [
            "1. Boil the noodles until just tender, then drain and rinse with cold water.",
            "2. Toss with the sauce.",
            "1 tsp sugar",
            "salt and pepper",
        ])
    }

    func testAWideLineDoesNotSwallowANewListItem() {
        let page = [
            line("A cozy bowl for cold nights, ready in twenty", row: 0, to: 0.95),
            line("2 cups broth", row: 1, to: 0.3),
        ]
        XCTAssertEqual(ScreenshotTextLayout.lines(from: page).count, 2)
    }

    func testFragmentsOnOneLineJoinLeftToRight() {
        let page = [
            ScreenshotTextLayout.Fragment(text: "sauce", box: CGRect(x: 0.4, y: 0.1, width: 0.2, height: 0.02)),
            ScreenshotTextLayout.Fragment(text: "2 tbsp soy", box: CGRect(x: 0.05, y: 0.101, width: 0.3, height: 0.02)),
        ]
        XCTAssertEqual(ScreenshotTextLayout.lines(from: page), ["2 tbsp soy sauce"])
    }

    func testSeeMoreIsStripped() {
        XCTAssertEqual(ScreenshotTextLayout.stripSeeMore("Toss and serve… more"), "Toss and serve")
        XCTAssertEqual(ScreenshotTextLayout.stripSeeMore("Toss and serve...more"), "Toss and serve")
        XCTAssertEqual(ScreenshotTextLayout.stripSeeMore("Add more salt"), "Add more salt")
    }

    func testOverlappingScreenshotsDontRepeatLines() {
        let first = [line("Ingredients:", row: 0), line("2 eggs", row: 1, to: 0.2), line("1 cup milk", row: 2, to: 0.25)]
        let second = [line("1 cup milk", row: 0, to: 0.25), line("Method:", row: 1), line("1. Whisk.", row: 2, to: 0.2)]
        XCTAssertEqual(ScreenshotTextLayout.text(from: [first, second]), """
        Ingredients:
        2 eggs
        1 cup milk

        Method:
        1. Whisk.
        """)
    }

    func testOnlyChromeGivesNoText() {
        XCTAssertEqual(ScreenshotTextLayout.text(from: [[line("12:30", row: 0), line("Follow", row: 1)]]), "")
    }

    /// End to end through Apple's Vision on a rendered "screenshot". Skipped where
    /// the simulator can't run text recognition.
    func testVisionReadsARenderedCaption() async throws {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 900, height: 400))
        let image = renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 900, height: 400))
            let font = UIFont.systemFont(ofSize: 44)
            for (i, text) in ["Ingredients:", "2 cups flour", "1 tsp salt"].enumerated() {
                (text as NSString).draw(at: CGPoint(x: 40, y: 40 + i * 90), withAttributes: [.font: font, .foregroundColor: UIColor.black])
            }
        }
        let data = try XCTUnwrap(image.pngData())
        let fragments: [ScreenshotTextLayout.Fragment]
        do {
            fragments = try await VisionScreenshotReader().fragments(in: data)
        } catch {
            throw XCTSkip("Vision text recognition unavailable here: \(error)")
        }
        try XCTSkipIf(fragments.isEmpty, "Vision returned nothing on this simulator")
        let text = ScreenshotTextLayout.text(from: [fragments]).lowercased()
        XCTAssertTrue(text.contains("flour"), text)
        XCTAssertTrue(text.contains("salt"), text)
        let parsed = try HeuristicRecipeTextParser().parse(ScreenshotTextLayout.text(from: [fragments]))
        XCTAssertEqual(parsed.ingredientCount, 2)
    }

    func testUnreadableDataThrows() async {
        do {
            _ = try await VisionScreenshotReader().fragments(in: Data("not an image".utf8))
            XCTFail("Expected an error")
        } catch {
            XCTAssertEqual(error as? ScreenshotReadError, .unreadableImage)
        }
    }
}

/// Hands back canned text per image, keyed by the image's bytes; "bad" throws.
private struct FakeScreenshotReader: ScreenshotTextReading {
    var delay: Duration = .zero

    func fragments(in imageData: Data) async throws -> [ScreenshotTextLayout.Fragment] {
        if delay > .zero { try? await Task.sleep(for: delay) }
        let key = String(decoding: imageData, as: UTF8.self)
        if key == "bad" { throw ScreenshotReadError.unreadableImage }
        return [.init(text: key, box: CGRect(x: 0.05, y: 0.4, width: 0.5, height: 0.03))]
    }
}

final class ScreenshotBatchReaderTests: XCTestCase {
    private func loaders(_ keys: [String]) -> [@Sendable () async throws -> Data?] {
        keys.map { key in { Data(key.utf8) } }
    }

    func testOneBadScreenshotKeepsTheOthers() async {
        let outcome = await ScreenshotBatchReader.read(
            loaders(["2 cups rice", "bad", "Rinse the rice."]), with: FakeScreenshotReader()
        )
        XCTAssertEqual(outcome.text, "2 cups rice\n\nRinse the rice.")
        XCTAssertEqual(outcome.readCount, 2)
        XCTAssertEqual(outcome.failedCount, 1)
        XCTAssertFalse(outcome.stopped)
        let note = ScreenshotBatchReader.note(for: outcome) ?? ""
        XCTAssertTrue(note.contains("Read 2 screenshots"), note)
        XCTAssertTrue(note.contains("1 had no readable text"), note)
    }

    func testAllBadGivesNoTextAndNoNote() async {
        let outcome = await ScreenshotBatchReader.read(loaders(["bad", "bad"]), with: FakeScreenshotReader())
        XCTAssertEqual(outcome.text, "")
        XCTAssertEqual(outcome.failedCount, 2)
        XCTAssertNil(ScreenshotBatchReader.note(for: outcome))
    }

    func testMissingImageDataCountsAsFailed() async {
        let images: [@Sendable () async throws -> Data?] = [{ nil }, { Data("1 egg".utf8) }]
        let outcome = await ScreenshotBatchReader.read(images, with: FakeScreenshotReader())
        XCTAssertEqual(outcome.text, "1 egg")
        XCTAssertEqual(outcome.failedCount, 1)
    }

    func testStoppingKeepsWhatWasAlreadyRead() async {
        let reader = FakeScreenshotReader(delay: .milliseconds(150))
        let images = loaders(["1 onion", "2 carrots", "3 potatoes", "4 leeks"])
        let task = Task { await ScreenshotBatchReader.read(images, with: reader) }
        try? await Task.sleep(for: .milliseconds(220))
        task.cancel()
        let outcome = await task.value
        XCTAssertTrue(outcome.stopped)
        XCTAssertGreaterThanOrEqual(outcome.readCount, 1)
        XCTAssertTrue(outcome.text.hasPrefix("1 onion"), outcome.text)
        XCTAssertEqual(outcome.readCount + outcome.failedCount + outcome.skippedCount, 4)
        let note = ScreenshotBatchReader.note(for: outcome) ?? ""
        XCTAssertTrue(note.contains("Stopped before"), note)
    }
}

final class PixelArtCoverTests: XCTestCase {
    private func photo(_ draw: (CGContext) -> Void) -> Data {
        UIGraphicsImageRenderer(size: CGSize(width: 400, height: 300)).image { draw($0.cgContext) }.jpegData(compressionQuality: 0.9)!
    }

    func testCoverIsSmallAndUsesOnlyThePalette() throws {
        let data = photo { context in
            UIColor(red: 0.9, green: 0.2, blue: 0.15, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 0, width: 200, height: 300))
            UIColor(red: 0.3, green: 0.6, blue: 0.25, alpha: 1).setFill()
            context.fill(CGRect(x: 200, y: 0, width: 200, height: 300))
        }
        let cover = try XCTUnwrap(PixelArtRenderer.render(data))
        let cgImage = try XCTUnwrap(cover.cgImage)
        let (width, height) = PixelArtRenderer.Grid.card.size
        XCTAssertEqual(cgImage.width, width)
        XCTAssertEqual(cgImage.height, height)

        let bytes = try XCTUnwrap(cgImage.dataProvider?.data as Data?)
        let palette = Set(PixelArtRenderer.palette.map { "\($0.r),\($0.g),\($0.b)" })
        for i in stride(from: 0, to: bytes.count, by: 4) {
            XCTAssertTrue(palette.contains("\(bytes[i]),\(bytes[i + 1]),\(bytes[i + 2])"))
        }
        // The left half stays red-ish, the right half green-ish.
        let left = (20 * width + 6) * 4
        let right = (20 * width + 50) * 4
        XCTAssertGreaterThan(bytes[left], bytes[left + 1])
        XCTAssertGreaterThan(bytes[right + 1], bytes[right])
    }

    func testNonImageDataGivesNoCover() {
        XCTAssertNil(PixelArtRenderer.render(Data("nope".utf8)))
    }

    func testCacheReturnsTheSameCover() throws {
        let data = photo { context in
            UIColor.orange.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 400, height: 300))
        }
        let cache = PixelArtCache()
        let id = UUID()
        let first = try XCTUnwrap(cache.cover(for: id, imageVersion: 1, imageData: data))
        XCTAssertTrue(first === cache.cover(for: id, imageVersion: 1, imageData: Data()), "Hits never read the photo")
        XCTAssertTrue(first === cache.cached(recipeID: id, imageVersion: 1, grid: .card) ?? nil)
        XCTAssertNil(cache.cached(recipeID: id, imageVersion: 2, grid: .card), "A new photo version misses")
    }
}

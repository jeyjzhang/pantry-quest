import CoreGraphics
import Foundation
import ImageIO
import SwiftUI
import Vision

/// Reads the text in screenshots (e.g. an Instagram caption) on the device.
/// Nothing is uploaded; this uses Apple's Vision text recognition.
protocol ScreenshotTextReading: Sendable {
    /// The positioned lines of text Vision found in one image.
    func fragments(in imageData: Data) async throws -> [ScreenshotTextLayout.Fragment]
}

enum ScreenshotReadError: LocalizedError, Equatable {
    case unreadableImage
    case noText

    var errorDescription: String? {
        switch self {
        case .unreadableImage: "That image couldn't be opened. Try another screenshot."
        case .noText: "We couldn't find any text in those screenshots. Try a screenshot where the caption is fully expanded (tap “more” first)."
        }
    }
}

struct VisionScreenshotReader: ScreenshotTextReading {
    func fragments(in imageData: Data) async throws -> [ScreenshotTextLayout.Fragment] {
        try await Task.detached(priority: .userInitiated) {
            let options = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: 3000,
            ] as CFDictionary
            guard let source = ImageDownsampler.imageSource(for: imageData),
                  let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options)
            else { throw ScreenshotReadError.unreadableImage }

            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.automaticallyDetectsLanguage = true
            try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])

            return (request.results ?? []).compactMap { observation in
                guard let candidate = observation.topCandidates(1).first else { return nil }
                // Vision's origin is bottom-left; flip so y grows downward like the screen.
                let box = observation.boundingBox
                return ScreenshotTextLayout.Fragment(
                    text: candidate.string,
                    box: CGRect(x: box.minX, y: 1 - box.maxY, width: box.width, height: box.height)
                )
            }
        }.value
    }
}

/// Reads several screenshots in order, keeping whatever could be read. One bad image
/// doesn't throw away the others, and stopping keeps the pages already read.
enum ScreenshotBatchReader {
    struct Outcome: Equatable {
        /// The joined text of every page that read; empty if none did.
        var text: String
        var readCount: Int
        var failedCount: Int
        /// Screenshots never reached because reading was stopped.
        var skippedCount: Int
        var stopped: Bool { skippedCount > 0 }
    }

    /// `images` loads each screenshot's data when called, so a stop skips loading too.
    static func read(
        _ images: [@Sendable () async throws -> Data?],
        with reader: any ScreenshotTextReading
    ) async -> Outcome {
        var pages: [[ScreenshotTextLayout.Fragment]] = []
        var failed = 0
        for (index, load) in images.enumerated() {
            if Task.isCancelled {
                return outcome(pages, failed: failed, skipped: images.count - index)
            }
            do {
                guard let data = try await load() else { throw ScreenshotReadError.unreadableImage }
                let fragments = try await reader.fragments(in: data)
                // A stop that arrived while this image was being read still counts it as read.
                if fragments.isEmpty { failed += 1 } else { pages.append(fragments) }
            } catch {
                if Task.isCancelled {
                    return outcome(pages, failed: failed, skipped: images.count - index)
                }
                failed += 1
            }
        }
        return outcome(pages, failed: failed, skipped: 0)
    }

    private static func outcome(_ pages: [[ScreenshotTextLayout.Fragment]], failed: Int, skipped: Int) -> Outcome {
        let text = ScreenshotTextLayout.text(from: pages)
        return Outcome(text: text, readCount: text.isEmpty ? 0 : pages.count, failedCount: failed + (text.isEmpty ? pages.count : 0), skippedCount: skipped)
    }

    /// What to tell the cook after reading. Nil when nothing was read and nothing is worth saying.
    static func note(for outcome: Outcome) -> String? {
        guard outcome.readCount > 0 else { return nil }
        let read = outcome.readCount == 1 ? "1 screenshot" : "\(outcome.readCount) screenshots"
        var parts = ["Read \(read)."]
        if outcome.failedCount > 0 {
            parts.append(outcome.failedCount == 1
                ? "1 had no readable text, so it was skipped."
                : "\(outcome.failedCount) had no readable text, so they were skipped.")
        }
        if outcome.stopped {
            parts.append("Stopped before the last \(outcome.skippedCount == 1 ? "one" : "\(outcome.skippedCount)").")
        }
        parts.append("Check the text above for misread words, then sort it.")
        return parts.joined(separator: " ")
    }
}

/// Turns recognized fragments into recipe text: reading order, app chrome removed,
/// wrapped lines rejoined, and overlap between consecutive screenshots dropped.
/// Pure and deterministic so it can be unit tested without images.
enum ScreenshotTextLayout {
    struct Fragment: Equatable, Sendable {
        var text: String
        /// Normalized 0–1 rect, origin top-left.
        var box: CGRect
    }

    struct Row: Equatable {
        var text: String
        var minX: CGFloat
        var maxX: CGFloat
        var width: CGFloat { maxX - minX }
    }

    /// Joins pages (one per screenshot, in order) into editable recipe text.
    static func text(from pages: [[Fragment]]) -> String {
        var output: [String] = []
        var previousPage: Set<String> = []
        for page in pages {
            let lines = lines(from: page)
            // Screenshots taken while scrolling repeat a few lines; keep the first copy.
            let fresh = lines.filter { !previousPage.contains(normalized($0)) }
            if !output.isEmpty, !fresh.isEmpty { output.append("") }
            output.append(contentsOf: fresh)
            previousPage = Set(lines.map(normalized))
        }
        return output.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// One screenshot: rows in reading order, chrome removed, wraps rejoined.
    static func lines(from fragments: [Fragment]) -> [String] {
        let allRows = rows(from: fragments)
        // The widest line on screen (interface lines included) marks the text column;
        // a caption line that nearly reaches it most likely wrapped onto the next one.
        let columnWidth = allRows.map(\.width).max() ?? 1
        let rows = allRows.filter { !isChrome($0.text) }
        guard !rows.isEmpty else { return [] }

        var lines: [String] = []
        var previous: Row?
        for row in rows {
            let text = stripSeeMore(row.text)
            guard !text.isEmpty else { continue }
            if let prev = previous, let last = lines.last,
               prev.width >= columnWidth * 0.82,
               !endsSentence(last),
               !startsNewItem(text) {
                lines[lines.count - 1] = last.hasSuffix("-") ? String(last.dropLast()) + text : last + " " + text
            } else {
                lines.append(text)
            }
            previous = row
        }
        return lines
    }

    /// Groups fragments that sit on the same line, top to bottom, left to right.
    static func rows(from fragments: [Fragment]) -> [Row] {
        let sorted = fragments
            .filter { !$0.text.trimmingCharacters(in: .whitespaces).isEmpty }
            .sorted { $0.box.midY < $1.box.midY }
        var groups: [[Fragment]] = []
        for fragment in sorted {
            if let last = groups.last?.last,
               abs(last.box.midY - fragment.box.midY) < min(last.box.height, fragment.box.height) * 0.5 {
                groups[groups.count - 1].append(fragment)
            } else {
                groups.append([fragment])
            }
        }
        return groups.map { group in
            let ordered = group.sorted { $0.box.minX < $1.box.minX }
            return Row(
                text: ordered.map { $0.text.trimmingCharacters(in: .whitespaces) }.joined(separator: " "),
                minX: ordered.map(\.box.minX).min() ?? 0,
                maxX: ordered.map(\.box.maxX).max() ?? 0
            )
        }
    }

    // MARK: Rules

    /// Instagram/TikTok interface text, counts, times and stray icon glyphs.
    static func isChrome(_ line: String) -> Bool {
        let text = line.trimmingCharacters(in: .whitespaces)
        let lower = text.lowercased()
        if text.count <= 2, !text.contains(where: \.isNumber) { return true }
        if chromePhrases.contains(lower) { return true }
        return chromePatterns.contains { lower.range(of: $0, options: .regularExpression) != nil }
    }

    private static let chromePhrases: Set<String> = [
        "more", "see more", "see translation", "translate", "follow", "following", "reply", "send",
        "share", "save", "suggested for you", "sponsored", "see all", "audio", "reels", "reel",
        "message", "edited", "pinned", "liked by the creator", "author", "view insights", "boost post",
    ]

    private static let chromePatterns: [String] = [
        #"^\d{1,2}:\d{2}(\s?[ap]\.?m\.?)?$"#,                                           // status-bar clock
        #"^[\d.,]+\s*[kmb]?$"#,                                                          // bare counts
        #"^[\d.,]+\s*[kmb]?\s+(likes?|comments?|views?|plays?|shares?|reposts?|saves?)$"#,
        #"^liked by\b"#,
        #"^view (all )?[\d,.]+[kmb]? (more )?(comments?|replies)"#,
        #"^(view|hide) (\d+ )?(more )?repl(y|ies)"#,
        #"^add a comment"#,
        #"^original audio\b"#,
        #"^paid partnership\b"#,
        #"^[\w.]+\s*[•·]\s*(follow|original audio|following)\b"#,                      // "name • Follow"
        #"^\d+\s*(s|m|h|d|w|y|sec|secs|min|mins|minutes?|hrs?|hours?|days?|wks?|weeks?|years?)(\s+ago)?$"#,
        #"^(jan|feb|mar|apr|may|jun|jul|aug|sep|sept|oct|nov|dec)[a-z]*\.?\s+\d{1,2}(,\s*\d{4})?$"#,
    ]

    /// Removes a trailing "… more" / "...more" left by a collapsed caption.
    static func stripSeeMore(_ line: String) -> String {
        line.replacingOccurrences(of: #"\s*(\.\.\.|…)\s*more$"#, with: "", options: [.regularExpression, .caseInsensitive])
            .trimmingCharacters(in: .whitespaces)
    }

    private static func endsSentence(_ line: String) -> Bool {
        guard let last = line.last else { return true }
        return ".!?:;)".contains(last) || last.unicodeScalars.contains { $0.properties.isEmojiPresentation }
    }

    /// Lines that begin a new item and must never be glued onto the line above.
    private static func startsNewItem(_ line: String) -> Bool {
        guard let first = line.first else { return true }
        if first.isNumber || "•-*–—▪◦·✔✓>#@".contains(first) { return true }
        if first.unicodeScalars.contains(where: { $0.properties.isEmojiPresentation }) { return true }
        if IngredientLineParser.startsWithQuantity(line) { return true }
        let lower = line.lowercased()
        return ["ingredients", "instructions", "method", "directions", "steps", "notes", "for the "]
            .contains { lower.hasPrefix($0) }
    }

    private static func normalized(_ line: String) -> String {
        line.lowercased().filter { $0.isLetter || $0.isNumber }
    }
}

// MARK: - Environment

private struct ScreenshotTextReaderKey: EnvironmentKey {
    static let defaultValue: any ScreenshotTextReading = VisionScreenshotReader()
}

extension EnvironmentValues {
    var screenshotTextReader: any ScreenshotTextReading {
        get { self[ScreenshotTextReaderKey.self] }
        set { self[ScreenshotTextReaderKey.self] = newValue }
    }
}

import Foundation

/// Data derived from a recipe and stored on it so lists stay fast: a small photo
/// thumbnail and a folded search index. Both are rebuilt on every save and built
/// lazily for recipes saved before they existed.
extension Recipe {
    static let thumbnailMaxPixelSize = 300

    /// Sets the full photo. The thumbnail and `imageVersion` change only when the
    /// photo itself changes. Returns true when it did.
    @discardableResult
    func setPhoto(_ data: Data?) -> Bool {
        if data == imageData {
            // Unchanged; a recipe from before thumbnails existed gets one now.
            if needsPhotoBackfill { applyBackfilledThumbnail(data.flatMap(Recipe.makeThumbnail(from:))) }
            return false
        }
        imageData = data
        thumbnailData = data.flatMap(Recipe.makeThumbnail(from:))
        imageVersion = max(imageVersion, 0) + 1
        return true
    }

    /// Records the result of the one-time thumbnail check for an older recipe.
    func applyBackfilledThumbnail(_ thumbnail: Data?) {
        guard needsPhotoBackfill else { return }
        thumbnailData = thumbnail
        imageVersion = 1
    }

    /// A ~300px JPEG for covers. Safe to call off the main thread.
    static func makeThumbnail(from data: Data) -> Data? {
        ImageDownsampler.jpegData(from: data, maxPixelSize: thumbnailMaxPixelSize, quality: 0.75)
    }

    // MARK: Search index

    /// Builds the index from the recipe's relationships (faults them in).
    func makeSearchIndex() -> String {
        RecipeSearchIndex.build(
            title: title,
            ingredientNames: orderedSections.flatMap { $0.orderedIngredients.map(\.name) },
            tags: sortedTags.map { (name: $0.name, normalizedName: $0.normalizedName) },
            notes: notes,
            summary: summary
        )
    }

    /// Rebuilds the stored index; returns true when it changed.
    @discardableResult
    func refreshSearchIndex() -> Bool {
        let fresh = makeSearchIndex()
        guard fresh != searchIndex else { return false }
        searchIndex = fresh
        return true
    }

    var hasCurrentSearchIndex: Bool { RecipeSearchIndex.isCurrent(searchIndex) }

    /// The stored index, or one built on the spot (without storing) when it is missing or stale.
    var currentSearchIndex: String {
        hasCurrentSearchIndex ? searchIndex : makeSearchIndex()
    }
}

/// The text format of `Recipe.searchIndex`: a version line, then one line per
/// searchable field, `kind␟folded␟display`. Display text is kept so match notes
/// ("Ingredient: Chickpeas") never need to fault relationships.
enum RecipeSearchIndex {
    /// Bump to rebuild every index after a format change.
    static let formatVersion = "pq-search-1"

    enum Kind: Character {
        case title = "t", ingredient = "i", tag = "g", notes = "n", summary = "d"
    }

    struct Field: Equatable {
        let kind: Kind
        let folded: String
        let display: String
    }

    private static let lineSeparator: Character = "\n"
    private static let partSeparator: Character = "\u{1F}"

    static func isCurrent(_ index: String) -> Bool {
        index.hasPrefix(formatVersion + "\n") || index == formatVersion
    }

    static func build(
        title: String,
        ingredientNames: [String],
        tags: [(name: String, normalizedName: String)],
        notes: String?,
        summary: String?
    ) -> String {
        var lines = [formatVersion]
        func add(_ kind: Kind, folded: String, display: String) {
            lines.append("\(kind.rawValue)\(partSeparator)\(clean(folded))\(partSeparator)\(clean(display))")
        }
        add(.title, folded: RecipeLibraryFilter.fold(title), display: title)
        for name in ingredientNames {
            add(.ingredient, folded: RecipeLibraryFilter.fold(name), display: name)
        }
        for tag in tags {
            add(.tag, folded: tag.normalizedName, display: "#\(tag.name)")
        }
        // Long texts keep no display copy: their notes say only where the word was found.
        if let notes, !notes.isEmpty {
            add(.notes, folded: RecipeLibraryFilter.fold(notes), display: "")
        }
        if let summary, !summary.isEmpty {
            add(.summary, folded: RecipeLibraryFilter.fold(summary), display: "")
        }
        return lines.joined(separator: String(lineSeparator))
    }

    /// The fields of an index in recipe order, or nil when it isn't in the current format.
    /// Splits on UTF-8 bytes (both separators are ASCII), which is far cheaper than by Character.
    static func fields(in index: String) -> [Field]? {
        guard isCurrent(index) else { return nil }
        var fields: [Field] = []
        let newline = UInt8(ascii: "\n"), unit: UInt8 = 0x1F
        for line in index.utf8.split(separator: newline).dropFirst() {
            let parts = line.split(separator: unit, maxSplits: 2, omittingEmptySubsequences: false)
            guard parts.count == 3, parts[0].count == 1, let byte = parts[0].first,
                  let kind = Kind(rawValue: Character(Unicode.Scalar(byte)))
            else { continue }
            fields.append(Field(kind: kind, folded: String(Substring(parts[1])), display: String(Substring(parts[2]))))
        }
        return fields
    }

    /// The first field (in recipe order) whose folded text contains `term`, building strings
    /// only for that field.
    static func firstField(containing term: String, in index: String) -> Field? {
        guard isCurrent(index) else { return nil }
        let newline = UInt8(ascii: "\n"), unit: UInt8 = 0x1F
        for line in index.utf8.split(separator: newline).dropFirst() {
            guard let kindByte = line.first,
                  let kind = Kind(rawValue: Character(Unicode.Scalar(kindByte))),
                  let firstUnit = line.firstIndex(of: unit),
                  let secondUnit = line[line.index(after: firstUnit)...].firstIndex(of: unit)
            else { continue }
            let folded = Substring(line[line.index(after: firstUnit)..<secondUnit])
            guard folded.contains(term) else { continue }
            let display = Substring(line[line.index(after: secondUnit)...])
            return Field(kind: kind, folded: String(folded), display: String(display))
        }
        return nil
    }

    /// True when the index lists a tag with this `Tag.normalizedName`.
    static func containsTag(_ normalizedName: String, in index: String) -> Bool {
        index.contains("\(lineSeparator)\(Kind.tag.rawValue)\(partSeparator)\(clean(normalizedName))\(partSeparator)")
    }

    /// Separators inside text become spaces; search terms are alphanumeric, so nothing is lost.
    private static func clean(_ text: String) -> String {
        guard text.contains(where: { $0 == lineSeparator || $0 == partSeparator || $0 == "\r" || $0 == "\r\n" }) else {
            return text
        }
        return String(text.map { $0 == lineSeparator || $0 == partSeparator || $0 == "\r" || $0 == "\r\n" ? " " : $0 })
    }
}

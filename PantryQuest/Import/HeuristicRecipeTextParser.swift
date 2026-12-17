import Foundation

/// An on-device, rule-based parser for pasted recipe text such as captions and notes.
///
/// Rules of the road:
/// - It only rearranges text that is present. Nothing is looked up or invented.
/// - Anything it had to guess (no headings to go on, an odd-looking line) is marked uncertain
///   so the review screen can point it out.
/// - The caller keeps the original text, so a bad sort never loses anything.
struct HeuristicRecipeTextParser: RecipeTextParsing {
    static let characterLimit = 20_000

    func parse(_ text: String) throws -> ParsedRecipe {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw RecipeTextParsingError.empty }
        guard trimmed.count <= Self.characterLimit else {
            throw RecipeTextParsingError.tooLong(limit: Self.characterLimit)
        }
        var state = ParseState()
        state.run(on: trimmed)
        guard state.result.title != nil || state.result.hasRecipeContent || state.result.summary != nil else {
            throw RecipeTextParsingError.empty
        }
        return state.result
    }
}

// MARK: - Parse state machine

private struct ParseState {
    enum Mode { case unknown, ingredients, steps, notes }

    var result = ParsedRecipe()
    var mode: Mode = .unknown
    var summaryLines: [String] = []
    var sawContent = false

    mutating func run(on text: String) {
        let prepared = TextCleaner.prepare(text)
        extractLinks(from: prepared)
        for rawLine in prepared.components(separatedBy: .newlines) {
            handle(rawLine)
        }
        finish()
    }

    // MARK: Whole-text passes

    private mutating func extractLinks(from text: String) {
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        let range = NSRange(text.startIndex..., in: text)
        let firstWebLink = detector?.matches(in: text, range: range)
            .compactMap(\.url)
            .first { ["http", "https"].contains($0.scheme?.lowercased() ?? "") }
        result.sourceURL = firstWebLink
    }

    // MARK: Lines

    private mutating func handle(_ rawLine: String) {
        let withoutLinksOrTags = collectTags(from: TextCleaner.removeLinks(from: rawLine))
        let line = TextCleaner.stripDecoration(withoutLinksOrTags)
        guard !line.isEmpty, !TextCleaner.isSocialFiller(line) else { return }

        if let creator = Patterns.creator(in: line) {
            result.creatorName = result.creatorName ?? creator
            if line.count <= 60 { return }
        }
        if consumeMetadata(line) { return }

        if let heading = Patterns.heading(in: line) {
            result.foundHeadings = true
            mode = heading.mode
            if let rest = heading.remainder { handleInlineList(rest) }
            return
        }

        switch mode {
        case .unknown: classifyUnlabelled(line, titleParts: TextCleaner.splitAtInteriorEmoji(withoutLinksOrTags))
        case .ingredients: addIngredientOrSection(line)
        case .steps: addStep(line, uncertain: false)
        case .notes: result.notes.append(line)
        }
    }

    /// "Ingredients: 2 eggs, 1 cup flour, salt" on a single line.
    private mutating func handleInlineList(_ text: String) {
        switch mode {
        case .ingredients:
            let parts = text.split(whereSeparator: { $0 == "," || $0 == ";" })
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
            for part in parts {
                addIngredient(part, uncertain: parts.count > 1)
            }
        case .steps: addStep(text, uncertain: false)
        case .notes: result.notes.append(text)
        case .unknown: classifyUnlabelled(text, titleParts: nil)
        }
    }

    private mutating func collectTags(from line: String) -> String {
        let (remaining, tags) = TextCleaner.extractHashtags(from: line)
        for tag in tags where !result.tags.contains(where: { $0.caseInsensitiveCompare(tag) == .orderedSame }) {
            result.tags.append(tag)
        }
        return remaining
    }

    /// Servings and times, read only from lines that are clearly metadata
    /// ("Serves 4", "Prep: 10 min | Cook: 20 min"), never from steps or descriptions.
    /// Returns true when the line was used up.
    private mutating func consumeMetadata(_ line: String) -> Bool {
        guard Patterns.isMetadataLine(line) else { return false }
        var matched = false
        if let servings = Patterns.servings(in: line) {
            result.servings = result.servings ?? servings
            matched = true
        }
        let prep = Patterns.minutes(after: Patterns.prepLabel, in: line)
        if let prep {
            result.prepMinutes = result.prepMinutes ?? prep
            matched = true
        }
        // "Cook 20 min" alone could be a step, so the loose form needs company on the line.
        let loose = prep != nil || line.contains("|") || line.contains("•")
        if let cook = Patterns.minutes(after: loose ? Patterns.cookLabelLoose : Patterns.cookLabel, in: line) {
            result.cookMinutes = result.cookMinutes ?? cook
            matched = true
        }
        if Patterns.minutes(after: Patterns.totalLabel, in: line) != nil { matched = true }
        return matched
    }

    /// No heading has told us what this is, so judge by its shape. Every guess is uncertain.
    /// - Parameter titleParts: the line split at an emoji in its middle, used only for the title.
    private mutating func classifyUnlabelled(_ line: String, titleParts: (head: String, tail: String)?) {
        let isFirstLine = result.title == nil && summaryLines.isEmpty && !sawContent
        if Patterns.startsWithStepNumber(line) {
            addStep(line, uncertain: true)
        } else if IngredientLineParser.looksLikeIngredient(line) {
            addIngredient(line, uncertain: true)
        } else if !isFirstLine, Patterns.isInstruction(line, afterContent: sawContent) {
            addStep(line, uncertain: true)
        } else if !sawContent {
            if isFirstLine, let parts = titleParts, Patterns.isTitleShaped(parts.head) {
                // "Crispy garlic noodles 🍜 ready in 15!" → title + description.
                result.title = TextCleaner.tidyTitle(parts.head)
                if !parts.tail.isEmpty { summaryLines.append(parts.tail) }
            } else if isFirstLine, Patterns.isTitleShaped(line) {
                result.title = TextCleaner.tidyTitle(line)
            } else {
                summaryLines.append(line)
            }
        } else {
            result.notes.append(line)
        }
    }

    private mutating func addIngredientOrSection(_ line: String) {
        if let title = Patterns.subsectionTitle(in: line) {
            result.sections.append(ParsedRecipe.Section(title: title))
            return
        }
        // Unlabelled steps often follow the ingredient list directly ("1. Preheat the oven…").
        if Patterns.startsWithStepNumber(line)
            || !IngredientLineParser.startsWithQuantity(line) && Patterns.isInstruction(line, afterContent: true) {
            mode = .steps
            addStep(line, uncertain: true)
            return
        }
        addIngredient(line, uncertain: line.count > 100)
    }

    private mutating func addIngredient(_ line: String, uncertain: Bool) {
        var parsed = IngredientLineParser.parse(line)
        parsed.isUncertain = uncertain || parsed.name.isEmpty
        if parsed.name.isEmpty {
            parsed = ParsedRecipe.Line(name: line, isUncertain: true)
        }
        if result.sections.isEmpty { result.sections.append(ParsedRecipe.Section()) }
        result.sections[result.sections.count - 1].ingredients.append(parsed)
        sawContent = true
    }

    private mutating func addStep(_ line: String, uncertain: Bool) {
        let text = Patterns.removeStepNumber(from: line)
        guard !text.isEmpty else { return }
        result.steps.append(ParsedRecipe.Step(text: text, isUncertain: uncertain))
        sawContent = true
    }

    private mutating func finish() {
        result.sections.removeAll { $0.ingredients.isEmpty }
        if !summaryLines.isEmpty {
            result.summary = summaryLines.joined(separator: " ")
        }
    }
}

// MARK: - Line patterns

private enum Patterns {
    struct Heading {
        var mode: ParseState.Mode
        var remainder: String?
    }

    private static let ingredientHeadings = [
        "ingredients", "ingredient list", "what you need", "what you'll need", "you'll need", "you will need",
        "shopping list",
    ]
    private static let stepHeadings = [
        "instructions", "directions", "method", "steps", "preparation", "how to make it", "how to make",
        "how to", "to make", "recipe steps",
    ]
    private static let noteHeadings = ["notes", "note", "tips", "tip", "cook's notes", "chef's notes", "storage"]

    static func heading(in line: String) -> Heading? {
        let lowered = line.lowercased()
        for (words, mode) in [(ingredientHeadings, ParseState.Mode.ingredients), (stepHeadings, .steps), (noteHeadings, .notes)] {
            for word in words {
                guard lowered.hasPrefix(word) else { continue }
                let rest = line.dropFirst(word.count)
                let trimmedRest = rest.trimmingCharacters(in: .whitespaces)
                // "Ingredients", "INGREDIENTS:", "Method -"
                if trimmedRest.isEmpty || trimmedRest.allSatisfy({ ":-–—".contains($0) }) {
                    return Heading(mode: mode, remainder: nil)
                }
                // "Ingredients: 2 eggs, flour" / "Note: freezes well"
                if let first = trimmedRest.first, ":–—".contains(first) || trimmedRest.hasPrefix("- ") {
                    let remainder = trimmedRest.drop { ":-–— ".contains($0) }
                    return Heading(mode: mode, remainder: remainder.isEmpty ? nil : String(remainder))
                }
                // "Ingredients (serves 4)" / "Ingredients for 4 people:"
                if trimmedRest.hasPrefix("("), trimmedRest.hasSuffix(")") || trimmedRest.hasSuffix("):") {
                    return Heading(mode: mode, remainder: nil)
                }
                if mode == .ingredients, rest.hasPrefix(" for "), line.count <= 40 {
                    return Heading(mode: mode, remainder: nil)
                }
            }
        }
        return nil
    }

    /// "For the sauce:", "Dough:", "FILLING" inside an ingredient list.
    static func subsectionTitle(in line: String) -> String? {
        guard line.count <= 40, !IngredientLineParser.startsWithQuantity(line) else { return nil }
        let lowered = line.lowercased()
        if line.hasSuffix(":") {
            return String(line.dropLast()).trimmingCharacters(in: .whitespaces)
        }
        if lowered.hasPrefix("for the ") || lowered.hasPrefix("for ") && line.split(separator: " ").count <= 4 {
            return line
        }
        return nil
    }

    // "1. Mix", "1) Mix", "2: Add", "3 - Bake", "1.Preheat", "Step 4 Serve". Not "1.5 cups" or "1 - 2 cups".
    private static let stepNumber = try! NSRegularExpression(
        pattern: #"^(?:step\s*\d{1,2}\s*[:.)\-–]?|\d{1,2}\s*[.):\-–](?=\s*[^\d\s]))\s*"#,
        options: [.caseInsensitive]
    )

    static func startsWithStepNumber(_ line: String) -> Bool {
        stepNumber.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)) != nil
    }

    static func removeStepNumber(from line: String) -> String {
        let range = NSRange(line.startIndex..., in: line)
        return stepNumber.stringByReplacingMatches(in: line, range: range, withTemplate: "")
            .trimmingCharacters(in: .whitespaces)
    }

    /// Sentences that tell you to do something. Before any ingredient or step only a line that
    /// opens with a cooking word counts, so a long description isn't mistaken for a step.
    static func isInstruction(_ line: String, afterContent: Bool) -> Bool {
        let words = line.split(separator: " ")
        guard let first = words.first?.lowercased().trimmingCharacters(in: .punctuationCharacters) else { return false }
        if cookingVerbs.contains(first) && words.count >= 3 { return true }
        return afterContent && line.count > 70 && words.count >= 8
    }

    private static let cookingVerbs: Set<String> = [
        "add", "bake", "beat", "blend", "boil", "bring", "brown", "chop", "combine", "cook", "cool", "cover",
        "cut", "dice", "drain", "drizzle", "fold", "fry", "garnish", "grate", "grill", "heat", "knead", "let",
        "marinate", "mash", "melt", "mix", "place", "pour", "preheat", "reduce", "remove", "rest", "roast",
        "roll", "saute", "sauté", "season", "serve", "set", "simmer", "slice", "spread", "sprinkle", "stir",
        "strain", "taste", "toast", "top", "toss", "transfer", "turn", "whisk", "wrap",
        "in", "then", "meanwhile", "once", "while", "when", "after", "finally", "next", "first", "using",
        "make", "put", "prepare", "pat", "peel", "crack", "squeeze", "spoon", "scoop", "shape", "form",
        "divide", "flip", "chill", "refrigerate", "freeze", "soak", "rinse", "wash", "pulse", "puree", "purée",
        "steam", "sear", "line", "grease", "brush", "dust", "coat", "dip", "stuff", "fill", "assemble",
        "enjoy", "allow", "keep", "repeat", "return", "adjust", "massage", "smash", "crush", "zest",
    ]

    static func isTitleShaped(_ line: String) -> Bool {
        let words = line.split(separator: " ")
        guard (1...12).contains(words.count), line.count <= 80 else { return false }
        // Two full sentences read as a description, not a title.
        let sentenceEnds = line.filter { ".!?".contains($0) }.count
        return sentenceEnds <= 1
    }

    // MARK: Metadata

    static let prepLabel = #"prep(?:aration)?(?:\s*time)?"#
    /// "Cook time 20 min", "Bake: 25 min". Plain "Bake 25 min" is usually a step.
    static let cookLabel = #"(?:cook(?:ing)?|bake|baking)(?:\s*time\b|\s*(?=[:\-–]))"#
    static let cookLabelLoose = #"(?:cook(?:ing)?|bake|baking)(?:\s*time)?"#
    static let totalLabel = #"total(?:\s*time)?"#

    private static let metadataStarts = [
        "serves", "serving", "yield", "makes", "prep", "cook", "bake", "baking", "total", "time", "ready in",
    ]

    /// A line that is about servings or times, rather than a step that happens to mention them.
    static func isMetadataLine(_ line: String) -> Bool {
        let lowered = line.lowercased()
        return metadataStarts.contains(where: lowered.hasPrefix) || line.contains("|") && line.count <= 120
    }

    private static let duration = #"(?:(\d+(?:\.\d+)?)\s*(?:hours?|hrs?|h)\b)?\s*(?:(\d+)\s*(?:minutes?|mins?|m)\b)?"#

    /// "Prep time: 1 hr 15 min" → 75.
    static func minutes(after label: String, in line: String) -> Int? {
        let pattern = "\\b" + label + #"\s*[:\-–]?\s*"# + duration
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
              let match = regex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)) else { return nil }
        let hours = Range(match.range(at: 1), in: line).flatMap { Double(line[$0]) }
        let mins = Range(match.range(at: 2), in: line).flatMap { Int(line[$0]) }
        guard hours != nil || mins != nil else { return nil }
        let total = Int(((hours ?? 0) * 60).rounded()) + (mins ?? 0)
        guard total > 0, total <= RecipeDraft.maximumMinutes else { return nil }
        return total
    }

    private static let servingsRegex = try! NSRegularExpression(
        pattern: #"\b(?:serves|servings?|yields?|makes)\b\s*[:\-–]?\s*(?:about\s+)?(\d[^|,;.\n]{0,30})"#,
        options: [.caseInsensitive]
    )

    /// "Serves 4–6", "Makes 12 cookies", "Servings: 2".
    static func servings(in line: String) -> String? {
        guard let match = servingsRegex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)),
              let range = Range(match.range(at: 1), in: line) else { return nil }
        var value = String(line[range])
        // Don't swallow a following "Prep 10 min" on the same line.
        if let cut = value.range(of: #"\s+(?:prep|cook|bake|total)\b"#, options: [.regularExpression, .caseInsensitive]) {
            value = String(value[..<cut.lowerBound])
        }
        let cleaned = value.trimmingCharacters(in: .whitespaces.union(.punctuationCharacters))
        return cleaned.isEmpty ? nil : cleaned
    }

    private static let creatorRegex = try! NSRegularExpression(
        pattern: #"\b(?:recipe\s+by|by|via|credit(?:s)?\s*(?:to)?|from|adapted\s+from|inspired\s+by)\s*[:\-]?\s*(@[A-Za-z0-9._]{2,30})"#,
        options: [.caseInsensitive]
    )

    /// Only an explicit credit such as "recipe by @name" counts; a stray @mention does not.
    static func creator(in line: String) -> String? {
        guard let match = creatorRegex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)),
              let range = Range(match.range(at: 1), in: line) else { return nil }
        return String(line[range]).trimmingCharacters(in: CharacterSet(charactersIn: "."))
    }
}

// MARK: - Ingredient lines

enum IngredientLineParser {
    private static let fractionChars = "¼½¾⅐⅑⅒⅓⅔⅕⅖⅗⅘⅙⅚⅛⅜⅝⅞"
    private static let number = #"(?:\d+\s+\d+/\d+|\d+/\d+|\d+(?:[.,]\d+)?\s*[¼½¾⅓⅔⅛⅜⅝⅞]?|[¼½¾⅐⅑⅒⅓⅔⅕⅖⅗⅘⅙⅚⅛⅜⅝⅞])"#
    private static let quantityRegex = try! NSRegularExpression(
        pattern: "^(" + number + #"(?:\s*(?:-|–|to)\s*"# + number + ")?)"
    )

    static let units: [String] = [
        "fl oz", "fluid ounces", "fluid ounce",
        "tablespoons", "tablespoon", "tbsp", "tbs", "tbsps", "teaspoons", "teaspoon", "tsp", "tsps",
        "cups", "cup", "c",
        "grams", "gram", "g", "kilograms", "kilogram", "kg", "milligrams", "mg",
        "millilitres", "milliliters", "millilitre", "milliliter", "ml", "litres", "liters", "litre", "liter", "l",
        "ounces", "ounce", "oz", "pounds", "pound", "lbs", "lb",
        "pinches", "pinch", "dashes", "dash", "cloves", "clove", "cans", "can", "tins", "tin", "jars", "jar",
        "packages", "package", "pkg", "packets", "packet", "sticks", "stick", "slices", "slice",
        "bunches", "bunch", "handfuls", "handful", "pieces", "piece", "sprigs", "sprig", "heads", "head",
        "stalks", "stalk", "quarts", "quart", "qt", "pints", "pint", "pt", "sheets", "sheet", "bags", "bag",
        "bottles", "bottle", "drops", "drop", "knobs", "knob", "inches", "inch", "large", "medium", "small",
    ]

    /// Sizes describe the ingredient but read naturally as a unit ("2 large eggs").
    private static let sizeWords: Set<String> = ["large", "medium", "small"]

    static func startsWithQuantity(_ line: String) -> Bool {
        quantityRegex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)) != nil
    }

    static func looksLikeIngredient(_ line: String) -> Bool {
        let words = line.split(separator: " ")
        let lowered = line.lowercased()
        if startsWithQuantity(line) {
            // "2 hours later, stir" is not an ingredient.
            return words.count <= 12 && !lowered.contains(" minutes") && !lowered.contains(" hours")
        }
        let quantityWords = ["a pinch", "pinch of", "a handful", "handful of", "a dash", "dash of", "a few", "a splash"]
        if quantityWords.contains(where: lowered.hasPrefix) { return true }
        // "Salt and pepper, to taste" / "olive oil, for frying"
        return lowered.hasSuffix("to taste") || lowered.contains(", for ") && words.count <= 8
    }

    static func parse(_ line: String) -> ParsedRecipe.Line {
        var rest = line.trimmingCharacters(in: .whitespaces)
        var quantity: String?
        var unit: String?
        var notes: [String] = []

        if let match = quantityRegex.firstMatch(in: rest, range: NSRange(rest.startIndex..., in: rest)),
           let range = Range(match.range, in: rest) {
            quantity = rest[range].trimmingCharacters(in: .whitespaces)
            rest = String(rest[range.upperBound...]).trimmingCharacters(in: .whitespaces)

            // "1 (14 oz) can tomatoes": keep the size as a note.
            if rest.hasPrefix("("), let close = rest.firstIndex(of: ")") {
                notes.append(String(rest[rest.index(after: rest.startIndex)..<close]))
                rest = String(rest[rest.index(after: close)...]).trimmingCharacters(in: .whitespaces)
            }
            if let found = leadingUnit(in: rest) {
                unit = sizeWords.contains(found.unit) ? nil : found.unit
                if unit != nil { rest = found.remainder }
            }
        }

        // "of" after a unit: "2 cups of flour".
        if unit != nil, rest.lowercased().hasPrefix("of ") { rest = String(rest.dropFirst(3)) }

        // Trailing "(optional)" or "(about 2 cups)".
        if rest.hasSuffix(")"), let open = rest.lastIndex(of: "(") {
            let inner = rest[rest.index(after: open)..<rest.index(before: rest.endIndex)]
            if !inner.isEmpty { notes.append(String(inner)) }
            rest = String(rest[..<open]).trimmingCharacters(in: .whitespaces)
        }
        // "onion, finely diced"
        if let comma = rest.firstIndex(of: ",") {
            let after = rest[rest.index(after: comma)...].trimmingCharacters(in: .whitespaces)
            let before = rest[..<comma].trimmingCharacters(in: .whitespaces)
            if !before.isEmpty, !after.isEmpty, after.count <= 50 {
                notes.append(after)
                rest = before
            }
        }

        return ParsedRecipe.Line(
            quantity: quantity,
            unit: unit,
            name: rest.trimmingCharacters(in: .whitespaces.union(CharacterSet(charactersIn: ",;"))),
            note: notes.isEmpty ? nil : notes.joined(separator: "; ")
        )
    }

    /// Matches the longest unit word at the start of the text, e.g. "tbsp." or "200g" leftovers like "g flour".
    private static func leadingUnit(in text: String) -> (unit: String, remainder: String)? {
        let lowered = text.lowercased()
        for candidate in units.sorted(by: { $0.count > $1.count }) {
            guard lowered.hasPrefix(candidate) else { continue }
            var end = text.index(text.startIndex, offsetBy: candidate.count)
            if end < text.endIndex, text[end] == "." { end = text.index(after: end) }
            // Must be a whole word: "cups" yes, "cumin" no.
            if end < text.endIndex, text[end].isLetter { continue }
            let remainder = text[end...].trimmingCharacters(in: .whitespaces)
            guard !remainder.isEmpty else { return nil }
            return (String(text[text.startIndex..<end]).trimmingCharacters(in: CharacterSet(charactersIn: ".")), remainder)
        }
        return nil
    }
}

// MARK: - Cleaning

private enum TextCleaner {
    /// Normalizes line endings and invisible characters, and turns keycap digits into "1.".
    static func prepare(_ text: String) -> String {
        var s = text.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
        for invisible in ["\u{200B}", "\u{200C}", "\u{2060}", "\u{FEFF}", "\u{00AD}"] {
            s = s.replacingOccurrences(of: invisible, with: "")
        }
        s = s.replacingOccurrences(of: "\u{00A0}", with: " ")
        // Keycap emoji such as 1️⃣ become "1." so they read as step numbers.
        s = s.replacingOccurrences(of: "\u{FE0F}\u{20E3}", with: "\u{20E3}")
        if let keycap = try? NSRegularExpression(pattern: "(\\d)\u{20E3}") {
            s = keycap.stringByReplacingMatches(in: s, range: NSRange(s.startIndex..., in: s), withTemplate: "$1. ")
        }
        return s
    }

    private static let linkRegex = try! NSRegularExpression(pattern: #"(?:https?://|www\.)\S+"#, options: [.caseInsensitive])

    static func removeLinks(from line: String) -> String {
        linkRegex.stringByReplacingMatches(in: line, range: NSRange(line.startIndex..., in: line), withTemplate: "")
    }

    private static let hashtagRegex = try! NSRegularExpression(pattern: #"(?<![\w&])#([\p{L}\p{N}_]{2,40})"#)

    static func extractHashtags(from line: String) -> (String, [String]) {
        let range = NSRange(line.startIndex..., in: line)
        let tags = hashtagRegex.matches(in: line, range: range).compactMap { match in
            Range(match.range(at: 1), in: line).map { String(line[$0]) }
        }
        let stripped = hashtagRegex.stringByReplacingMatches(in: line, range: range, withTemplate: "")
        return (stripped, tags)
    }

    /// Strips list bullets, checkboxes and emoji at the ends, and repeated spaces.
    static func stripDecoration(_ line: String) -> String {
        var characters = Array(line)
        let bullets: Set<Character> = ["-", "•", "*", "–", "—", "·", "▪", "▫", "◦", "‣", "○", "●", "□", "☐", "✓", "✔", "→", ">", "~", "+"]
        func isNoise(_ c: Character) -> Bool { bullets.contains(c) || isEmoji(c) || c.isWhitespace }
        while let first = characters.first, isNoise(first) {
            characters.removeFirst()
        }
        while let last = characters.last, isEmoji(last) || last.isWhitespace || last == "*" || last == "_" {
            characters.removeLast()
        }
        let joined = String(characters).filter { !isEmoji($0) }
        return joined.split(whereSeparator: { $0 == " " || $0 == "\t" }).joined(separator: " ")
            .trimmingCharacters(in: .whitespaces)
    }

    /// "Garlic noodles 🍜 ready in 15!" → ("Garlic noodles", "ready in 15!"); nil when there is no such emoji.
    static func splitAtInteriorEmoji(_ line: String) -> (head: String, tail: String)? {
        let cleaned = Array(line.trimmingCharacters(in: .whitespaces))
        guard let index = cleaned.indices.first(where: { $0 > 0 && isEmoji(cleaned[$0]) }) else { return nil }
        let head = stripDecoration(String(cleaned[..<index]))
        let tail = stripDecoration(String(cleaned[index...]))
        guard head.split(separator: " ").count >= 2 else { return nil }
        return (head, tail)
    }

    static func isEmoji(_ c: Character) -> Bool {
        guard let first = c.unicodeScalars.first else { return false }
        if first.properties.isEmojiPresentation { return true }
        // Text-style symbols turned into emoji by a variation selector, e.g. ✔️ or ▪️ (but not digits).
        return first.properties.isEmoji && !first.isASCII && c.unicodeScalars.contains("\u{FE0F}")
    }

    /// Typical caption sign-offs that are never part of the recipe.
    static func isSocialFiller(_ line: String) -> Bool {
        let lowered = line.lowercased()
        let phrases = [
            "follow for more", "follow me", "link in bio", "save this", "save for later", "share with",
            "tag a friend", "tag someone", "comment below", "let me know in the comments", "like and save",
            "turn on notifications", "don't forget to", "double tap",
        ]
        return line.count <= 120 && phrases.contains(where: lowered.contains)
    }

    /// Titles from captions are often SHOUTED; soften those, otherwise keep the writer's casing.
    static func tidyTitle(_ line: String) -> String {
        let trimmed = line.trimmingCharacters(in: CharacterSet(charactersIn: ":!.-– ").union(.whitespaces))
        let letters = trimmed.filter(\.isLetter)
        if letters.count > 3, letters == letters.uppercased() {
            return trimmed.lowercased().capitalized
        }
        return trimmed
    }
}

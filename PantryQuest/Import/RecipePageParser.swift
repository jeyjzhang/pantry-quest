import Foundation

/// Reads the metadata a page publishes for sharing: a schema.org `Recipe` in JSON-LD
/// (what recipe sites provide for search engines) and Open Graph preview tags.
/// The visible page body is never scraped.
enum RecipePageParser {
    static func parse(html: String, pageURL: URL) -> LinkMetadata {
        let meta = metaTags(in: html)
        var metadata = LinkMetadata(finalURL: pageURL)
        metadata.title = (meta["og:title"] ?? meta["twitter:title"] ?? documentTitle(in: html)).flatMap(clean)
        metadata.summary = (meta["og:description"] ?? meta["description"] ?? meta["twitter:description"]).flatMap(clean)
        metadata.siteName = meta["og:site_name"].flatMap(clean)
        metadata.imageURL = (meta["og:image:secure_url"] ?? meta["og:image"] ?? meta["twitter:image"])
            .flatMap { resolve($0, against: pageURL) }

        if let object = recipeObjects(in: html).first {
            let recipe = recipe(from: object, pageURL: pageURL)
            metadata.recipe = recipe.parsed
            // The recipe's own name, description and photo are more specific than the page's.
            metadata.title = recipe.parsed.title ?? metadata.title
            metadata.summary = recipe.parsed.summary ?? metadata.summary
            metadata.imageURL = recipe.imageURL ?? metadata.imageURL
        }
        return metadata
    }

    // MARK: - JSON-LD

    static func recipeObjects(in html: String) -> [[String: Any]] {
        let pattern = #"<script[^>]*type\s*=\s*["']?application/ld\+json["']?[^>]*>(.*?)</script>"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]) else {
            return []
        }
        let range = NSRange(html.startIndex..., in: html)
        var found: [[String: Any]] = []
        for match in regex.matches(in: html, range: range) {
            guard let bodyRange = Range(match.range(at: 1), in: html) else { continue }
            guard let json = decodeJSON(String(html[bodyRange])) else { continue }
            collectRecipes(in: json, into: &found, depth: 0)
        }
        return found
    }

    /// Sites sometimes publish slightly broken JSON (raw line breaks in strings); tolerate that.
    private static func decodeJSON(_ text: String) -> Any? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "<!--", with: "").replacingOccurrences(of: "-->", with: "")
        for candidate in [trimmed, trimmed.replacingOccurrences(of: "\n", with: " ").replacingOccurrences(of: "\t", with: " ")] {
            if let data = candidate.data(using: .utf8),
               let object = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]) {
                return object
            }
        }
        return nil
    }

    private static func collectRecipes(in value: Any, into found: inout [[String: Any]], depth: Int) {
        guard depth < 6 else { return }
        if let array = value as? [Any] {
            for item in array { collectRecipes(in: item, into: &found, depth: depth + 1) }
        } else if let object = value as? [String: Any] {
            if isType(object["@type"], "Recipe") {
                found.append(object)
                return
            }
            for key in ["@graph", "mainEntity", "mainEntityOfPage", "itemListElement", "item"] {
                if let nested = object[key] { collectRecipes(in: nested, into: &found, depth: depth + 1) }
            }
        }
    }

    private static func isType(_ value: Any?, _ name: String) -> Bool {
        if let string = value as? String { return string.caseInsensitiveCompare(name) == .orderedSame || string.hasSuffix("/" + name) }
        if let array = value as? [Any] { return array.contains { isType($0, name) } }
        return false
    }

    private static func recipe(from object: [String: Any], pageURL: URL) -> (parsed: ParsedRecipe, imageURL: URL?) {
        var parsed = ParsedRecipe()
        parsed.foundHeadings = true
        parsed.title = string(object["name"]).flatMap(clean)
        parsed.summary = string(object["description"]).flatMap(clean)
        parsed.servings = yield(object["recipeYield"] ?? object["yield"])
        parsed.prepMinutes = string(object["prepTime"]).flatMap(isoMinutes)
        parsed.cookMinutes = string(object["cookTime"]).flatMap(isoMinutes)
        parsed.creatorName = names(object["author"]).flatMap(clean)

        let lines = strings(object["recipeIngredient"] ?? object["ingredients"])
            .compactMap(clean)
            .map { line -> ParsedRecipe.Line in
                var parsedLine = IngredientLineParser.parse(line)
                if parsedLine.name.isEmpty { parsedLine = ParsedRecipe.Line(name: line, isUncertain: true) }
                return parsedLine
            }
        if !lines.isEmpty { parsed.sections = [ParsedRecipe.Section(ingredients: lines)] }
        parsed.steps = steps(object["recipeInstructions"])

        var tags: [String] = []
        for key in ["recipeCategory", "recipeCuisine"] {
            tags += strings(object[key]).flatMap(splitList)
        }
        tags += strings(object["keywords"]).flatMap(splitList).prefix(5)
        var seen = Set<String>()
        parsed.tags = tags.compactMap(clean)
            .filter { $0.count <= 30 && seen.insert($0.lowercased()).inserted }
            .prefix(8)
            .map { $0 }

        return (parsed, imageURL(object["image"], pageURL: pageURL))
    }

    private static func steps(_ value: Any?) -> [ParsedRecipe.Step] {
        var result: [ParsedRecipe.Step] = []
        func add(_ text: String?, prefix: String? = nil) {
            guard let text = text.flatMap(clean) else { return }
            let full = prefix.map { "\($0): \(text)" } ?? text
            result.append(ParsedRecipe.Step(text: full))
        }
        func walk(_ value: Any?) {
            switch value {
            case let text as String:
                // One block of text: split on line breaks or list items, never on sentences.
                for line in htmlListItems(text) { add(line) }
            case let array as [Any]:
                for item in array { walk(item) }
            case let object as [String: Any]:
                if isType(object["@type"], "HowToSection") {
                    let name = string(object["name"]).flatMap(clean)
                    let before = result.count
                    walk(object["itemListElement"])
                    if let name, result.count > before {
                        result[before].text = "\(name): \(result[before].text)"
                    }
                } else {
                    add(string(object["text"]) ?? string(object["name"]))
                }
            default:
                break
            }
        }
        walk(value)
        return result
    }

    private static func htmlListItems(_ text: String) -> [String] {
        let separated = text
            .replacingOccurrences(of: #"<\s*(br|/p|/li|/div)\s*/?>"#, with: "\n", options: [.regularExpression, .caseInsensitive])
        return separated.components(separatedBy: .newlines)
    }

    // MARK: - Schema.org value shapes

    private static func string(_ value: Any?) -> String? {
        switch value {
        case let text as String: text
        case let number as NSNumber: number.stringValue
        case let array as [Any]: array.lazy.compactMap { string($0) }.first
        case let object as [String: Any]: string(object["@value"] ?? object["name"] ?? object["text"])
        default: nil
        }
    }

    private static func strings(_ value: Any?) -> [String] {
        switch value {
        case let text as String: [text]
        case let array as [Any]: array.compactMap { string($0) }
        case let other?: string(other).map { [$0] } ?? []
        default: []
        }
    }

    private static func names(_ value: Any?) -> String? {
        let all: [String]
        switch value {
        case let array as [Any]: all = array.compactMap { string($0) }
        default: all = string(value).map { [$0] } ?? []
        }
        return all.isEmpty ? nil : all.joined(separator: ", ")
    }

    /// "4", 4, ["4", "4 servings"] → the most descriptive value.
    private static func yield(_ value: Any?) -> String? {
        let options = strings(value).compactMap(clean)
        return options.first { $0.contains(where: \.isLetter) } ?? options.first
    }

    private static func splitList(_ text: String) -> [String] {
        text.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
    }

    private static func imageURL(_ value: Any?, pageURL: URL) -> URL? {
        switch value {
        case let text as String: resolve(text, against: pageURL)
        case let array as [Any]: array.lazy.compactMap { imageURL($0, pageURL: pageURL) }.first
        case let object as [String: Any]: imageURL(object["url"] ?? object["contentUrl"], pageURL: pageURL)
        default: nil
        }
    }

    /// ISO 8601 durations such as "PT1H30M" or "P0DT0H20M". Returns nil for zero or nonsense.
    static func isoMinutes(_ text: String) -> Int? {
        let pattern = #"^P(?:(\d+)D)?(?:T(?:(\d+(?:\.\d+)?)H)?(?:(\d+(?:\.\d+)?)M)?(?:(\d+(?:\.\d+)?)S)?)?$"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard let match = regex.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)) else { return nil }
        func part(_ index: Int) -> Double {
            Range(match.range(at: index), in: trimmed).flatMap { Double(trimmed[$0]) } ?? 0
        }
        let minutes = Int((part(1) * 24 * 60 + part(2) * 60 + part(3) + part(4) / 60).rounded())
        return (1...RecipeDraft.maximumMinutes).contains(minutes) ? minutes : nil
    }

    // MARK: - Meta tags

    static func metaTags(in html: String) -> [String: String] {
        guard let tagRegex = try? NSRegularExpression(pattern: #"<meta\s[^>]*>"#, options: [.caseInsensitive]),
              let attributeRegex = try? NSRegularExpression(pattern: #"([A-Za-z_:-]+)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>]+))"#) else {
            return [:]
        }
        var result: [String: String] = [:]
        for tag in tagRegex.matches(in: html, range: NSRange(html.startIndex..., in: html)) {
            guard let tagRange = Range(tag.range, in: html) else { continue }
            let tagText = String(html[tagRange])
            var attributes: [String: String] = [:]
            for attribute in attributeRegex.matches(in: tagText, range: NSRange(tagText.startIndex..., in: tagText)) {
                guard let nameRange = Range(attribute.range(at: 1), in: tagText) else { continue }
                let value = (2...4).lazy.compactMap { Range(attribute.range(at: $0), in: tagText) }.first.map { String(tagText[$0]) }
                attributes[tagText[nameRange].lowercased()] = value ?? ""
            }
            guard let key = (attributes["property"] ?? attributes["name"])?.lowercased(),
                  let content = attributes["content"], result[key] == nil else { continue }
            result[key] = content
        }
        return result
    }

    private static func documentTitle(in html: String) -> String? {
        guard let range = html.range(of: #"<title[^>]*>(.*?)</title>"#, options: [.regularExpression, .caseInsensitive]) else {
            return nil
        }
        return html[range]
            .replacingOccurrences(of: #"</?title[^>]*>"#, with: "", options: [.regularExpression, .caseInsensitive])
    }

    // MARK: - Text

    private static func resolve(_ text: String, against base: URL) -> URL? {
        guard let decoded = clean(text), let url = URL(string: decoded, relativeTo: base)?.absoluteURL,
              ["http", "https"].contains(url.scheme?.lowercased() ?? "") else { return nil }
        return url
    }

    /// Strips tags, decodes entities and squeezes whitespace. nil when nothing is left.
    static func clean(_ text: String) -> String? {
        var s = text.replacingOccurrences(of: #"<[^>]+>"#, with: " ", options: .regularExpression)
        s = decodeEntities(decodeEntities(s)) // pages often double-encode, e.g. &amp;amp;
        s = s.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return s.isEmpty ? nil : s
    }

    private static let namedEntities: [String: String] = [
        "amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": " ", "ndash": "–", "mdash": "—",
        "hellip": "…", "rsquo": "’", "lsquo": "‘", "rdquo": "”", "ldquo": "“", "deg": "°", "frac12": "½",
        "frac14": "¼", "frac34": "¾", "eacute": "é", "egrave": "è", "times": "×", "copy": "©", "reg": "®",
    ]

    static func decodeEntities(_ text: String) -> String {
        guard text.contains("&") else { return text }
        guard let regex = try? NSRegularExpression(pattern: #"&(#[0-9]+|#[xX][0-9a-fA-F]+|[A-Za-z0-9]+);"#) else { return text }
        var result = ""
        var last = text.startIndex
        for match in regex.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
            guard let whole = Range(match.range, in: text), let body = Range(match.range(at: 1), in: text) else { continue }
            result += text[last..<whole.lowerBound]
            let entity = String(text[body])
            var replacement: String?
            if entity.hasPrefix("#x") || entity.hasPrefix("#X") {
                replacement = UInt32(entity.dropFirst(2), radix: 16).flatMap(Unicode.Scalar.init).map { String(Character($0)) }
            } else if entity.hasPrefix("#") {
                replacement = UInt32(entity.dropFirst()).flatMap(Unicode.Scalar.init).map { String(Character($0)) }
            } else {
                replacement = namedEntities[entity.lowercased()]
            }
            result += replacement ?? String(text[whole])
            last = whole.upperBound
        }
        result += text[last...]
        return result
    }
}

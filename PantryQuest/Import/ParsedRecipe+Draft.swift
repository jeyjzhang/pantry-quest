import Foundation

extension RecipeDraft {
    /// A new-recipe draft built only from what the parser found. Fields the text didn't
    /// mention stay empty for the cook to fill in; the full original text is kept.
    init(parsed: ParsedRecipe, originalText: String) {
        self.init()
        fill(from: parsed)
        originalImportText = originalText.trimmingCharacters(in: .whitespacesAndNewlines)
        importedFrom = .pastedText
    }

    /// A draft from what a public page published about itself.
    init(link url: URL, metadata: LinkMetadata, imageData: Data?) {
        self.init()
        if let recipe = metadata.recipe { fill(from: recipe) }
        if title.isEmpty { title = metadata.title ?? "" }
        if summary.isEmpty { summary = metadata.summary ?? "" }
        self.imageData = imageData
        sourceURLText = url.absoluteString
        sourceName = metadata.siteName ?? Self.displayHost(for: url)
        linkImport = URLNormalizer.normalizedKey(for: url).map {
            LinkImportRecord(normalizedKey: $0, status: metadata.hasRecipe ? .succeeded : .partial)
        }
    }

    /// Just the link, for when the page wasn't read: the cook pastes or types the rest.
    init(savedLink url: URL, problem: LinkReadProblem) {
        self.init()
        sourceURLText = url.absoluteString
        if case .socialPost(let platform) = problem { sourceName = platform }
        // A post deliberately left unread wasn't a failed attempt.
        let status: ImportStatus = if case .socialPost = problem { .notAttempted } else { .failed }
        linkImport = URLNormalizer.normalizedKey(for: url).map { LinkImportRecord(normalizedKey: $0, status: status) }
    }

    /// Joins a draft sorted from pasted text with the link (and anything read from it) it belongs to.
    /// The link the cook gave wins over any link found inside the pasted text.
    func addingLink(from base: RecipeDraft) -> RecipeDraft {
        var copy = self
        copy.sourceURLText = base.sourceURLText
        copy.linkImport = base.linkImport
        if copy.sourceName.isEmpty { copy.sourceName = base.sourceName }
        if copy.creatorName.isEmpty { copy.creatorName = base.creatorName }
        if copy.title.isEmpty { copy.title = base.title }
        if copy.summary.isEmpty { copy.summary = base.summary }
        if copy.imageData == nil { copy.imageData = base.imageData }
        return copy
    }

    /// "www.example.com" → "example.com".
    static func displayHost(for url: URL) -> String {
        let host = url.host() ?? url.absoluteString
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }

    private mutating func fill(from parsed: ParsedRecipe) {
        title = parsed.title ?? ""
        summary = parsed.summary ?? ""
        servings = parsed.servings ?? ""
        prepMinutesText = parsed.prepMinutes.map(String.init) ?? ""
        cookMinutesText = parsed.cookMinutes.map(String.init) ?? ""
        notes = parsed.notes.joined(separator: "\n")
        tagNames = []
        addTags(from: parsed.tags.joined(separator: ","))
        sourceURLText = parsed.sourceURL?.absoluteString ?? ""
        creatorName = parsed.creatorName ?? ""

        let parsedSections = parsed.sections.map { section in
            IngredientSectionDraft(
                title: section.title ?? "",
                ingredients: section.ingredients.map { line in
                    IngredientDraft(
                        quantity: line.quantity ?? "",
                        unit: line.unit ?? "",
                        name: line.name,
                        note: line.note ?? "",
                        isUncertain: line.isUncertain
                    )
                }
            )
        }
        sections = parsedSections.isEmpty ? [IngredientSectionDraft()] : parsedSections
        let parsedSteps = parsed.steps.map { StepDraft(text: $0.text, isUncertain: $0.isUncertain) }
        steps = parsedSteps.isEmpty ? [StepDraft()] : parsedSteps
    }
}

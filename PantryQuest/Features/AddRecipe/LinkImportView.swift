import SwiftData
import SwiftUI

/// Enter a link; the public page is read once (never Instagram or other social posts),
/// and whatever happens the cook can paste the recipe or fill it in. Always ends in Review.
struct LinkImportView: View {
    /// A draft is ready for review.
    var onImport: (ImportedRecipe) -> Void = { _ in }
    /// Paste the recipe text, keeping this link (and anything read from it).
    var onPasteInstead: (RecipeDraft, _ duplicateAcknowledged: Bool) -> Void = { _, _ in }
    /// The link is already in the cookbook and the cook wants to see that recipe.
    var onOpenExisting: (Recipe) -> Void = { _ in }

    private enum Phase {
        case entering
        case reading
        case duplicate(Recipe, URL)
        case pageOnly(URL, LinkMetadata, Data?)
        case notRead(URL, LinkReadProblem)
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.recipeRepositoryFactory) private var makeRepository
    @Environment(\.linkMetadataProvider) private var provider

    @State private var linkText = ""
    @State private var phase: Phase = .entering
    @State private var showsInvalid = false
    @State private var duplicateAcknowledged = false
    @State private var readTask: Task<Void, Never>?
    @FocusState private var isFieldFocused: Bool

    private var url: URL? { URLNormalizer.webURL(from: linkText) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PQSpace.l) {
                    Text("Paste a link to a recipe page. Public pages are read once to fill in the recipe, and you check everything before it's saved.")
                        .font(PQFont.callout)
                        .foregroundStyle(PQColor.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)

                    linkField

                    switch phase {
                    case .entering:
                        Button("Continue", action: start)
                            .buttonStyle(ChunkyButtonStyle(variant: .primary))
                            .disabled(linkText.trimmed.isEmpty)
                    case .reading:
                        readingPanel
                    case .duplicate(let recipe, let url):
                        duplicatePanel(recipe, url: url)
                    case .pageOnly(let url, let metadata, let image):
                        pageOnlyPanel(url, metadata: metadata, image: image)
                    case .notRead(let url, let problem):
                        notReadPanel(url, problem: problem)
                    }

                    Text("Instagram and other social posts are never read automatically. You'll be asked to paste the caption.")
                        .font(PQFont.footnote)
                        .foregroundStyle(PQColor.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(PQSpace.l)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(PaperBackground())
            .navigationTitle("Paste a Link")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        readTask?.cancel()
                        dismiss()
                    }
                }
            }
            .onAppear { isFieldFocused = true }
            .onDisappear { readTask?.cancel() }
            .onChange(of: linkText) {
                showsInvalid = false
                duplicateAcknowledged = false
                if case .reading = phase { return }
                phase = .entering
            }
        }
    }

    // MARK: Pieces

    private var linkField: some View {
        VStack(alignment: .leading, spacing: PQSpace.s) {
            HStack(spacing: PQSpace.s) {
                TextField("https://…", text: $linkText)
                    .keyboardType(.URL)
                    .textContentType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .onSubmit(start)
                    .focused($isFieldFocused)
                    .font(PQFont.body)
                    .cozyField()
                    .accessibilityLabel("Recipe link")
                    .disabled(isReading)
                PasteButton(payloadType: String.self) { strings in
                    guard let pasted = strings.first else { return }
                    linkText = pasted.trimmed
                }
                .labelStyle(.iconOnly)
                .buttonBorderShape(.capsule)
                .tint(PQColor.ink)
                .disabled(isReading)
            }
            if showsInvalid {
                FieldMessage(text: "That doesn't look like a web link. Check it and try again.")
            }
        }
    }

    private var readingPanel: some View {
        VStack(alignment: .leading, spacing: PQSpace.m) {
            PixelLoadingIndicator(label: "Reading the recipe page…")
            Button("Stop") {
                readTask?.cancel()
                phase = .entering
            }
            .buttonStyle(ChunkyButtonStyle(variant: .secondary))
        }
        .padding(PQSpace.l)
        .pixelPanel()
    }

    private func duplicatePanel(_ recipe: Recipe, url: URL) -> some View {
        OutcomePanel(
            sprite: SpriteLibrary.cookbook,
            title: "Already in your cookbook",
            message: "“\(recipe.title)” uses this link."
        ) {
            Button("Open It") { onOpenExisting(recipe) }
                .buttonStyle(ChunkyButtonStyle(variant: .primary))
            Button("Add It Again") {
                duplicateAcknowledged = true
                read(url)
            }
            .buttonStyle(ChunkyButtonStyle(variant: .secondary))
        }
    }

    private func pageOnlyPanel(_ url: URL, metadata: LinkMetadata, image: Data?) -> some View {
        let host = RecipeDraft.displayHost(for: url)
        let found = [metadata.title != nil ? "the title" : nil, image != nil ? "a photo" : nil].compactMap { $0 }
        let foundText = found.isEmpty ? "" : " We found \(ListFormatter.localizedString(byJoining: found))."
        let base = RecipeDraft(link: url, metadata: metadata, imageData: image)
        return OutcomePanel(
            sprite: SpriteLibrary.bookmark,
            title: "Found the page, not the recipe",
            message: "\(host) doesn't share its ingredients and steps in a form we can read.\(foundText) Paste the recipe text, or fill it in yourself."
        ) {
            Button("Paste Recipe Text") { onPasteInstead(base, duplicateAcknowledged) }
                .buttonStyle(ChunkyButtonStyle(variant: .primary))
            Button("Fill It In Myself") {
                onImport(ImportedRecipe(
                    draft: base,
                    report: ImportReport(parsed: ParsedRecipe(title: metadata.title), origin: .webPage(host: host)),
                    duplicateAcknowledged: duplicateAcknowledged
                ))
            }
            .buttonStyle(ChunkyButtonStyle(variant: .secondary))
        }
    }

    private func notReadPanel(_ url: URL, problem: LinkReadProblem) -> some View {
        let base = RecipeDraft(savedLink: url, problem: problem)
        let isSocial = if case .socialPost = problem { true } else { false }
        return OutcomePanel(sprite: isSocial ? SpriteLibrary.bookmark : SpriteLibrary.potSteamA, title: problem.title, message: problem.message) {
            if problem.canRetry {
                Button("Try Again") { read(url) }
                    .buttonStyle(ChunkyButtonStyle(variant: .primary))
            }
            Button(isSocial ? "Paste the Caption" : "Paste Recipe Text") { onPasteInstead(base, duplicateAcknowledged) }
                .buttonStyle(ChunkyButtonStyle(variant: problem.canRetry ? .secondary : .primary))
            Button("Save Link, Fill In Myself") {
                onImport(ImportedRecipe(draft: base, report: nil, duplicateAcknowledged: duplicateAcknowledged))
            }
            .buttonStyle(ChunkyButtonStyle(variant: .secondary))
        }
    }

    private var isReading: Bool {
        if case .reading = phase { true } else { false }
    }

    // MARK: Actions

    private func start() {
        isFieldFocused = false
        guard let url else {
            showsInvalid = true
            return
        }
        if !duplicateAcknowledged,
           let match = try? makeRepository(modelContext).recipe(matchingSourceURL: url) {
            phase = .duplicate(match, url)
            return
        }
        read(url)
    }

    private func read(_ url: URL) {
        readTask?.cancel()
        if let reason = LinkImportPolicy.reasonNotToRead(url) {
            phase = .notRead(url, reason)
            return
        }
        phase = .reading
        readTask = Task {
            do {
                let metadata = try await provider.metadata(for: url)
                let image: Data? = if let imageURL = metadata.imageURL { await provider.imageData(at: imageURL) } else { nil }
                try Task.checkCancellation()
                if let recipe = metadata.recipe, metadata.hasRecipe {
                    let host = RecipeDraft.displayHost(for: url)
                    onImport(ImportedRecipe(
                        draft: RecipeDraft(link: url, metadata: metadata, imageData: image),
                        report: ImportReport(parsed: recipe, origin: .webPage(host: host)),
                        duplicateAcknowledged: duplicateAcknowledged
                    ))
                } else {
                    phase = .pageOnly(url, metadata, image)
                }
            } catch let problem as LinkReadProblem {
                phase = .notRead(url, problem)
            } catch is CancellationError {
                // Stopped by the cook; the phase was already reset.
            } catch {
                phase = .notRead(url, .siteUnreachable)
            }
        }
    }
}

/// A result card with a sprite, a short explanation and stacked actions.
private struct OutcomePanel<Actions: View>: View {
    let sprite: SpriteArt
    let title: String
    let message: String
    @ViewBuilder let actions: Actions

    var body: some View {
        VStack(alignment: .leading, spacing: PQSpace.m) {
            HStack(alignment: .top, spacing: PQSpace.s) {
                PixelSprite(sprite, pixelSize: 2)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: PQSpace.xxs) {
                    Text(title)
                        .pqHeadingStyle()
                        .foregroundStyle(PQColor.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(message)
                        .font(PQFont.footnote)
                        .foregroundStyle(PQColor.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            VStack(spacing: PQSpace.s) { actions }
        }
        .padding(PQSpace.l)
        .pixelPanel(fill: PQColor.surfaceSunken)
        .accessibilityElement(children: .contain)
    }
}

#Preview {
    Text("Cookbook")
        .sheet(isPresented: .constant(true)) { LinkImportView() }
        .modelContainer(PreviewContainer.empty)
}

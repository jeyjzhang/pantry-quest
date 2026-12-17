import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// A parsed draft on its way to the review screen.
struct ImportedRecipe {
    var draft: RecipeDraft
    /// What was found, for the review summary; nil when there is nothing to summarize.
    var report: ImportReport?
    /// The cook already chose to add a link they had saved before, so don't ask again on Save.
    var duplicateAcknowledged = false
}

/// Paste a caption or note; it is sorted on the device and then opened for review.
struct PasteRecipeTextView: View {
    /// A link (and anything read from it) the pasted text belongs to, e.g. an Instagram post.
    var linkedDraft: RecipeDraft?
    /// Carried through from the link screen.
    var duplicateAcknowledged = false
    /// Called with the sorted draft. The presenter swaps this sheet for the editor.
    var onImport: (ImportedRecipe) -> Void = { _ in }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.recipeTextParser) private var parser
    @Environment(\.screenshotTextReader) private var screenshotReader

    @State private var text = ""
    @State private var errorMessage: String?
    /// Set when sorting found no ingredients or steps, so the cook can decide what to do.
    @State private var emptyResult: ImportedRecipe?
    @FocusState private var isEditorFocused: Bool
    @State private var screenshotItems: [PhotosPickerItem] = []
    @State private var isReadingScreenshots = false
    @State private var readingTask: Task<Void, Never>?
    @State private var isStopping = false
    @State private var screenshotNote: String?

    private let limit = HeuristicRecipeTextParser.characterLimit

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PQSpace.l) {
                    Text(linkedDraft == nil
                        ? "Paste a caption, a note, or a recipe someone sent you. We'll sort it into ingredients and steps, and you check it before it's saved."
                        : "Copy the caption, or screenshot it (tap “more” first so it's all showing) and choose Read Screenshots. We'll sort it, and your link is kept for credit.")
                        .font(PQFont.callout)
                        .foregroundStyle(PQColor.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)

                    if let link = linkedDraft?.sourceURL {
                        LinkedSourceChip(url: link)
                    }

                    editor
                    controls
                    screenshotReaderRow

                    if let errorMessage {
                        FieldMessage(text: errorMessage)
                    }
                    if let emptyResult {
                        nothingFoundPanel(emptyResult)
                    }

                    Button("Sort Into a Recipe", action: sort)
                        .buttonStyle(ChunkyButtonStyle(variant: .primary))
                        .disabled(text.trimmed.isEmpty)

                    privacyNote
                }
                .padding(PQSpace.l)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(PaperBackground())
            .navigationTitle("Paste Recipe Text")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isEditorFocused = false }
                }
            }
            .onChange(of: text) {
                errorMessage = nil
                emptyResult = nil
            }
        }
        .interactiveDismissDisabled(!text.trimmed.isEmpty)
        .onDisappear { readingTask?.cancel() }
    }

    // MARK: Pieces

    private var editor: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $text)
                .font(PQFont.body)
                .foregroundStyle(PQColor.ink)
                .scrollContentBackground(.hidden)
                .focused($isEditorFocused)
                .frame(minHeight: 220)
                .padding(PQSpace.s)
                .accessibilityLabel("Recipe text")
            if text.isEmpty {
                Text("Lemony White Beans\n\nIngredients\n2 cans white beans\n1 lemon, zested\n…\n\nMethod\n1. Warm the oil…")
                    .font(PQFont.body)
                    .foregroundStyle(PQColor.inkMuted.opacity(0.6))
                    .padding(.horizontal, PQSpace.s + 5)
                    .padding(.vertical, PQSpace.s + 8)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .background(PixelPanelBackground(fill: PQColor.surface, showsShadow: false))
    }

    private var controls: some View {
        HStack(spacing: PQSpace.m) {
            // The system paste button reads the clipboard only when tapped, with no permission prompt.
            PasteButton(payloadType: String.self) { strings in
                guard let pasted = strings.first else { return }
                text = text.trimmed.isEmpty ? pasted : text + "\n" + pasted
            }
            .labelStyle(.titleAndIcon)
            .buttonBorderShape(.capsule)
            .tint(PQColor.ink)

            if !text.isEmpty {
                Button("Clear") { text = "" }
                    .font(PQFont.label)
                    .foregroundStyle(PQColor.ink)
            }
            Spacer()
            Text(countLabel)
                .font(PQFont.caption)
                .monospacedDigit()
                .foregroundStyle(text.count > limit ? PQColor.berry : PQColor.inkMuted)
                .accessibilityLabel("\(text.count) of \(limit) characters")
        }
    }

    private var screenshotReaderRow: some View {
        VStack(alignment: .leading, spacing: PQSpace.s) {
            if isReadingScreenshots {
                HStack(spacing: PQSpace.m) {
                    PixelLoadingIndicator(label: isStopping ? "Stopping…" : "Reading your screenshots…")
                    Spacer(minLength: 0)
                    Button("Stop") {
                        isStopping = true
                        readingTask?.cancel()
                    }
                    .buttonStyle(ChunkyButtonStyle(variant: .secondary, fullWidth: false))
                    .disabled(isStopping)
                    .accessibilityHint("Keeps the text read so far")
                }
            } else {
                PhotosPicker(
                    selection: $screenshotItems,
                    maxSelectionCount: 6,
                    selectionBehavior: .ordered,
                    matching: .images,
                    preferredItemEncoding: .current
                ) {
                    Label("Read Screenshots", systemImage: "text.viewfinder")
                }
                .buttonStyle(ChunkyButtonStyle(variant: .secondary))
                .accessibilityHint("Pick up to 6 screenshots of a caption. The text is read on your iPhone and added above.")
            }
            if let screenshotNote {
                Text(screenshotNote)
                    .font(PQFont.footnote)
                    .foregroundStyle(PQColor.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onChange(of: screenshotItems) { _, items in
            guard !items.isEmpty else { return }
            readingTask = Task { await readScreenshots(items) }
        }
    }

    private var countLabel: String {
        text.count > limit * 3 / 4 ? "\(text.count.formatted()) / \(limit.formatted())" : ""
    }

    private func nothingFoundPanel(_ imported: ImportedRecipe) -> some View {
        VStack(alignment: .leading, spacing: PQSpace.m) {
            HStack(alignment: .top, spacing: PQSpace.s) {
                PixelSprite(SpriteLibrary.potSteamA, pixelSize: 2)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: PQSpace.xxs) {
                    Text("We couldn't find ingredients or steps")
                        .pqHeadingStyle()
                        .foregroundStyle(PQColor.ink)
                    Text("You can still keep it and fill things in yourself. Your text is saved as the original either way.")
                        .font(PQFont.footnote)
                        .foregroundStyle(PQColor.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            HStack(spacing: PQSpace.m) {
                Button("Continue Anyway") { onImport(imported) }
                    .buttonStyle(ChunkyButtonStyle(variant: .secondary))
                Button("Edit Text") {
                    emptyResult = nil
                    isEditorFocused = true
                }
                .buttonStyle(ChunkyButtonStyle(variant: .secondary))
            }
        }
        .padding(PQSpace.l)
        .pixelPanel(fill: PQColor.surfaceSunken)
        .accessibilityElement(children: .contain)
    }

    private var privacyNote: some View {
        Text("Sorting and screenshot reading happen on your iPhone. Nothing is uploaded.")
            .font(PQFont.footnote)
            .foregroundStyle(PQColor.inkMuted)
            .frame(maxWidth: .infinity, alignment: .center)
    }

    // MARK: Actions

    @MainActor
    private func readScreenshots(_ items: [PhotosPickerItem]) async {
        isReadingScreenshots = true
        isStopping = false
        screenshotNote = nil
        errorMessage = nil
        defer {
            isReadingScreenshots = false
            isStopping = false
            readingTask = nil
            screenshotItems = []
        }
        let loaders: [@Sendable () async throws -> Data?] = items.map { item in
            { try await item.loadTransferable(type: Data.self) }
        }
        let outcome = await ScreenshotBatchReader.read(loaders, with: screenshotReader)
        if !outcome.text.isEmpty {
            text = text.trimmed.isEmpty ? outcome.text : text.trimmed + "\n\n" + outcome.text
            screenshotNote = ScreenshotBatchReader.note(for: outcome)
            AccessibilityNotification.Announcement(screenshotNote ?? "").post()
        } else if outcome.failedCount > 0 {
            // Stopping before anything read needs no message; the cook chose that.
            errorMessage = ScreenshotReadError.noText.errorDescription
        }
    }

    private func sort() {
        isEditorFocused = false
        do {
            let parsed = try parser.parse(text)
            var draft = RecipeDraft(parsed: parsed, originalText: text)
            if let linkedDraft { draft = draft.addingLink(from: linkedDraft) }
            let imported = ImportedRecipe(
                draft: draft,
                report: ImportReport(parsed: parsed),
                duplicateAcknowledged: duplicateAcknowledged
            )
            if imported.report?.foundNothing == true {
                emptyResult = imported
            } else {
                onImport(imported)
            }
        } catch {
            errorMessage = error.friendlyMessage
        }
    }
}

/// Shows which link a pasted recipe will be credited to.
private struct LinkedSourceChip: View {
    let url: URL

    var body: some View {
        HStack(spacing: PQSpace.s) {
            PixelSprite(SpriteLibrary.bookmark, pixelSize: 2)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text("Linked to")
                    .pqLabelStyle()
                    .foregroundStyle(PQColor.inkMuted)
                Text(RecipeDraft.displayHost(for: url) + url.path())
                    .font(PQFont.footnote)
                    .foregroundStyle(PQColor.ink)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            Spacer(minLength: 0)
        }
        .padding(PQSpace.m)
        .pixelPanel(fill: PQColor.surface)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    Text("Cookbook")
        .sheet(isPresented: .constant(true)) { PasteRecipeTextView() }
}

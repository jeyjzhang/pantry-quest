import SwiftData
import SwiftUI

/// Read view of a recipe. Ingredient checkmarks are temporary view state and
/// never change the saved recipe.
struct RecipeDetailView: View {
    let recipe: Recipe

    @Environment(\.modelContext) private var modelContext
    @Environment(\.recipeRepositoryFactory) private var makeRepository
    @Environment(\.dismiss) private var dismiss
    @State private var checkedIngredientIDs: Set<UUID> = []
    @State private var errorMessage: String?
    @State private var isEditing = false
    /// The session cooking mode is showing, if it's open.
    @State private var activeCookingSession: CookingSession?
    @State private var pendingDelete = false
    /// Set before deleting so the view never reads a deleted model.
    @State private var wasDeleted = false

    var body: some View {
        if wasDeleted {
            PaperBackground()
        } else if recipe.isDeleted || recipe.modelContext == nil {
            // Deleted from another tab while this screen stayed open: never read it.
            EmptyStateView(
                title: "This recipe was removed",
                message: "It's no longer in your cookbook.",
                actionTitle: "Back",
                action: { dismiss() },
                art: { PixelSprite(SpriteLibrary.cookbook, pixelSize: 5) }
            )
            .padding(PQSpace.xl)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(PaperBackground())
        } else {
            content
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PQSpace.xl) {
                header
                RecipeMetaRow(recipe: recipe)
                CookingLaunchPanel(recipe: recipe, start: startCooking, startOver: startOver)
                SourceAttributionPanel(recipe: recipe)

                CookbookSection(
                    title: "Ingredients",
                    sprite: SpriteLibrary.carrot,
                    accent: .pumpkin,
                    trailing: {
                        if !checkedIngredientIDs.isEmpty {
                            Button("Clear") { checkedIngredientIDs.removeAll() }
                                .font(PQFont.label)
                                .foregroundStyle(PQColor.ink)
                                .frame(minHeight: PQMetrics.minTouchTarget)
                                .accessibilityLabel("Clear ingredient checkmarks")
                        }
                    }
                ) {
                    IngredientChecklistView(sections: recipe.orderedSections, checkedIDs: $checkedIngredientIDs)
                }

                CookbookSection(title: "Steps", sprite: SpriteLibrary.potSteamA, accent: .moss) {
                    InstructionListView(steps: recipe.orderedSteps)
                }

                if let notes = recipe.notes?.trimmingCharacters(in: .whitespacesAndNewlines), !notes.isEmpty {
                    CookbookSection(title: "Kitchen Notes", sprite: SpriteLibrary.cookbook, accent: .gold) {
                        Text(notes)
                            .font(PQFont.body)
                            .foregroundStyle(PQColor.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                    }
                }

                RecipeLabelsPanel(recipe: recipe)

                if let original = recipe.originalImportText, !original.isEmpty {
                    OriginalTextDisclosure(text: original)
                }
            }
            .padding(.horizontal, PQSpace.l)
            .padding(.vertical, PQSpace.l)
        }
        .background(PaperBackground())
        .navigationTitle(recipe.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { isEditing = true }
                    .fontWeight(.semibold)
                    .accessibilityHint("Opens the recipe editor")
            }
        }
        .fullScreenCover(item: $activeCookingSession) { session in
            CookingModeView(recipe: recipe, session: session)
        }
        .sheet(isPresented: $isEditing, onDismiss: deleteIfRequested) {
            RecipeEditorSheet(recipe: recipe, onDeleteConfirmed: { pendingDelete = true })
        }
        .alert(
            "Something went wrong",
            isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PQSpace.m) {
            RecipeArtwork(recipe: recipe, spritePixelSize: 7, pixelGrid: .banner)
                // The title right below says what this is; don't read "Pixel art of …" first.
                .accessibilityHidden(true)
                .frame(height: 200)
                .frame(maxWidth: .infinity)
                .clipShape(PixelCornerShape())
                .padding(PQMetrics.borderWidth)
                .pixelPanel(fill: PQColor.surface)
                .overlay(alignment: .bottomTrailing) {
                    if recipe.hasPhoto {
                        CoverStyleToggle()
                            .padding(PQSpace.m)
                    }
                }

            HStack(alignment: .top, spacing: PQSpace.s) {
                Text(recipe.title)
                    .pqHeadingStyle(PQFont.title)
                    .foregroundStyle(PQColor.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                FavoriteStarButton(isFavorite: recipe.isFavorite, action: toggleFavorite)
            }

            StatusBadge(status: recipe.status)

            if let summary = recipe.summary, !summary.isEmpty {
                Text(summary)
                    .font(PQFont.body)
                    .foregroundStyle(PQColor.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if recipe.hasUncertainContent {
                HStack(spacing: PQSpace.s) {
                    UncertainBadge()
                    Text("Some imported lines may need a second look.")
                        .font(PQFont.footnote)
                        .foregroundStyle(PQColor.inkMuted)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    @MainActor
    private func deleteIfRequested() {
        guard pendingDelete else { return }
        pendingDelete = false
        wasDeleted = true
        do {
            try makeRepository(modelContext).delete(recipe)
            dismiss()
        } catch {
            wasDeleted = false
            errorMessage = "Couldn't delete the recipe. \(error.friendlyMessage)"
        }
    }

    @MainActor
    private func startCooking() {
        do {
            activeCookingSession = try makeRepository(modelContext).cookingSession(for: recipe)
        } catch {
            errorMessage = "Couldn't start cooking. \(error.friendlyMessage)"
        }
    }

    @MainActor
    private func startOver() {
        do {
            try makeRepository(modelContext).discardCookingProgress(for: recipe)
            startCooking()
        } catch {
            errorMessage = "Couldn't start over. \(error.friendlyMessage)"
        }
    }

    @MainActor
    private func toggleFavorite() {
        do {
            try makeRepository(modelContext).setFavorite(!recipe.isFavorite, for: recipe)
        } catch {
            errorMessage = "Couldn't update favorites. \(error.friendlyMessage)"
        }
    }
}

/// Prep, cook, servings and last-cooked in small panels.
struct RecipeMetaRow: View {
    let recipe: Recipe

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private struct Stat: Identifiable {
        let id: String
        let label: String
        let value: String
        let spoken: String
    }

    private var stats: [Stat] {
        var result: [Stat] = []
        if let prep = RecipeFormatting.duration(minutes: recipe.prepMinutes) {
            result.append(Stat(id: "prep", label: "Prep", value: prep, spoken: RecipeFormatting.spokenDuration(minutes: recipe.prepMinutes) ?? prep))
        }
        if let cook = RecipeFormatting.duration(minutes: recipe.cookMinutes) {
            result.append(Stat(id: "cook", label: "Cook", value: cook, spoken: RecipeFormatting.spokenDuration(minutes: recipe.cookMinutes) ?? cook))
        }
        if let servings = recipe.servings, !servings.isEmpty {
            result.append(Stat(id: "serves", label: "Serves", value: servings, spoken: servings))
        }
        if let last = recipe.lastCookedAt {
            let text = last.formatted(.relative(presentation: .named))
            result.append(Stat(id: "last", label: "Last cooked", value: text, spoken: text))
        }
        return result
    }

    var body: some View {
        if !stats.isEmpty {
            let columns = dynamicTypeSize.isAccessibilitySize ? 1 : min(stats.count, 2)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: PQSpace.m), count: columns), spacing: PQSpace.m) {
                ForEach(stats) { stat in
                    VStack(alignment: .leading, spacing: PQSpace.xxs) {
                        Text(stat.label)
                            .pqLabelStyle()
                            .foregroundStyle(PQColor.inkMuted)
                        Text(stat.value)
                            .font(PQFont.bodyEmphasis)
                            .foregroundStyle(PQColor.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(PQSpace.m)
                    .pixelPanel(fill: PQColor.surface, shadow: false)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(stat.label): \(stat.spoken)")
                }
            }
        }
    }
}

/// Start Cooking, or Resume with where you left off.
struct CookingLaunchPanel: View {
    let recipe: Recipe
    let start: () -> Void
    let startOver: () -> Void

    var body: some View {
        let stepCount = recipe.steps?.count ?? 0
        if stepCount == 0 {
            Text("Add steps in the editor to cook along one step at a time.")
                .font(PQFont.footnote)
                .foregroundStyle(PQColor.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
        } else if let session = recipe.resumableCookingSession {
            VStack(alignment: .leading, spacing: PQSpace.m) {
                Button(action: start) {
                    HStack(spacing: PQSpace.s) {
                        PixelSprite(SpriteLibrary.potSteamA, pixelSize: 2)
                            .accessibilityHidden(true)
                        Text("Resume Cooking")
                    }
                }
                .buttonStyle(ChunkyButtonStyle(variant: .primary))
                .accessibilityHint("Continues at step \(min(session.currentStepIndex, stepCount - 1) + 1) of \(stepCount)")
                HStack(alignment: .firstTextBaseline) {
                    Text(progressText(session, stepCount: stepCount))
                        .font(PQFont.footnote)
                        .foregroundStyle(PQColor.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: PQSpace.s)
                    Button("Start Over", action: startOver)
                        .font(PQFont.label)
                        .foregroundStyle(PQColor.ink)
                        .frame(minHeight: PQMetrics.minTouchTarget)
                        .accessibilityHint("Clears your place and starts at step 1")
                }
            }
        } else {
            Button(action: start) {
                HStack(spacing: PQSpace.s) {
                    PixelSprite(SpriteLibrary.potSteamA, pixelSize: 2)
                        .accessibilityHidden(true)
                    Text("Start Cooking")
                }
            }
            .buttonStyle(ChunkyButtonStyle(variant: .primary))
            .accessibilityHint("Shows one step at a time and keeps the screen on")
        }
    }

    private func progressText(_ session: CookingSession, stepCount: Int) -> String {
        var parts = ["Left off at step \(min(session.currentStepIndex, stepCount - 1) + 1) of \(stepCount)"]
        let checked = session.checkedIngredientIDs.count
        if checked > 0 { parts.append("\(checked) ingredient\(checked == 1 ? "" : "s") checked") }
        return parts.joined(separator: " · ")
    }
}

/// Where the recipe came from, with an Open Original action when a link exists.
struct SourceAttributionPanel: View {
    let recipe: Recipe

    var body: some View {
        let source = recipe.source
        VStack(alignment: .leading, spacing: PQSpace.s) {
            Text("Source")
                .pqLabelStyle()
                .foregroundStyle(PQColor.inkMuted)

            Text(attributionLine(for: source))
                .font(PQFont.body)
                .foregroundStyle(PQColor.ink)
                .fixedSize(horizontal: false, vertical: true)

            if let source, source.importStatus == .failed {
                Text("We couldn't read details from this link, so it's saved for reference only.")
                    .font(PQFont.footnote)
                    .foregroundStyle(PQColor.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let url = source?.url {
                Text(url.host() ?? url.absoluteString)
                    .font(PQFont.footnote)
                    .foregroundStyle(PQColor.inkMuted)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .accessibilityHidden(true)
                Link(destination: url) {
                    Text("Open Original")
                }
                .buttonStyle(ChunkyButtonStyle(variant: .secondary))
                .accessibilityHint("Opens the original recipe in your browser")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(PQSpace.l)
        .pixelPanel()
        .accessibilityElement(children: .contain)
    }

    private func attributionLine(for source: SourceReference?) -> String {
        guard let source else { return "Written by hand" }
        let who = [source.creatorName, source.sourceName]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        if who.isEmpty { return source.platform.displayName }
        return "From " + who.joined(separator: " · ")
    }
}

/// Tags and shelves as wrapping chips.
struct RecipeLabelsPanel: View {
    let recipe: Recipe

    var body: some View {
        let tags = recipe.sortedTags
        let shelves = recipe.sortedCollections
        if !tags.isEmpty || !shelves.isEmpty {
            VStack(alignment: .leading, spacing: PQSpace.m) {
                if !shelves.isEmpty {
                    Text("On these shelves")
                        .pqLabelStyle()
                        .foregroundStyle(PQColor.inkMuted)
                    FlowLayout {
                        ForEach(shelves) { shelf in
                            NavigationLink(value: shelf) {
                                HStack(spacing: PQSpace.xs) {
                                    PixelSprite(SpriteLibrary.named(shelf.iconToken), pixelSize: 1.5)
                                    Text(shelf.name)
                                        .font(PQFont.caption)
                                        .foregroundStyle(PQColor.ink)
                                }
                                .padding(.horizontal, PQSpace.s)
                                .padding(.vertical, PQSpace.s)
                                .frame(minHeight: PQMetrics.minTouchTarget)
                                .background(
                                    ZStack {
                                        PixelPanelBackground(fill: PQColor.surface, showsShadow: false, showsHighlight: false)
                                        PixelCornerShape().fill(PQAccent(token: shelf.colorToken).wash).padding(PQMetrics.borderWidth)
                                    }
                                )
                            }
                            .buttonStyle(PressableCardStyle())
                            .accessibilityLabel("\(shelf.name) shelf")
                        }
                    }
                }
                if !tags.isEmpty {
                    Text("Tags")
                        .pqLabelStyle()
                        .foregroundStyle(PQColor.inkMuted)
                    FlowLayout {
                        ForEach(tags) { TagChip(name: $0.name) }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(PQSpace.l)
            .pixelPanel()
        }
    }
}

/// The raw text a recipe was imported from, kept for recovery.
struct OriginalTextDisclosure: View {
    let text: String
    @State private var isExpanded = false

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            Text(text)
                .font(PQFont.footnote)
                .foregroundStyle(PQColor.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
                .padding(.top, PQSpace.s)
        } label: {
            Text("Original pasted text")
                .pqLabelStyle()
                .foregroundStyle(PQColor.ink)
        }
        .tint(PQColor.ink)
        .padding(PQSpace.l)
        .pixelPanel(fill: PQColor.surfaceSunken)
    }
}

#if DEBUG
#Preview("Multi-section") {
    NavigationStack {
        RecipeDetailView(recipe: PreviewContainer.recipe(titled: "Grandma-Style Apple Hand Pies"))
    }
    .modelContainer(PreviewContainer.shared)
}

#Preview("Uncertain import") {
    NavigationStack {
        RecipeDetailView(recipe: PreviewContainer.recipe(titled: "Pantry Lentil Soup"))
    }
    .modelContainer(PreviewContainer.shared)
}
#endif

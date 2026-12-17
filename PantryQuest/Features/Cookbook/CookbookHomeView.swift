import SwiftData
import SwiftUI

/// Home: recently added recipes, favorites, cookbook shelves, and Add Recipe.
struct CookbookHomeView: View {
    @Binding var path: NavigationPath

    @Query(RecipeQueries.recent(limit: 12)) private var recentRecipes: [Recipe]
    @Query(RecipeQueries.favorites) private var favoriteRecipes: [Recipe]
    @Query(RecipeQueries.collections) private var collections: [RecipeCollection]

    @Environment(\.storeMode) private var storeMode
    @Environment(\.recipeDraftStore) private var draftStore
    /// One sheet slot: switching its value swaps sheets reliably (no present-during-dismiss race).
    @State private var activeSheet: HomeSheet?
    @State private var unfinishedDraft: StoredDraft?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PQSpace.xl) {
                CookbookHeader(isSampleKitchen: storeMode == .sample)

                Button {
                    activeSheet = .addRecipe
                } label: {
                    HStack(spacing: PQSpace.s) {
                        PixelSprite(SpriteLibrary.plus, pixelSize: 3)
                        Text("Add Recipe")
                    }
                }
                .buttonStyle(ChunkyButtonStyle(variant: .primary))
                .accessibilityHint("Choose a link, pasted text, or writing it by hand")

                if let unfinishedDraft {
                    UnfinishedDraftCard(
                        stored: unfinishedDraft,
                        onContinue: { activeSheet = .editor(NewRecipeRoute(resuming: unfinishedDraft)) },
                        onDiscard: {
                            draftStore.remove(key: RecipeDraftKeys.newRecipe)
                            self.unfinishedDraft = nil
                        }
                    )
                }

                if recentRecipes.isEmpty {
                    CookbookSection(title: "Your Cookbook", sprite: SpriteLibrary.cookbook, accent: .pumpkin) {
                        EmptyStateView(
                            title: "Nothing simmering yet",
                            message: "Save a recipe from a link, paste a caption, or write down a family favorite. It'll appear right here.",
                            actionTitle: "Add First Recipe",
                            action: { activeSheet = .addRecipe }
                        ) {
                            SimmeringPot(pixelSize: 5, label: "A simmering pot")
                        }
                    }
                } else {
                    CookbookSection(title: "Fresh from the Oven", sprite: SpriteLibrary.bread, accent: .pumpkin) {
                        RecipeShelf(recipes: recentRecipes)
                    }

                    CookbookSection(title: "Favorites", sprite: SpriteLibrary.star, accent: .gold) {
                        if favoriteRecipes.isEmpty {
                            EmptyStateView(
                                title: "No favorites yet",
                                message: "Tap the star on any recipe to keep it close at hand."
                            ) {
                                PixelSprite(SpriteLibrary.starEmpty, pixelSize: 4)
                            }
                        } else {
                            RecipeShelf(recipes: favoriteRecipes)
                        }
                    }
                }

                CookbookSection(title: "Cookbook Shelves", sprite: SpriteLibrary.jar, accent: .moss) {
                    if collections.isEmpty {
                        EmptyStateView(
                            title: "The shelves are bare",
                            message: "Shelves group recipes your way, like “Weeknight Dinners” or “Bake Sale”. A recipe can sit on more than one.",
                            actionTitle: "New Shelf",
                            action: { activeSheet = .newShelf }
                        ) {
                            PixelSprite(SpriteLibrary.jar, pixelSize: 4)
                        }
                    } else {
                        CollectionShelfGrid(collections: collections)
                    }
                }
            }
            .padding(.horizontal, PQSpace.l)
            .padding(.top, PQSpace.s)
            .padding(.bottom, PQSpace.xxl)
        }
        .background(PaperBackground())
        .navigationTitle("Cookbook")
        .toolbar(.hidden, for: .navigationBar)
        .onAppear(perform: refreshUnfinishedDraft)
        .sheet(item: $activeSheet, onDismiss: refreshUnfinishedDraft) { sheet in
            switch sheet {
            case .addRecipe:
                AddRecipeFlow(
                    onSaved: { saved in path.append(saved) },
                    onOpenExisting: { existing in
                        activeSheet = nil
                        path.append(existing)
                    }
                )
            case .editor(let route):
                RecipeEditorSheet(recipe: nil, resuming: route.resuming) { saved in
                    path.append(saved)
                }
            case .newShelf:
                ShelfEditorSheet(route: .new, shelfCount: collections.count)
            }
        }
    }
}

/// Identifies one presentation of the new-recipe editor.
struct NewRecipeRoute: Identifiable {
    let id = UUID()
    var resuming: StoredDraft?
}

enum HomeSheet: Identifiable {
    case addRecipe
    case editor(NewRecipeRoute)
    case newShelf

    var id: String {
        switch self {
        case .addRecipe: "add"
        case .editor(let route): "editor-\(route.id)"
        case .newShelf: "new-shelf"
        }
    }
}

extension CookbookHomeView {
    private func refreshUnfinishedDraft() {
        unfinishedDraft = draftStore.load(key: RecipeDraftKeys.newRecipe)
    }
}

/// Reminds the cook about a new recipe they started but didn't save.
private struct UnfinishedDraftCard: View {
    let stored: StoredDraft
    let onContinue: () -> Void
    let onDiscard: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: PQSpace.m) {
            HStack(alignment: .top, spacing: PQSpace.m) {
                PixelSprite(SpriteLibrary.cookbook, pixelSize: 2.5)
                VStack(alignment: .leading, spacing: PQSpace.xxs) {
                    Text("Unfinished recipe")
                        .pqLabelStyle()
                        .foregroundStyle(PQColor.inkMuted)
                    Text(stored.draft.title.nilIfBlank ?? "Untitled recipe")
                        .font(PQFont.bodyEmphasis)
                        .foregroundStyle(PQColor.ink)
                    Text("Saved \(stored.savedAt.formatted(.relative(presentation: .named)))")
                        .font(PQFont.footnote)
                        .foregroundStyle(PQColor.inkMuted)
                }
            }
            HStack(spacing: PQSpace.m) {
                Button("Continue", action: onContinue)
                    .buttonStyle(ChunkyButtonStyle(variant: .positive))
                Button("Discard", action: onDiscard)
                    .buttonStyle(ChunkyButtonStyle(variant: .secondary))
            }
        }
        .padding(PQSpace.l)
        .pixelPanel()
        .accessibilityElement(children: .contain)
    }
}

/// Title plate at the top of the cookbook.
private struct CookbookHeader: View {
    let isSampleKitchen: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: PQSpace.m) {
            if isSampleKitchen {
                Text("Sample Kitchen · demo recipes")
                    .pqLabelStyle(PQFont.counter)
                    .foregroundStyle(PQColor.onBerry)
                    .padding(.horizontal, PQSpace.s)
                    .padding(.vertical, PQSpace.xs)
                    .background(PixelPanelBackground(fill: PQColor.berry, showsShadow: false, showsHighlight: false))
                    .accessibilityLabel("Sample kitchen: showing development sample recipes, not your own")
            }
            HStack(alignment: .center, spacing: PQSpace.m) {
                PixelSprite(SpriteLibrary.cookbook, pixelSize: 4)
                VStack(alignment: .leading, spacing: PQSpace.xxs) {
                    Text("Pantry Quest")
                        .pqHeadingStyle(PQFont.display)
                        .foregroundStyle(PQColor.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("Your cozy recipe journal")
                        .font(PQFont.subheadline)
                        .foregroundStyle(PQColor.inkMuted)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(.top, PQSpace.s)
    }
}

#if DEBUG
#Preview("Sample kitchen") {
    NavigationStack { CookbookHomeView(path: .constant(NavigationPath())).cookbookDestinations() }
        .environment(\.storeMode, .sample)
        .modelContainer(PreviewContainer.shared)
}

#Preview("Empty cookbook") {
    NavigationStack { CookbookHomeView(path: .constant(NavigationPath())) }
        .modelContainer(PreviewContainer.empty)
}
#endif

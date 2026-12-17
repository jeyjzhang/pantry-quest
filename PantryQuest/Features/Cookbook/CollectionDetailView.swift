import SwiftData
import SwiftUI

/// One shelf and the recipes on it, with editing, deleting and choosing recipes.
struct CollectionDetailView: View {
    let collection: RecipeCollection

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.recipeRepositoryFactory) private var makeRepository
    @State private var isEditing = false
    @State private var isPicking = false
    @State private var confirmingDelete = false
    /// Set before deleting so the view never reads a deleted model.
    @State private var wasDeleted = false
    @State private var errorMessage: String?

    var body: some View {
        if wasDeleted {
            PaperBackground()
        } else if collection.isDeleted || collection.modelContext == nil {
            // Deleted elsewhere (another screen, or sync): never read the dead model.
            removedState
        } else {
            content
        }
    }

    private var removedState: some View {
        ScrollView {
            EmptyStateView(
                title: "This shelf was removed",
                message: "Its recipes are still in your Pantry.",
                actionTitle: "Back",
                action: { dismiss() }
            ) {
                PixelSprite(SpriteLibrary.jar, pixelSize: 5)
            }
            .padding(PQSpace.l)
            .pixelPanel()
            .padding(PQSpace.l)
        }
        .background(PaperBackground())
        .navigationBarTitleDisplayMode(.inline)
    }

    private var content: some View {
        let accent = PQAccent(token: collection.colorToken)
        let recipes = collection.recipesByTitle

        return ScrollView {
            VStack(alignment: .leading, spacing: PQSpace.xl) {
                HStack(spacing: PQSpace.l) {
                    InventorySlot(accent: accent) {
                        PixelSprite(SpriteLibrary.named(collection.iconToken), pixelSize: 4)
                    }
                    .frame(width: 88)
                    VStack(alignment: .leading, spacing: PQSpace.xs) {
                        Text(collection.name)
                            .pqHeadingStyle(PQFont.title)
                            .foregroundStyle(PQColor.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(recipes.count == 1 ? "1 recipe" : "\(recipes.count) recipes")
                            .font(PQFont.subheadline)
                            .foregroundStyle(PQColor.inkMuted)
                    }
                }

                Button {
                    isPicking = true
                } label: {
                    Label(recipes.isEmpty ? "Add Recipes" : "Add or Remove Recipes", systemImage: "checklist")
                }
                .buttonStyle(ChunkyButtonStyle(variant: recipes.isEmpty ? .primary : .secondary))

                if recipes.isEmpty {
                    EmptyStateView(
                        title: "This shelf is empty",
                        message: "Add recipes here, or pick shelves while editing a recipe. Removing a shelf never deletes its recipes."
                    ) {
                        PixelSprite(SpriteLibrary.named(collection.iconToken), pixelSize: 5)
                    }
                    .padding(PQSpace.l)
                    .pixelPanel()
                } else {
                    LazyVStack(spacing: PQSpace.m) {
                        ForEach(recipes) { recipe in
                            NavigationLink(value: recipe) { RecipeRowCard(recipe: recipe) }
                                .buttonStyle(PressableCardStyle())
                        }
                    }
                }
            }
            .padding(PQSpace.l)
        }
        .background(PaperBackground())
        .navigationTitle(collection.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button("Edit Shelf", systemImage: "pencil") { isEditing = true }
                    Button("Delete Shelf", systemImage: "trash", role: .destructive) { confirmingDelete = true }
                } label: {
                    Label("Shelf options", systemImage: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $isEditing) {
            ShelfEditorSheet(route: .existing(collection))
        }
        .sheet(isPresented: $isPicking) {
            ShelfRecipePicker(collection: collection)
        }
        .confirmationDialog(
            "Delete the “\(collection.name)” shelf?",
            isPresented: $confirmingDelete,
            titleVisibility: .visible
        ) {
            Button("Delete Shelf", role: .destructive, action: delete)
        } message: {
            Text(ShelfCopy.deleteMessage(for: collection))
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

    private func delete() {
        wasDeleted = true
        do {
            try makeRepository(modelContext).delete(collection)
            dismiss()
        } catch {
            wasDeleted = false
            errorMessage = "Couldn't delete the shelf. \(error.friendlyMessage)"
        }
    }
}

/// Tick the recipes that belong on a shelf. Nothing changes until Done.
private struct ShelfRecipePicker: View {
    let collection: RecipeCollection

    @Query(sort: \Recipe.title) private var recipes: [Recipe]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.recipeRepositoryFactory) private var makeRepository
    @State private var selected: Set<UUID> = []
    @State private var searchText = ""
    @State private var errorMessage: String?

    var body: some View {
        let terms = RecipeLibraryFilter(searchText: searchText).searchTerms
        let shown = terms.isEmpty ? recipes : recipes.filter { RecipeLibraryFilter.match(terms, in: $0) != nil }

        NavigationStack {
            List {
                if recipes.isEmpty {
                    Text("Your cookbook has no recipes yet.")
                        .font(PQFont.callout)
                        .foregroundStyle(PQColor.inkMuted)
                        .listRowBackground(Color.clear)
                }
                ForEach(shown) { recipe in
                    Button {
                        if selected.contains(recipe.id) { selected.remove(recipe.id) } else { selected.insert(recipe.id) }
                    } label: {
                        HStack(spacing: PQSpace.m) {
                            PixelCheckbox(isChecked: selected.contains(recipe.id))
                            RecipeArtwork(recipe: recipe, spritePixelSize: 2, pixelGrid: .thumbnail)
                                .frame(width: 40, height: 40)
                                .clipShape(PixelCornerShape())
                            Text(recipe.title)
                                .font(PQFont.body)
                                .foregroundStyle(PQColor.ink)
                            Spacer(minLength: 0)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(Color.clear)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(recipe.title)
                    .accessibilityValue(selected.contains(recipe.id) ? "On this shelf" : "Not on this shelf")
                    .accessibilityAddTraits(.isToggle)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(PaperBackground())
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Find a recipe")
            .navigationTitle(collection.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: save)
                        .fontWeight(.semibold)
                }
                ToolbarItem(placement: .status) {
                    Text(selected.count == 1 ? "1 recipe selected" : "\(selected.count) recipes selected")
                        .font(PQFont.footnote)
                        .foregroundStyle(PQColor.inkMuted)
                }
            }
            .onAppear { selected = Set((collection.recipes ?? []).map(\.id)) }
            .alert(
                "Something went wrong",
                isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private func save() {
        do {
            try makeRepository(modelContext).setRecipes(recipes.filter { selected.contains($0.id) }, on: collection)
            dismiss()
        } catch {
            errorMessage = "Couldn't update the shelf. \(error.friendlyMessage)"
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        CollectionDetailView(collection: PreviewContainer.collection(named: "Cozy Weekend"))
    }
    .modelContainer(PreviewContainer.shared)
}
#endif

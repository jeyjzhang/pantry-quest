import SwiftData
import SwiftUI

/// Every recipe, with search (titles, ingredients, notes, tags), filters and sorting.
struct PantryLibraryView: View {
    @Binding var path: NavigationPath

    @Query(RecipeQueries.allRecipes) private var recipes: [Recipe]
    @Query(RecipeQueries.collections) private var shelves: [RecipeCollection]
    @Query(sort: \Tag.name) private var tags: [Tag]

    @AppStorage("pq.librarySort") private var sort: LibrarySort = .recent
    @State private var filter = RecipeLibraryFilter()
    @State private var isAdding = false

    var body: some View {
        var current = filter
        current.sort = sort
        let results = current.apply(to: recipes)

        return ScrollView {
            LazyVStack(alignment: .leading, spacing: PQSpace.m) {
                if !recipes.isEmpty {
                    LibraryFilterBar(filter: $filter, shelves: shelves, tags: usedTags)
                    resultCount(results.count)
                }

                if recipes.isEmpty {
                    EmptyStateView(
                        title: "The pantry is empty",
                        message: "Every recipe you save lands here, ready to search by title, ingredient, note or tag.",
                        actionTitle: "Add a Recipe",
                        action: { isAdding = true }
                    ) {
                        PixelSprite(SpriteLibrary.jar, pixelSize: 5)
                    }
                    .padding(PQSpace.l)
                    .pixelPanel()
                } else if results.isEmpty {
                    EmptyStateView(
                        title: "Nothing matches",
                        message: noMatchMessage,
                        actionTitle: "Clear Search and Filters",
                        action: {
                            filter.searchText = ""
                            filter.clearFilters()
                        }
                    ) {
                        PixelSprite(SpriteLibrary.mushroom, pixelSize: 4)
                    }
                    .padding(PQSpace.l)
                    .pixelPanel()
                } else {
                    ForEach(results) { result in
                        NavigationLink(value: result.recipe) {
                            RecipeRowCard(recipe: result.recipe, note: result.matchNote)
                        }
                        .buttonStyle(PressableCardStyle())
                    }
                }
            }
            .padding(.horizontal, PQSpace.l)
            .padding(.vertical, PQSpace.m)
        }
        .scrollDismissesKeyboard(.immediately)
        .background(PaperBackground())
        .navigationTitle("Pantry")
        .searchable(text: $filter.searchText, prompt: "Titles, ingredients, notes, tags")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Menu {
                    Picker("Sort", selection: $sort) {
                        ForEach(LibrarySort.allCases) { Text($0.title).tag($0) }
                    }
                } label: {
                    Label("Sort: \(sort.title)", systemImage: "arrow.up.arrow.down")
                }
                .accessibilityLabel("Sort")
                .accessibilityValue(sort.title)
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isAdding = true
                } label: {
                    Label("Add Recipe", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $isAdding) {
            AddRecipeFlow(
                onSaved: { saved in path.append(saved) },
                onOpenExisting: { existing in
                    isAdding = false
                    path.append(existing)
                }
            )
        }
        .onChange(of: shelves.map(\.id)) { _, ids in
            // A deleted shelf can't stay selected.
            if let id = filter.shelfID, !ids.contains(id) { filter.shelfID = nil }
        }
    }

    /// Only tags that are on at least one recipe.
    private var usedTags: [Tag] {
        tags.filter { !($0.recipes ?? []).isEmpty }
    }

    private func resultCount(_ count: Int) -> some View {
        Text(filter.isFiltering
            ? "\(count) of \(recipes.count) recipes"
            : (count == 1 ? "1 recipe" : "\(count) recipes"))
            .font(PQFont.footnote)
            .foregroundStyle(PQColor.inkMuted)
            .accessibilityAddTraits(.updatesFrequently)
    }

    private var noMatchMessage: String {
        let term = filter.searchText.trimmingCharacters(in: .whitespaces)
        if !term.isEmpty, filter.activeFilterCount > 0 {
            return "No recipes mention “\(term)” with these filters. Try fewer filters or another word."
        }
        if !term.isEmpty {
            return "No recipe mentions “\(term)” in its title, ingredients, notes or tags."
        }
        return "No recipes fit these filters yet."
    }
}

/// Horizontally scrolling filter chips: Favorites, Status, Shelf, Tag, Clear.
private struct LibraryFilterBar: View {
    @Binding var filter: RecipeLibraryFilter
    let shelves: [RecipeCollection]
    let tags: [Tag]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: PQSpace.s) {
                SelectableChip(
                    title: "Favorites",
                    sprite: SpriteLibrary.star,
                    accent: .gold,
                    isSelected: filter.favoritesOnly
                ) {
                    filter.favoritesOnly.toggle()
                }

                Menu {
                    Picker("Status", selection: $filter.status) {
                        Text("Any Status").tag(RecipeStatus?.none)
                        ForEach(RecipeStatus.allCases, id: \.self) { status in
                            Text(status.displayName).tag(RecipeStatus?.some(status))
                        }
                    }
                } label: {
                    FilterMenuLabel(
                        title: filter.status?.displayName ?? "Status",
                        sprite: filter.status?.sprite ?? SpriteLibrary.check,
                        accent: filter.status?.accent ?? .moss,
                        isActive: filter.status != nil
                    )
                }
                .accessibilityLabel("Status filter")
                .accessibilityValue(filter.status?.displayName ?? "Any")

                if !shelves.isEmpty {
                    Menu {
                        Picker("Shelf", selection: $filter.shelfID) {
                            Text("Any Shelf").tag(UUID?.none)
                            ForEach(shelves) { shelf in
                                Text(shelf.name).tag(UUID?.some(shelf.id))
                            }
                        }
                    } label: {
                        let shelf = shelves.first { $0.id == filter.shelfID }
                        FilterMenuLabel(
                            title: shelf?.name ?? "Shelf",
                            sprite: shelf.map { SpriteLibrary.named($0.iconToken) } ?? SpriteLibrary.jar,
                            accent: shelf.map { PQAccent(token: $0.colorToken) } ?? .moss,
                            isActive: shelf != nil
                        )
                    }
                    .accessibilityLabel("Shelf filter")
                    .accessibilityValue(shelves.first { $0.id == filter.shelfID }?.name ?? "Any")
                }

                if !tags.isEmpty {
                    Menu {
                        Picker("Tag", selection: $filter.tagName) {
                            Text("Any Tag").tag(String?.none)
                            ForEach(tags) { tag in
                                Text("#\(tag.name)").tag(String?.some(tag.normalizedName))
                            }
                        }
                    } label: {
                        let tag = tags.first { $0.normalizedName == filter.tagName }
                        FilterMenuLabel(
                            title: tag.map { "#\($0.name)" } ?? "Tag",
                            sprite: SpriteLibrary.bookmark,
                            accent: .berry,
                            isActive: tag != nil
                        )
                    }
                    .accessibilityLabel("Tag filter")
                    .accessibilityValue(tags.first { $0.normalizedName == filter.tagName }.map { $0.name } ?? "Any")
                }

                if filter.activeFilterCount > 0 {
                    Button("Clear") { filter.clearFilters() }
                        .font(PQFont.label)
                        .foregroundStyle(PQColor.ink)
                        .padding(.horizontal, PQSpace.s)
                        .frame(minHeight: PQMetrics.minTouchTarget)
                        .accessibilityLabel("Clear filters")
                }
            }
            .padding(.vertical, PQSpace.xxs)
        }
    }
}

/// Chip-shaped label for a filter menu, with a down chevron.
private struct FilterMenuLabel: View {
    let title: String
    let sprite: SpriteArt
    let accent: PQAccent
    let isActive: Bool

    var body: some View {
        HStack(spacing: PQSpace.xs) {
            PixelSprite(sprite, pixelSize: 1.5)
            Text(title)
                .pqLabelStyle()
                .lineLimit(1)
            Image(systemName: "chevron.down")
                .font(.caption2.weight(.bold))
                .accessibilityHidden(true)
        }
        .foregroundStyle(PQColor.ink)
        .fixedSize()
        .padding(.horizontal, PQSpace.m)
        .frame(minHeight: PQMetrics.minTouchTarget)
        .background(
            ZStack {
                PixelPanelBackground(
                    fill: PQColor.surface,
                    border: isActive ? PQColor.outline : PQColor.outline.opacity(0.35),
                    showsShadow: false,
                    showsHighlight: false
                )
                if isActive {
                    PixelCornerShape().fill(accent.wash).padding(PQMetrics.borderWidth)
                }
            }
        )
    }
}

#if DEBUG
#Preview {
    NavigationStack { PantryLibraryView(path: .constant(NavigationPath())) }
        .modelContainer(PreviewContainer.shared)
}
#endif

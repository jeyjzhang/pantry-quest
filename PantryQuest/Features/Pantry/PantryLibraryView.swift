import SwiftData
import SwiftUI

/// Every recipe, with search (titles, ingredients, notes, tags), filters and sorting.
struct PantryLibraryView: View {
    @Binding var path: NavigationPath

    @Query(RecipeQueries.allRecipes) private var recipes: [Recipe]
    @Query(RecipeQueries.collections) private var shelves: [RecipeCollection]
    @Query(sort: \Tag.name) private var tags: [Tag]

    @AppStorage("pq.librarySort") private var sort: LibrarySort = .recent
    @Environment(\.modelContext) private var modelContext
    @State private var filter = RecipeLibraryFilter()
    @State private var isAdding = false
    /// Filtered and sorted outside `body`; nil until the first pass finishes.
    @State private var computed: [RecipeLibraryFilter.Result]?
    /// The search text the current results were computed for, to debounce only typing.
    @State private var appliedSearchText = ""

    /// Everything the results depend on. Recipe stamps are plain scalar reads, so building
    /// this in `body` is cheap; any edit (which bumps `updatedAt`), insert or delete changes it.
    private struct ResultsKey: Equatable {
        var filter: RecipeLibraryFilter
        var stamps: [RecipeStamp]
    }

    private struct RecipeStamp: Equatable {
        let id: PersistentIdentifier
        let updatedAt: Date
    }

    var body: some View {
        var current = filter
        current.sort = sort
        let key = ResultsKey(
            filter: current,
            stamps: recipes.map { RecipeStamp(id: $0.persistentModelID, updatedAt: $0.updatedAt) }
        )
        // A recipe deleted elsewhere may linger until the next pass; never read it.
        let results = (computed ?? []).filter { !$0.recipe.isDeleted && $0.recipe.modelContext != nil }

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
                } else if computed == nil {
                    EmptyView()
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
        .task(id: key) { await recompute(key) }
        .onChange(of: computed?.count) { old, new in
            // Announce changes VoiceOver users can't see; not the first fill on appear.
            guard old != nil, let count = new else { return }
            AccessibilityNotification.Announcement(count == 1 ? "1 recipe" : "\(count) recipes").post()
        }
        .onChange(of: shelves.map(\.id)) { _, ids in
            // A deleted shelf can't stay selected.
            if let id = filter.shelfID, !ids.contains(id) { filter.shelfID = nil }
        }
    }

    /// Filters off the render path. Typing is debounced; other changes apply at once.
    @MainActor
    private func recompute(_ key: ResultsKey) async {
        if key.filter.searchText != appliedSearchText, computed != nil {
            try? await Task.sleep(for: .milliseconds(150))
            guard !Task.isCancelled else { return }
        }
        // Older recipes get their search index once; saving doesn't change `updatedAt`.
        _ = try? SwiftDataRecipeRepository(context: modelContext).refreshSearchIndexes(recipes)
        guard !Task.isCancelled else { return }
        computed = key.filter.apply(to: recipes)
        appliedSearchText = key.filter.searchText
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

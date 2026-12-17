import SwiftUI

/// The three cookbook tabs. Each keeps its own navigation stack.
enum RootTab: String {
    case cookbook, pantry, shelves
}

struct RootView: View {
    @SceneStorage("pq.selectedTab") private var tab: RootTab = .cookbook
    @State private var cookbookPath = NavigationPath()
    @State private var pantryPath = NavigationPath()
    @State private var shelvesPath = NavigationPath()

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack(path: $cookbookPath) {
                CookbookHomeView(path: $cookbookPath)
                    .cookbookDestinations()
            }
            .tabItem { Label("Cookbook", systemImage: "book.closed.fill") }
            .tag(RootTab.cookbook)

            NavigationStack(path: $pantryPath) {
                PantryLibraryView(path: $pantryPath)
                    .cookbookDestinations()
            }
            .tabItem { Label("Pantry", systemImage: "basket.fill") }
            .tag(RootTab.pantry)

            NavigationStack(path: $shelvesPath) {
                ShelvesView()
                    .cookbookDestinations()
            }
            .tabItem { Label("Shelves", systemImage: "books.vertical.fill") }
            .tag(RootTab.shelves)
        }
        .tint(PQColor.ink)
    }
}

extension View {
    /// Recipe and shelf screens, reachable from every tab.
    func cookbookDestinations() -> some View {
        navigationDestination(for: Recipe.self) { recipe in
            RecipeDetailView(recipe: recipe)
        }
        .navigationDestination(for: RecipeCollection.self) { collection in
            CollectionDetailView(collection: collection)
        }
    }
}

/// Shown if the cookbook store cannot be opened. Nothing is deleted automatically.
struct StoreUnavailableView: View {
    let error: Error
    var retry: () -> Void = {}

    var body: some View {
        ScrollView {
            VStack(spacing: PQSpace.xl) {
                PixelSprite(SpriteLibrary.cookbook, pixelSize: 6, label: "Closed cookbook")
                ErrorBanner(
                    title: "Your cookbook couldn't open",
                    message: "Pantry Quest couldn't read its saved recipes. Your data has not been deleted. Close other apps, then try again."
                )
                Button("Try Again", action: retry)
                    .buttonStyle(ChunkyButtonStyle(variant: .primary))
                DisclosureGroup("Details for support") {
                    Text(String(describing: error))
                        .font(PQFont.caption)
                        .foregroundStyle(PQColor.inkMuted)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .font(PQFont.callout)
                .tint(PQColor.ink)
            }
            .padding(PQSpace.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(PaperBackground())
    }
}

#if DEBUG
#Preview {
    RootView()
        .environment(\.storeMode, .sample)
        .modelContainer(PreviewContainer.shared)
}
#endif

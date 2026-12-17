import SwiftUI
import UIKit

/// A recipe's cover: its photo as pixel art (or the plain photo, per the cover-style
/// setting), or, without a photo, food sprites picked from its ingredients.
///
/// Fast in long lists: it reads only the small inline `thumbnailData` (never the full
/// photo blob), renders and decodes off the main thread keyed by `imageVersion`, and
/// shows the sprite cover until the image is ready.
struct RecipeArtwork: View {
    let recipe: Recipe
    var spritePixelSize: CGFloat = 4
    var pixelGrid: PixelArtRenderer.Grid = .card

    @AppStorage(CoverStyle.storageKey) private var coverStyle: CoverStyle = .pixelArt
    @State private var loaded: LoadedCover?

    /// What a photo cover depends on. Built from cheap scalar reads only.
    struct CoverRequest: Hashable, Sendable {
        let recipeID: UUID
        let imageVersion: Int
        let grid: PixelArtRenderer.Grid
        let style: CoverStyle
        /// True for a recipe saved before thumbnails: check its photo once and make one.
        let needsBackfill: Bool

        /// Photo-mode decode size: covers use the thumbnail, the detail banner the full photo.
        var photoMaxPixelSize: Int { grid == .banner ? 1200 : Recipe.thumbnailMaxPixelSize }
        var usesFullPhoto: Bool { style == .photo && grid == .banner }
    }

    private struct LoadedCover {
        let request: CoverRequest
        let image: UIImage?
    }

    var body: some View {
        let request = coverRequest
        ZStack {
            if let request, let image = image(for: request) {
                photoCover(image, style: request.style)
            } else {
                spriteCover
            }
        }
        .clipped()
        .task(id: request) { await load(request) }
    }

    private var coverRequest: CoverRequest? {
        guard !recipe.isDeleted else { return nil }
        let backfill = recipe.needsPhotoBackfill
        guard backfill || recipe.thumbnailData != nil else { return nil }
        return CoverRequest(
            recipeID: recipe.id,
            imageVersion: recipe.imageVersion,
            grid: pixelGrid,
            style: coverStyle,
            needsBackfill: backfill
        )
    }

    /// A finished image from this view's last load or the shared caches (so a reused
    /// row shows its cover on the first frame), or nil while loading or on failure.
    private func image(for request: CoverRequest) -> UIImage? {
        guard !request.needsBackfill else { return nil }
        if let loaded, loaded.request == request { return loaded.image }
        return Self.cachedImage(for: request) ?? nil
    }

    private static func cachedImage(for request: CoverRequest) -> UIImage?? {
        switch request.style {
        case .pixelArt:
            PixelArtCache.shared.cached(recipeID: request.recipeID, imageVersion: request.imageVersion, grid: request.grid)
        case .photo:
            PhotoCoverCache.shared.cached(recipeID: request.recipeID, imageVersion: request.imageVersion, maxPixelSize: request.photoMaxPixelSize)
        }
    }

    @MainActor
    private func load(_ request: CoverRequest?) async {
        guard let request else { return }
        if request.needsBackfill {
            await backfillThumbnail()
            return
        }
        if let hit = Self.cachedImage(for: request) {
            loaded = LoadedCover(request: request, image: hit)
            return
        }
        // Model reads stay on the main actor; the heavy work doesn't.
        guard let data = request.usesFullPhoto ? (recipe.imageData ?? recipe.thumbnailData) : recipe.thumbnailData else { return }
        let image = await Task.detached(priority: .userInitiated) {
            Self.render(request, data: data)
        }.value
        guard !Task.isCancelled else { return }
        loaded = LoadedCover(request: request, image: image)
    }

    nonisolated private static func render(_ request: CoverRequest, data: Data) -> UIImage? {
        switch request.style {
        case .pixelArt:
            PixelArtCache.shared.cover(for: request.recipeID, imageVersion: request.imageVersion, imageData: data, grid: request.grid)
        case .photo:
            PhotoCoverCache.shared.image(for: request.recipeID, imageVersion: request.imageVersion, imageData: data, maxPixelSize: request.photoMaxPixelSize)
        }
    }

    /// One time per older recipe: read the full photo, make its thumbnail off the main
    /// thread, and store it. Changing the recipe re-runs `load` with the new version.
    @MainActor
    private func backfillThumbnail() async {
        let full = recipe.imageData
        let thumbnail: Data?
        if let full {
            thumbnail = await Task.detached(priority: .utility) { Recipe.makeThumbnail(from: full) }.value
        } else {
            thumbnail = nil
        }
        guard !Task.isCancelled, !recipe.isDeleted, recipe.needsPhotoBackfill, let context = recipe.modelContext else { return }
        recipe.applyBackfilledThumbnail(thumbnail)
        do {
            try context.save()
        } catch {
            // Not worth surfacing: the check simply runs again next time.
            context.rollback()
        }
    }

    @ViewBuilder
    private func photoCover(_ image: UIImage, style: CoverStyle) -> some View {
        switch style {
        case .pixelArt:
            Image(uiImage: image)
                .interpolation(.none)
                .resizable()
                .scaledToFill()
                .accessibilityLabel("Pixel art of \(recipe.title)")
        case .photo:
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .accessibilityLabel("Photo of \(recipe.title)")
        }
    }

    private var spriteCover: some View {
        let sprites = Self.coverSprites(for: recipe)
        return ZStack {
            Rectangle().fill(PQColor.slotFill)
            Rectangle().fill(placeholderAccent.wash)
            GeometryReader { proxy in
                let spriteWidth = sprites.reduce(0) { $0 + CGFloat($1.width) }
                let gaps = CGFloat(max(sprites.count - 1, 0)) * 2
                let tallest = CGFloat(sprites.map(\.height).max() ?? 12)
                // Whole-number pixels keep the art crisp; shrink to fit narrow cards.
                let fit = min(
                    (proxy.size.width * 0.86) / (spriteWidth + gaps),
                    (proxy.size.height * 0.78) / tallest
                )
                let pixel = max(1, min(spritePixelSize, fit.rounded(.down)))
                HStack(alignment: .bottom, spacing: pixel * 2) {
                    ForEach(Array(sprites.enumerated()), id: \.offset) { index, sprite in
                        PixelSprite(sprite, pixelSize: pixel)
                            // A gentle bob so a row of sprites looks arranged, not lined up.
                            .offset(y: index == 1 ? -pixel * 2 : 0)
                    }
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: Sprite covers

    /// What the sprite picker reads for a recipe. Faults tags, ingredients and steps.
    static func coverInput(for recipe: Recipe) -> RecipeSpritePicker.Input {
        RecipeSpritePicker.Input(
            title: recipe.title,
            tags: recipe.sortedTags.map(\.name),
            ingredients: recipe.orderedSections.flatMap { $0.orderedIngredients.map(\.name) },
            steps: recipe.orderedSteps.map(\.text)
        )
    }

    /// The sprite cover, cached by recipe id and `updatedAt` so a cache hit never touches
    /// relationships. Every edit that can change the input (save, shelf changes) bumps `updatedAt`.
    static func coverSprites(for recipe: Recipe) -> [SpriteArt] {
        let key = "\(recipe.id.uuidString)-\(recipe.updatedAt.timeIntervalSinceReferenceDate)" as NSString
        if let hit = coverSpriteCache.object(forKey: key) { return hit.sprites }
        let input = coverInput(for: recipe)
        let sprites = RecipeSpritePicker.sprites(
            title: input.title, tags: input.tags, ingredientNames: input.ingredients, steps: input.steps
        )
        coverSpriteCache.setObject(SpriteBox(sprites), forKey: key)
        return sprites
    }

    /// Tests use this to measure cold picks.
    static func clearCoverSpriteCache() {
        coverSpriteCache.removeAllObjects()
        RecipeSpritePicker.clearCache()
    }

    private final class SpriteBox {
        let sprites: [SpriteArt]
        init(_ sprites: [SpriteArt]) { self.sprites = sprites }
    }

    private static let coverSpriteCache: NSCache<NSString, SpriteBox> = {
        let cache = NSCache<NSString, SpriteBox>()
        cache.countLimit = 600
        return cache
    }()

    private var placeholderAccent: PQAccent {
        let accents: [PQAccent] = [.pumpkin, .moss, .berry, .gold]
        return accents[RecipeFormatting.stableIndex(for: recipe.title + "accent", modulo: accents.count)]
    }
}

/// Lets the cook flip covers between pixel art and the original photo (saved for the whole app).
struct CoverStyleToggle: View {
    @AppStorage(CoverStyle.storageKey) private var coverStyle: CoverStyle = .pixelArt

    var body: some View {
        Button {
            coverStyle = coverStyle == .pixelArt ? .photo : .pixelArt
        } label: {
            Label(
                coverStyle == .pixelArt ? "Show Photo" : "Show Pixel Art",
                systemImage: coverStyle == .pixelArt ? "photo" : "square.grid.3x3.fill"
            )
            .font(PQFont.label)
            .foregroundStyle(PQColor.ink)
            .padding(.horizontal, PQSpace.m)
            .padding(.vertical, PQSpace.s)
            .frame(minHeight: PQMetrics.minTouchTarget)
            .background(PixelPanelBackground(fill: PQColor.surface, showsShadow: false))
        }
        .buttonStyle(.plain)
        .accessibilityHint("Changes how recipe photos are shown everywhere in the app")
    }
}

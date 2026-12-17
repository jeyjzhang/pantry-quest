import SwiftUI
import UIKit

/// A recipe's cover: its photo as pixel art (or the plain photo, per the cover-style
/// setting), or, without a photo, food sprites picked from its ingredients.
struct RecipeArtwork: View {
    let recipe: Recipe
    var spritePixelSize: CGFloat = 4
    var pixelGrid: PixelArtRenderer.Grid = .card

    @AppStorage(CoverStyle.storageKey) private var coverStyle: CoverStyle = .pixelArt

    var body: some View {
        ZStack {
            if let data = recipe.imageData {
                photoCover(data)
            } else {
                spriteCover
            }
        }
        .clipped()
    }

    @ViewBuilder
    private func photoCover(_ data: Data) -> some View {
        if coverStyle == .pixelArt, let pixelArt = PixelArtCache.shared.cover(for: recipe.id, imageData: data, grid: pixelGrid) {
            Image(uiImage: pixelArt)
                .interpolation(.none)
                .resizable()
                .scaledToFill()
                .accessibilityLabel("Pixel art of \(recipe.title)")
        } else if let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .accessibilityLabel("Photo of \(recipe.title)")
        }
    }

    private var spriteCover: some View {
        let sprites = RecipeSpritePicker.sprites(
            title: recipe.title,
            tags: recipe.sortedTags.map(\.name),
            ingredientNames: recipe.orderedSections.flatMap { $0.orderedIngredients.map(\.name) },
            steps: recipe.orderedSteps.map(\.text)
        )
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

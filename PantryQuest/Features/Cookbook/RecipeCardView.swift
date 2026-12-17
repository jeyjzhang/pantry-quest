import SwiftUI

/// Vertical card used in horizontal shelves on the home screen.
struct RecipeCardView: View {
    let recipe: Recipe

    @ScaledMetric(relativeTo: .body) private var width: CGFloat = 172
    @ScaledMetric(relativeTo: .body) private var artHeight: CGFloat = 104

    var body: some View {
        VStack(alignment: .leading, spacing: PQSpace.s) {
            RecipeArtwork(recipe: recipe)
                .frame(height: artHeight)
                .frame(maxWidth: .infinity)
                .clipShape(PixelCornerShape())
                .overlay(alignment: .topTrailing) {
                    if recipe.isFavorite {
                        PixelSprite(SpriteLibrary.star, pixelSize: 2)
                            .padding(PQSpace.s)
                    }
                }

            Text(recipe.title)
                .font(PQFont.bodyEmphasis)
                .foregroundStyle(PQColor.ink)
                .lineLimit(2, reservesSpace: true)
                .multilineTextAlignment(.leading)

            HStack(spacing: PQSpace.s) {
                StatusBadge(status: recipe.status, compact: true)
                if let total = RecipeFormatting.duration(minutes: recipe.totalMinutes) {
                    Text(total)
                        .font(PQFont.caption)
                        .foregroundStyle(PQColor.inkMuted)
                        .lineLimit(1)
                }
            }
        }
        .padding(PQSpace.m)
        .frame(width: width, alignment: .leading)
        .pixelPanel()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(RecipeFormatting.accessibilitySummary(for: recipe))
    }
}

/// Horizontal row card used at accessibility text sizes and in lists.
struct RecipeRowCard: View {
    let recipe: Recipe
    /// Extra context under the title, e.g. why a search matched.
    var note: String?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var artSize: CGFloat = 64

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: PQSpace.m))
            : AnyLayout(HStackLayout(alignment: .center, spacing: PQSpace.m))

        layout {
            RecipeArtwork(recipe: recipe, spritePixelSize: 3, pixelGrid: .thumbnail)
                .frame(width: artSize, height: artSize)
                .clipShape(PixelCornerShape())

            VStack(alignment: .leading, spacing: PQSpace.xs) {
                HStack(alignment: .firstTextBaseline, spacing: PQSpace.xs) {
                    Text(recipe.title)
                        .font(PQFont.bodyEmphasis)
                        .foregroundStyle(PQColor.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if recipe.isFavorite {
                        PixelSprite(SpriteLibrary.star, pixelSize: 1.5)
                    }
                }
                HStack(spacing: PQSpace.s) {
                    StatusBadge(status: recipe.status)
                    if let total = RecipeFormatting.duration(minutes: recipe.totalMinutes) {
                        Text(total)
                            .font(PQFont.caption)
                            .foregroundStyle(PQColor.inkMuted)
                    }
                }
                if let note {
                    Text(note)
                        .font(PQFont.footnote)
                        .foregroundStyle(PQColor.inkMuted)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(PQSpace.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(RecipeFormatting.accessibilitySummary(for: recipe) + (note.map { ". \($0)" } ?? ""))
    }
}

/// Recipes laid out as a horizontal shelf, or a vertical list at accessibility sizes.
struct RecipeShelf: View {
    let recipes: [Recipe]

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(spacing: PQSpace.m) {
                ForEach(recipes) { recipe in
                    NavigationLink(value: recipe) { RecipeRowCard(recipe: recipe) }
                        .buttonStyle(PressableCardStyle())
                }
            }
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: PQSpace.m) {
                    ForEach(recipes) { recipe in
                        NavigationLink(value: recipe) { RecipeCardView(recipe: recipe) }
                            .buttonStyle(PressableCardStyle())
                    }
                }
                .padding(.trailing, PQSpace.s)
                .padding(.bottom, PQSpace.xs)
            }
        }
    }
}

/// Cards sink a pixel when pressed, echoing the chunky buttons.
struct PressableCardStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .offset(y: configuration.isPressed ? 2 : 0)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: PQMotion.press), value: configuration.isPressed)
    }
}

#if DEBUG
#Preview("Cards") {
    VStack(spacing: PQSpace.l) {
        RecipeCardView(recipe: PreviewContainer.recipe(titled: "Brown Butter Miso Noodles"))
        RecipeRowCard(recipe: PreviewContainer.recipe(titled: "Slow Sunday Ragù"))
    }
    .padding()
    .background(PaperBackground())
    .modelContainer(PreviewContainer.shared)
}
#endif

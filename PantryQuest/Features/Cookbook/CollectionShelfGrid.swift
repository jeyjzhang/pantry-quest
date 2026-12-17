import SwiftUI

/// Cookbook shelves shown as an inventory grid of slots.
struct CollectionShelfGrid: View {
    let collections: [RecipeCollection]

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let minimum: CGFloat = dynamicTypeSize.isAccessibilitySize ? 150 : 92
        LazyVGrid(columns: [GridItem(.adaptive(minimum: minimum), spacing: PQSpace.m, alignment: .top)], spacing: PQSpace.l) {
            ForEach(collections) { collection in
                NavigationLink(value: collection) {
                    CollectionSlotTile(collection: collection)
                }
                .buttonStyle(PressableCardStyle())
            }
        }
    }
}

struct CollectionSlotTile: View {
    let collection: RecipeCollection

    var body: some View {
        VStack(spacing: PQSpace.s) {
            InventorySlot(accent: PQAccent(token: collection.colorToken), count: collection.recipeCount) {
                PixelSprite(SpriteLibrary.named(collection.iconToken), pixelSize: 3)
            }
            Text(collection.name)
                .pqLabelStyle()
                .foregroundStyle(PQColor.ink)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(collection.name) shelf")
        .accessibilityValue(collection.recipeCount == 1 ? "1 recipe" : "\(collection.recipeCount) recipes")
    }
}

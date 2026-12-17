import SwiftUI

/// A cookbook "tab" label that sits on the top edge of a content panel,
/// like a divider tab in a recipe binder.
struct CookbookTab: View {
    let title: String
    var sprite: SpriteArt?
    var accent: PQAccent = .moss

    var body: some View {
        HStack(spacing: PQSpace.s) {
            if let sprite {
                PixelSprite(sprite, pixelSize: 2)
            }
            Text(title)
                .pqLabelStyle(PQFont.heading)
                .foregroundStyle(accent.onFill)
        }
        .padding(.horizontal, PQSpace.m)
        .padding(.vertical, PQSpace.s)
        .background(PixelPanelBackground(fill: accent.fill, showsShadow: false))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// A titled section: cookbook tab + panel holding the content.
struct CookbookSection<Content: View, Trailing: View>: View {
    let title: String
    var sprite: SpriteArt?
    var accent: PQAccent = .moss
    @ViewBuilder var trailing: () -> Trailing
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: -PQMetrics.borderWidth) {
            HStack(alignment: .bottom) {
                CookbookTab(title: title, sprite: sprite, accent: accent)
                    .padding(.leading, PQSpace.m)
                Spacer(minLength: PQSpace.s)
                trailing()
                    .padding(.trailing, PQSpace.s)
                    .padding(.bottom, PQSpace.s)
            }
            .zIndex(1)

            content()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(PQSpace.l)
                .pixelPanel()
        }
    }
}

extension CookbookSection where Trailing == EmptyView {
    init(title: String, sprite: SpriteArt? = nil, accent: PQAccent = .moss, @ViewBuilder content: @escaping () -> Content) {
        self.init(title: title, sprite: sprite, accent: accent, trailing: { EmptyView() }, content: content)
    }
}

#Preview {
    CookbookSection(title: "Ingredients", sprite: SpriteLibrary.carrot, accent: .pumpkin) {
        Text("2 cups flour").font(PQFont.body).foregroundStyle(PQColor.ink)
    }
    .padding()
    .background(PaperBackground())
}

import SwiftUI

/// The three ways to add a recipe.
enum AddRecipeMethod: String, CaseIterable, Identifiable {
    case link, pastedText, manual

    var id: String { rawValue }

    var title: String {
        switch self {
        case .link: "Paste a Link"
        case .pastedText: "Paste Recipe Text"
        case .manual: "Write It by Hand"
        }
    }

    var detail: String {
        switch self {
        case .link: "Save a recipe page or an Instagram post. Public recipe pages are read for you; for posts, you paste the caption."
        case .pastedText: "Paste a caption or note. We'll sort it into ingredients and steps for you to review."
        case .manual: "Type a recipe in yourself — perfect for family favorites."
        }
    }

    var sprite: SpriteArt {
        switch self {
        case .link: SpriteLibrary.bookmark
        case .pastedText: SpriteLibrary.cookbook
        case .manual: SpriteLibrary.carrot
        }
    }

    var accent: PQAccent {
        switch self {
        case .link: .pumpkin
        case .pastedText: .gold
        case .manual: .moss
        }
    }

    /// Methods are switched on as their phases ship.
    var isAvailable: Bool { true }

    /// Available methods first, so the one that works is never below the fold.
    static var displayOrder: [AddRecipeMethod] {
        allCases.filter(\.isAvailable) + allCases.filter { !$0.isAvailable }
    }
}

/// Method chooser shown from the Add Recipe button.
struct AddRecipeMethodSheet: View {
    /// Called with the chosen method. The presenter replaces this sheet with the next screen.
    var onChoose: (AddRecipeMethod) -> Void = { _ in }

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PQSpace.l) {
                    Text("How would you like to add it?")
                        .font(PQFont.body)
                        .foregroundStyle(PQColor.inkMuted)
                    ForEach(AddRecipeMethod.displayOrder) { method in
                        if method.isAvailable {
                            Button {
                                onChoose(method)
                            } label: {
                                AddRecipeMethodCard(method: method)
                            }
                            .buttonStyle(PressableCardStyle())
                        } else {
                            AddRecipeMethodCard(method: method)
                        }
                    }
                }
                .padding(PQSpace.l)
            }
            .background(PaperBackground())
            .navigationTitle("Add a Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

private struct AddRecipeMethodCard: View {
    let method: AddRecipeMethod

    var body: some View {
        HStack(alignment: .top, spacing: PQSpace.m) {
            InventorySlot(accent: method.accent) {
                PixelSprite(method.sprite, pixelSize: 3)
            }
            .frame(width: 56)
            .saturation(method.isAvailable ? 1 : 0.4)

            VStack(alignment: .leading, spacing: PQSpace.xs) {
                Text(method.title)
                    .pqHeadingStyle()
                    .foregroundStyle(PQColor.ink)
                Text(method.detail)
                    .font(PQFont.callout)
                    .foregroundStyle(PQColor.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
                if !method.isAvailable {
                    Text("Coming soon")
                        .pqLabelStyle(PQFont.counter)
                        .foregroundStyle(PQColor.ink)
                        .padding(.horizontal, PQSpace.s)
                        .padding(.vertical, PQSpace.xs)
                        .background(PixelPanelBackground(fill: PQColor.surfaceSunken, showsShadow: false, showsHighlight: false))
                        .padding(.top, PQSpace.xs)
                }
            }
            Spacer(minLength: 0)
            if method.isAvailable {
                Image(systemName: "chevron.right")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(PQColor.inkMuted)
                    .padding(.top, PQSpace.s)
                    .accessibilityHidden(true)
            }
        }
        .padding(PQSpace.l)
        .pixelPanel(fill: method.isAvailable ? PQColor.surface : PQColor.surface.opacity(0.7))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(method.title). \(method.detail)")
        .accessibilityValue(method.isAvailable ? "" : "Coming soon")
        .accessibilityAddTraits(method.isAvailable ? .isButton : [])
    }
}

#Preview {
    Text("Cookbook")
        .sheet(isPresented: .constant(true)) { AddRecipeMethodSheet() }
}

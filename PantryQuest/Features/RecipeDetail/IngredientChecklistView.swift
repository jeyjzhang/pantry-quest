import SwiftUI

/// Ingredient sections with tap-to-check rows. Checked state is passed in as a
/// binding so it can stay temporary (detail) or be persisted (cooking mode).
struct IngredientChecklistView: View {
    let sections: [IngredientSection]
    @Binding var checkedIDs: Set<UUID>

    /// A section with its ingredients sorted once per render.
    private struct SortedSection: Identifiable {
        let section: IngredientSection
        let ingredients: [Ingredient]
        var id: UUID { section.id }
    }

    var body: some View {
        let nonEmpty = sections
            .map { SortedSection(section: $0, ingredients: $0.orderedIngredients) }
            .filter { !$0.ingredients.isEmpty }
        if nonEmpty.isEmpty {
            Text("No ingredients listed yet.")
                .font(PQFont.callout)
                .foregroundStyle(PQColor.inkMuted)
        } else {
            VStack(alignment: .leading, spacing: PQSpace.l) {
                ForEach(nonEmpty) { sorted in
                    VStack(alignment: .leading, spacing: PQSpace.s) {
                        if let title = sorted.section.displayTitle {
                            Text(title)
                                .pqHeadingStyle()
                                .foregroundStyle(PQColor.ink)
                                .accessibilityAddTraits(.isHeader)
                        }
                        ForEach(sorted.ingredients) { ingredient in
                            IngredientRow(
                                ingredient: ingredient,
                                isChecked: checkedIDs.contains(ingredient.id),
                                toggle: { toggle(ingredient.id) }
                            )
                        }
                    }
                }
            }
        }
    }

    private func toggle(_ id: UUID) {
        if checkedIDs.contains(id) {
            checkedIDs.remove(id)
        } else {
            checkedIDs.insert(id)
        }
    }
}

struct IngredientRow: View {
    let ingredient: Ingredient
    let isChecked: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            HStack(alignment: .top, spacing: PQSpace.m) {
                PixelCheckbox(isChecked: isChecked)
                VStack(alignment: .leading, spacing: PQSpace.xxs) {
                    lineText
                        .font(PQFont.body)
                        .foregroundStyle(isChecked ? PQColor.inkMuted : PQColor.ink)
                        .strikethrough(isChecked, color: PQColor.inkMuted)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if let note = ingredient.note, !note.isEmpty {
                        Text(note)
                            .font(PQFont.footnote)
                            .foregroundStyle(PQColor.inkMuted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if ingredient.isUncertain {
                        UncertainBadge()
                    }
                }
                Spacer(minLength: 0)
            }
            .frame(minHeight: PQMetrics.minTouchTarget, alignment: .center)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ingredient.spokenText + (ingredient.isUncertain ? ". Imported automatically, please double-check" : ""))
        .accessibilityValue(isChecked ? "Checked" : "Not checked")
        .accessibilityAddTraits(.isToggle)
    }

    private var lineText: Text {
        if let measure = ingredient.measureText {
            return Text(measure).fontWeight(.bold) + Text(" ") + Text(ingredient.name)
        }
        return Text(ingredient.name)
    }
}

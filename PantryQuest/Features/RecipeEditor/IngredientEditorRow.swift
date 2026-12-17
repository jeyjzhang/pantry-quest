import SwiftUI

/// One editable ingredient line: quantity, unit, name, optional note, and a row menu.
struct IngredientEditorRow: View {
    @Binding var ingredient: IngredientDraft
    var focus: FocusState<EditorField?>.Binding
    let canMoveUp: Bool
    let canMoveDown: Bool
    /// Other sections this ingredient can move to.
    let otherSections: [(id: UUID, title: String)]
    let onSubmit: () -> Void
    let onMove: (Int) -> Void
    let onMoveToSection: (UUID) -> Void
    let onDelete: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var showsNoteField = false
    @ScaledMetric(relativeTo: .body) private var quantityWidth: CGFloat = 58
    @ScaledMetric(relativeTo: .body) private var unitWidth: CGFloat = 66

    var body: some View {
        VStack(alignment: .leading, spacing: PQSpace.s) {
            HStack(alignment: .center, spacing: PQSpace.s) {
                fields
                rowMenu
            }
            if showsNoteField || !ingredient.note.isEmpty {
                TextField("Note, e.g. finely chopped", text: $ingredient.note)
                    .font(PQFont.footnote)
                    .foregroundStyle(PQColor.inkMuted)
                    .padding(.leading, PQSpace.s)
                    .accessibilityLabel("Note for \(ingredient.name.isEmpty ? "ingredient" : ingredient.name)")
            }
            if ingredient.isUncertain {
                HStack(spacing: PQSpace.m) {
                    UncertainBadge()
                    Button("Looks right") { ingredient.isUncertain = false }
                        .font(PQFont.label)
                        .foregroundStyle(PQColor.ink)
                }
            }
        }
        .padding(.vertical, PQSpace.xxs)
        .onChange(of: [ingredient.quantity, ingredient.unit, ingredient.name]) {
            if ingredient.isUncertain { ingredient.isUncertain = false }
        }
        .accessibilityAction(named: "Move up") { if canMoveUp { onMove(-1) } }
        .accessibilityAction(named: "Move down") { if canMoveDown { onMove(1) } }
        .accessibilityAction(named: "Delete ingredient", onDelete)
    }

    @ViewBuilder
    private var fields: some View {
        let quantity = TextField("Qty", text: $ingredient.quantity)
            .keyboardType(.numbersAndPunctuation)
            .cozyField()
            .accessibilityLabel("Quantity")
        let unit = TextField("Unit", text: $ingredient.unit)
            .textInputAutocapitalization(.never)
            .cozyField()
            .accessibilityLabel("Unit")
        let name = TextField("Ingredient", text: $ingredient.name)
            .focused(focus, equals: .ingredientName(ingredient.id))
            .submitLabel(.next)
            .onSubmit(onSubmit)
            .cozyField()
            .accessibilityLabel("Ingredient name")

        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: PQSpace.s) {
                HStack(spacing: PQSpace.s) { quantity; unit }
                name
            }
        } else {
            HStack(spacing: PQSpace.s) {
                quantity.frame(width: quantityWidth)
                unit.frame(width: unitWidth)
                name
            }
        }
    }

    private var rowMenu: some View {
        Menu {
            Button {
                showsNoteField = true
            } label: {
                Label("Add Note", systemImage: "text.bubble")
            }
            .disabled(showsNoteField || !ingredient.note.isEmpty)
            Button { onMove(-1) } label: { Label("Move Up", systemImage: "arrow.up") }
                .disabled(!canMoveUp)
            Button { onMove(1) } label: { Label("Move Down", systemImage: "arrow.down") }
                .disabled(!canMoveDown)
            if !otherSections.isEmpty {
                Menu {
                    ForEach(otherSections, id: \.id) { section in
                        Button(section.title) { onMoveToSection(section.id) }
                    }
                } label: {
                    Label("Move to Section", systemImage: "arrow.right.square")
                }
            }
            Divider()
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        } label: {
            Image(systemName: "ellipsis.circle")
                .font(.body)
                .foregroundStyle(PQColor.inkMuted)
                .frame(width: PQMetrics.minTouchTarget, height: PQMetrics.minTouchTarget)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("More options for \(ingredient.name.isEmpty ? "ingredient" : ingredient.name)")
    }
}

/// One editable instruction step with its number.
struct StepEditorRow: View {
    @Binding var step: StepDraft
    let number: Int
    var focus: FocusState<EditorField?>.Binding
    let canMoveUp: Bool
    let canMoveDown: Bool
    let onMove: (Int) -> Void
    let onInsertBelow: () -> Void
    let onDelete: () -> Void

    @ScaledMetric(relativeTo: .body) private var badgeSize: CGFloat = 28

    var body: some View {
        VStack(alignment: .leading, spacing: PQSpace.s) {
            HStack(alignment: .top, spacing: PQSpace.s) {
                Text("\(number)")
                    .font(PQFont.heading)
                    .monospacedDigit()
                    .foregroundStyle(PQColor.onAccent)
                    .minimumScaleFactor(0.6)
                    .frame(width: badgeSize, height: badgeSize)
                    .background(PixelCornerShape(step: 2).fill(PQColor.moss))
                    .padding(.top, PQSpace.xs)
                    .accessibilityHidden(true)
                TextField("Describe this step", text: $step.text, axis: .vertical)
                    .lineLimit(2...12)
                    .focused(focus, equals: .step(step.id))
                    .cozyField()
                    .accessibilityLabel("Step \(number)")
                Menu {
                    Button(action: onInsertBelow) { Label("Add Step Below", systemImage: "plus") }
                    Button { onMove(-1) } label: { Label("Move Up", systemImage: "arrow.up") }
                        .disabled(!canMoveUp)
                    Button { onMove(1) } label: { Label("Move Down", systemImage: "arrow.down") }
                        .disabled(!canMoveDown)
                    Divider()
                    Button(role: .destructive, action: onDelete) { Label("Delete", systemImage: "trash") }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.body)
                        .foregroundStyle(PQColor.inkMuted)
                        .frame(width: PQMetrics.minTouchTarget, height: PQMetrics.minTouchTarget)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("More options for step \(number)")
            }
            if step.isUncertain {
                HStack(spacing: PQSpace.m) {
                    UncertainBadge()
                    Button("Looks right") { step.isUncertain = false }
                        .font(PQFont.label)
                        .foregroundStyle(PQColor.ink)
                }
                .padding(.leading, badgeSize + PQSpace.s)
            }
        }
        .padding(.vertical, PQSpace.xxs)
        .onChange(of: step.text) {
            if step.isUncertain { step.isUncertain = false }
        }
        .accessibilityAction(named: "Move up") { if canMoveUp { onMove(-1) } }
        .accessibilityAction(named: "Move down") { if canMoveDown { onMove(1) } }
        .accessibilityAction(named: "Delete step", onDelete)
    }
}

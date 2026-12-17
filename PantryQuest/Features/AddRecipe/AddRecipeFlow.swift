import SwiftUI

/// The whole add-a-recipe journey in one sheet: choose a method, (link / paste), review and save.
/// Stages swap inside the same sheet instead of closing one sheet and opening another,
/// which SwiftUI can drop if the two presentations overlap.
struct AddRecipeFlow: View {
    var onSaved: (Recipe) -> Void = { _ in }
    /// The link entered is already saved; show that recipe instead.
    var onOpenExisting: (Recipe) -> Void = { _ in }

    private enum Stage {
        case choose
        case link
        case paste(linked: RecipeDraft?, duplicateAcknowledged: Bool)
        case editor(ImportedRecipe?)
    }

    @State private var stage: Stage = .choose

    var body: some View {
        switch stage {
        case .choose:
            AddRecipeMethodSheet { method in
                switch method {
                case .manual: stage = .editor(nil)
                case .pastedText: stage = .paste(linked: nil, duplicateAcknowledged: false)
                case .link: stage = .link
                }
            }
        case .link:
            LinkImportView(
                onImport: { stage = .editor($0) },
                onPasteInstead: { stage = .paste(linked: $0, duplicateAcknowledged: $1) },
                onOpenExisting: onOpenExisting
            )
            .presentationDetents([.large])
        case .paste(let linked, let acknowledged):
            PasteRecipeTextView(linkedDraft: linked, duplicateAcknowledged: acknowledged) { stage = .editor($0) }
                .presentationDetents([.large])
        case .editor(let imported):
            RecipeEditorSheet(recipe: nil, imported: imported, onSaved: onSaved)
                .presentationDetents([.large])
        }
    }
}

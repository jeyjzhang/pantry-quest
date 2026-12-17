import Foundation
import Observation

/// State for one editing session: the draft, what it started as, and autosave.
@MainActor
@Observable
final class RecipeEditorModel {
    var draft: RecipeDraft
    /// The draft as it was when editing began (or after resuming); used for dirty checks.
    private(set) var original: RecipeDraft
    /// A previously autosaved draft the user can resume.
    private(set) var recoverableDraft: StoredDraft?
    /// Validation messages are shown only after the first Save attempt.
    var showsValidation = false

    let isNewRecipe: Bool
    let draftKey: String
    /// What the parser found, shown at the top of the editor while reviewing an import.
    private(set) var importReport: ImportReport?
    /// Set when the cook already confirmed re-adding a link saved before.
    let duplicateAcknowledged: Bool

    @ObservationIgnored private let draftStore: any RecipeDraftStoring
    @ObservationIgnored private var autosaveTask: Task<Void, Never>?

    /// - Parameters:
    ///   - resuming: open directly on this stored draft instead of the saved recipe.
    ///   - imported: open a new recipe on a freshly sorted import. It counts as unsaved work,
    ///     so closing the editor asks before throwing it away.
    init(
        recipe: Recipe?,
        draftStore: any RecipeDraftStoring,
        resuming stored: StoredDraft? = nil,
        imported: ImportedRecipe? = nil
    ) {
        let base = recipe.map(RecipeDraft.init(recipe:)) ?? RecipeDraft()
        self.isNewRecipe = recipe == nil
        self.draftKey = RecipeDraftKeys.key(for: recipe?.id)
        self.draftStore = draftStore
        self.original = base
        self.draft = imported?.draft ?? stored?.draft ?? base
        self.importReport = imported?.report
        self.duplicateAcknowledged = imported?.duplicateAcknowledged ?? false
    }

    var isReviewingImport: Bool { importReport != nil }

    func dismissImportReport() {
        importReport = nil
    }

    var isDirty: Bool { draft != original }
    var issues: [DraftIssue] { draft.issues }

    func issueIsVisible(_ issue: DraftIssue) -> Bool {
        showsValidation && issues.contains(issue)
    }

    // MARK: Interrupted editing

    func checkForRecoverableDraft() {
        guard let stored = draftStore.load(key: draftKey), stored.draft != draft else { return }
        recoverableDraft = stored
    }

    func resumeRecoverableDraft() {
        guard let stored = recoverableDraft else { return }
        var resumed = stored.draft
        resumed.recipeID = original.recipeID
        draft = resumed
        recoverableDraft = nil
    }

    func discardRecoverableDraft() {
        draftStore.remove(key: draftKey)
        recoverableDraft = nil
    }

    /// Debounced autosave; call whenever the draft changes.
    func scheduleAutosave() {
        autosaveTask?.cancel()
        autosaveTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled else { return }
            self?.saveDraftNow()
        }
    }

    /// Writes the draft to disk. Returns false only if writing failed, so "Keep as Draft"
    /// never closes the editor on a draft that wasn't kept.
    @discardableResult
    func saveDraftNow() -> Bool {
        autosaveTask?.cancel()
        // Don't overwrite an older unsaved draft while its resume banner is still showing.
        guard recoverableDraft == nil else { return true }
        if isDirty {
            do {
                try draftStore.save(StoredDraft(draft: draft, savedAt: .now), key: draftKey)
            } catch {
                return false
            }
        } else {
            draftStore.remove(key: draftKey)
        }
        return true
    }

    func clearStoredDraft() {
        autosaveTask?.cancel()
        draftStore.remove(key: draftKey)
    }
}

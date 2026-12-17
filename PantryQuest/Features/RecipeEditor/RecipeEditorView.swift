import PhotosUI
import SwiftData
import SwiftUI

/// Presents the editor with its dependencies read from the environment.
struct RecipeEditorSheet: View {
    let recipe: Recipe?
    var resuming: StoredDraft?
    var imported: ImportedRecipe?
    var onSaved: (Recipe) -> Void = { _ in }
    /// Called after the user confirms deleting the recipe; the presenter performs the delete.
    var onDeleteConfirmed: () -> Void = {}

    @Environment(\.recipeDraftStore) private var draftStore
    @State private var model: RecipeEditorModel?

    var body: some View {
        if let model {
            RecipeEditorView(model: model, onSaved: onSaved, onDeleteConfirmed: onDeleteConfirmed)
        } else {
            PaperBackground()
                .onAppear {
                    model = RecipeEditorModel(recipe: recipe, draftStore: draftStore, resuming: resuming, imported: imported)
                }
        }
    }
}

/// Create or edit every field of a recipe. Works on a draft; nothing is written
/// to the cookbook until Save.
struct RecipeEditorView: View {
    @State private var model: RecipeEditorModel
    let onSaved: (Recipe) -> Void
    let onDeleteConfirmed: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.recipeRepositoryFactory) private var makeRepository
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @Query(RecipeQueries.collections) private var collections: [RecipeCollection]
    @Query(sort: \Tag.name) private var knownTags: [Tag]

    @FocusState private var focus: EditorField?
    @State private var editMode: EditMode = .inactive
    @State private var photoItem: PhotosPickerItem?
    @State private var isLoadingPhoto = false
    @State private var photoError: String?
    @State private var tagEntry = ""
    @State private var newShelfName = ""
    @State private var shelfError: String?
    @State private var isConfirmingCancel = false
    @State private var isConfirmingDelete = false
    @State private var duplicateTitle: String?
    @State private var errorMessage: String?
    /// A small decoded copy of the photo, made off the main thread when the photo changes
    /// (decoding the full JPEG in body ran on every keystroke).
    @State private var photoPreview: UIImage?
    @State private var photoTask: Task<Void, Never>?

    init(model: RecipeEditorModel, onSaved: @escaping (Recipe) -> Void, onDeleteConfirmed: @escaping () -> Void) {
        _model = State(initialValue: model)
        self.onSaved = onSaved
        self.onDeleteConfirmed = onDeleteConfirmed
    }

    var body: some View {
        NavigationStack {
            List {
                if let stored = model.recoverableDraft {
                    Section {
                        ResumeDraftBanner(
                            savedAt: stored.savedAt,
                            kind: model.isReviewingImport ? .otherUnfinishedRecipe(title: stored.draft.title) : .sameRecipe,
                            onResume: {
                                model.resumeRecoverableDraft()
                                model.dismissImportReport()
                            },
                            onDiscard: { model.discardRecoverableDraft() }
                        )
                        .editorRow()
                    }
                }
                if let report = model.importReport {
                    Section {
                        ImportReviewBanner(
                            report: report,
                            remainingUncertain: model.draft.uncertainCount,
                            hasTitle: !model.draft.title.trimmed.isEmpty,
                            onDismiss: { withAnimation(reduceMotion ? nil : .default) { model.dismissImportReport() } }
                        )
                        .editorRow()
                    }
                }
                if model.showsValidation, !model.issues.isEmpty {
                    Section {
                        ForEach(model.issues) { FieldMessage(text: $0.message) }
                            .editorRow()
                    }
                }
                photoSection
                basicsSection
                timingSection
                ingredientSections
                stepsSection
                shelvesSection
                tagsSection
                sourceSection
                notesSection
                if let original = model.draft.originalImportText, !original.isEmpty {
                    Section {
                        OriginalTextDisclosure(text: original)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets())
                    }
                }
                if !model.isNewRecipe { deleteSection }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(PaperBackground())
            .environment(\.editMode, $editMode)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(model.isReviewingImport ? "Review Recipe" : model.isNewRecipe ? "New Recipe" : "Edit Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
            .interactiveDismissDisabled(model.isDirty)
            .onAppear {
                model.checkForRecoverableDraft()
                if model.isNewRecipe, !model.isReviewingImport, model.draft.title.isEmpty, model.recoverableDraft == nil {
                    focus = .title
                }
            }
            .onChange(of: model.draft) { model.scheduleAutosave() }
            .onChange(of: scenePhase) { _, phase in
                if phase != .active { model.saveDraftNow() }
            }
            .onChange(of: photoItem) { _, item in loadPhoto(item) }
            .confirmationDialog("Discard your changes?", isPresented: $isConfirmingCancel, titleVisibility: .visible) {
                Button("Keep as Draft") {
                    if model.saveDraftNow() {
                        dismiss()
                    } else {
                        errorMessage = "Couldn't keep this draft. Save the recipe, or keep editing and try again."
                    }
                }
                Button("Discard Changes", role: .destructive) {
                    model.clearStoredDraft()
                    dismiss()
                }
                Button("Keep Editing", role: .cancel) {}
            } message: {
                Text("A kept draft is offered again the next time you open this recipe.")
            }
            .confirmationDialog("Delete this recipe?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
                Button("Delete Recipe", role: .destructive) {
                    model.clearStoredDraft()
                    onDeleteConfirmed()
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This removes it from your cookbook and every shelf. It can't be undone.")
            }
            .alert(
                "You've saved this link before",
                isPresented: Binding(get: { duplicateTitle != nil }, set: { if !$0 { duplicateTitle = nil } })
            ) {
                Button("Save Anyway") { save(ignoringDuplicate: true) }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("“\(duplicateTitle ?? "")” already uses this source link.")
            }
            .alert(
                "Couldn't save",
                isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") {
                if model.isDirty {
                    isConfirmingCancel = true
                } else {
                    model.clearStoredDraft()
                    dismiss()
                }
            }
        }
        ToolbarItem(placement: .confirmationAction) {
            Button("Save") { save(ignoringDuplicate: model.duplicateAcknowledged) }
                .fontWeight(.bold)
        }
        ToolbarItemGroup(placement: .keyboard) {
            Spacer()
            Button("Done") { focus = nil }
        }
    }

    // MARK: - Sections

    private var photoSection: some View {
        Section {
            VStack(spacing: PQSpace.m) {
                ZStack {
                    if model.draft.imageData != nil, let image = photoPreview {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .accessibilityLabel("Recipe photo")
                    } else {
                        Rectangle().fill(PQColor.slotFill)
                        VStack(spacing: PQSpace.s) {
                            PixelSprite(SpriteLibrary.potSteamA, pixelSize: 4)
                            Text("No photo yet")
                                .font(PQFont.footnote)
                                .foregroundStyle(PQColor.inkMuted)
                        }
                    }
                    if isLoadingPhoto {
                        Rectangle().fill(PQColor.surface.opacity(0.7))
                        PixelLoadingIndicator(label: "Preparing photo")
                    }
                }
                .frame(height: 170)
                .frame(maxWidth: .infinity)
                .clipShape(PixelCornerShape())
                .task(id: model.draft.imageData) {
                    guard let data = model.draft.imageData else { photoPreview = nil; return }
                    photoPreview = await Task.detached(priority: .userInitiated) {
                        ImageDownsampler.jpegData(from: data, maxPixelSize: 800).flatMap(UIImage.init(data:))
                    }.value
                }

                HStack(spacing: PQSpace.m) {
                    let pickerTitle = model.draft.imageData == nil ? "Add Photo" : "Replace"
                    PhotosPicker(selection: $photoItem, matching: .images, photoLibrary: .shared()) {
                        Text(pickerTitle)
                    }
                    .buttonStyle(ChunkyButtonStyle(variant: .secondary))
                    if model.draft.imageData != nil {
                        Button("Remove") {
                            model.draft.imageData = nil
                            photoItem = nil
                        }
                        .buttonStyle(ChunkyButtonStyle(variant: .secondary))
                    }
                }
                if let photoError {
                    FieldMessage(text: photoError)
                }
            }
            .padding(.vertical, PQSpace.xs)
            .editorRow()
        }
    }

    private var basicsSection: some View {
        Section {
            VStack(alignment: .leading, spacing: PQSpace.xs) {
                TextField("Recipe title", text: $model.draft.title, axis: .vertical)
                    .font(PQFont.title)
                    .foregroundStyle(PQColor.ink)
                    .focused($focus, equals: .title)
                    .submitLabel(.done)
                    .accessibilityLabel("Title, required")
                if model.issueIsVisible(.missingTitle) {
                    FieldMessage(text: DraftIssue.missingTitle.message)
                }
            }
            .editorRow()

            TextField("Short description (optional)", text: $model.draft.summary, axis: .vertical)
                .font(PQFont.body)
                .lineLimit(1...5)
                .editorRow()

            VStack(alignment: .leading, spacing: PQSpace.s) {
                Text("Status")
                    .pqLabelStyle()
                    .foregroundStyle(PQColor.inkMuted)
                FlowLayout {
                    ForEach(RecipeStatus.allCases) { status in
                        SelectableChip(
                            title: status.displayName,
                            sprite: status.sprite,
                            accent: status.accent,
                            isSelected: model.draft.status == status
                        ) {
                            model.draft.status = status
                        }
                    }
                }
            }
            .padding(.vertical, PQSpace.xs)
            .editorRow()

            Toggle(isOn: $model.draft.isFavorite) {
                HStack(spacing: PQSpace.s) {
                    PixelSprite(model.draft.isFavorite ? SpriteLibrary.star : SpriteLibrary.starEmpty, pixelSize: 2)
                    Text("Favorite")
                        .font(PQFont.body)
                        .foregroundStyle(PQColor.ink)
                }
            }
            .tint(PQColor.moss)
            .editorRow()
        } header: {
            EditorSectionHeader(title: "Basics", sprite: SpriteLibrary.cookbook)
        }
    }

    private var timingSection: some View {
        Section {
            minutesField("Prep time", text: $model.draft.prepMinutesText, issue: .invalidPrepTime)
            minutesField("Cook time", text: $model.draft.cookMinutesText, issue: .invalidCookTime)
            labeledRow {
                Text("Servings")
                    .font(PQFont.body)
                    .foregroundStyle(PQColor.ink)
            } field: {
                TextField("e.g. 4–6", text: $model.draft.servings)
                    .multilineTextAlignment(dynamicTypeSize.isAccessibilitySize ? .leading : .trailing)
                    .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? .infinity : 160)
                    .cozyField()
                    .accessibilityLabel("Servings")
            }
            .editorRow()
        } header: {
            EditorSectionHeader(title: "Time & Servings", sprite: SpriteLibrary.bread)
        }
    }

    /// Label and field side by side; stacked at accessibility text sizes so neither is crushed.
    @ViewBuilder
    private func labeledRow<Label: View, Field: View>(@ViewBuilder _ label: () -> Label, @ViewBuilder field: () -> Field) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: PQSpace.xs) { label(); field() }
        } else {
            HStack { label(); Spacer(); field() }
        }
    }

    private func minutesField(_ label: String, text: Binding<String>, issue: DraftIssue) -> some View {
        VStack(alignment: .leading, spacing: PQSpace.xs) {
            labeledRow {
                Text(label)
                    .font(PQFont.body)
                    .foregroundStyle(PQColor.ink)
            } field: {
                HStack(spacing: PQSpace.xs) {
                    TextField("0", text: text)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? 160 : 80)
                        .cozyField()
                        .accessibilityLabel("\(label) in minutes")
                    Text("min")
                        .font(PQFont.body)
                        .foregroundStyle(PQColor.inkMuted)
                        .accessibilityHidden(true)
                }
            }
            if model.issueIsVisible(issue) {
                FieldMessage(text: issue.message)
            }
        }
        .editorRow()
    }

    private var ingredientSections: some View {
        let sectionCount = model.draft.sections.count
        return ForEach(Array(model.draft.sections.enumerated()), id: \.element.id) { sectionIndex, section in
            Section {
                if sectionCount > 1 || !section.title.isEmpty {
                    HStack {
                        TextField("Section name, e.g. For the dough", text: sectionTitleBinding(section.id))
                            .font(PQFont.bodyEmphasis)
                            .foregroundStyle(PQColor.ink)
                        if sectionCount > 1 {
                            Button(role: .destructive) {
                                model.draft.removeSection(section.id)
                            } label: {
                                Image(systemName: "minus.circle")
                                    .foregroundStyle(PQColor.berry)
                                    .frame(width: PQMetrics.minTouchTarget, height: PQMetrics.minTouchTarget)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Remove section \(section.title.isEmpty ? String(sectionIndex + 1) : section.title)")
                        }
                    }
                    .editorRow()
                    .moveDisabled(true)
                    .deleteDisabled(true)
                }

                ForEach(section.ingredients) { ingredient in
                    let position = section.ingredients.firstIndex(where: { $0.id == ingredient.id }) ?? 0
                    IngredientEditorRow(
                        ingredient: ingredientBinding(ingredient.id),
                        focus: $focus,
                        canMoveUp: position > 0,
                        canMoveDown: position < section.ingredients.count - 1,
                        otherSections: model.draft.sections.enumerated()
                            .filter { $0.element.id != section.id }
                            .map { (id: $0.element.id, title: $0.element.title.nilIfBlank ?? "Section \($0.offset + 1)") },
                        onSubmit: {
                            if let next = model.draft.addIngredient(toSection: section.id, after: ingredient.id) {
                                focus = .ingredientName(next)
                            }
                        },
                        onMove: { model.draft.moveIngredient(ingredient.id, by: $0) },
                        onMoveToSection: { model.draft.moveIngredient(ingredient.id, toSection: $0) },
                        onDelete: { model.draft.removeIngredient(ingredient.id) }
                    )
                    .editorRow()
                }
                .onMove { model.draft.moveIngredients(inSection: section.id, from: $0, to: $1) }
                .onDelete { model.draft.removeIngredients(inSection: section.id, at: $0) }

                Button {
                    if let id = model.draft.addIngredient(toSection: section.id) {
                        focus = .ingredientName(id)
                    }
                } label: {
                    Label("Add Ingredient", systemImage: "plus.circle.fill")
                        .font(PQFont.bodyEmphasis)
                        .foregroundStyle(PQColor.ink)
                }
                .editorRow()
                .moveDisabled(true)
                .deleteDisabled(true)

                if sectionIndex == sectionCount - 1 {
                    Button {
                        let id = model.draft.addSection()
                        focus = .ingredientName(id)
                    } label: {
                        Label("Add Section", systemImage: "rectangle.stack.badge.plus")
                            .font(PQFont.body)
                            .foregroundStyle(PQColor.inkMuted)
                    }
                    .editorRow()
                    .moveDisabled(true)
                    .deleteDisabled(true)
                }
            } header: {
                if sectionIndex == 0 {
                    EditorSectionHeader(title: "Ingredients", sprite: SpriteLibrary.carrot) { arrangeButton }
                }
            } footer: {
                if sectionIndex == sectionCount - 1 {
                    Text("Tip: press Next on the keyboard to add another ingredient. Leave quantity or unit blank when a recipe doesn't give one.")
                        .font(PQFont.footnote)
                        .foregroundStyle(PQColor.inkMuted)
                }
            }
        }
    }

    private var stepsSection: some View {
        Section {
            ForEach(Array(model.draft.steps.enumerated()), id: \.element.id) { index, step in
                StepEditorRow(
                    step: stepBinding(step.id),
                    number: index + 1,
                    focus: $focus,
                    canMoveUp: index > 0,
                    canMoveDown: index < model.draft.steps.count - 1,
                    onMove: { model.draft.moveStep(step.id, by: $0) },
                    onInsertBelow: { focus = .step(model.draft.addStep(after: step.id)) },
                    onDelete: { model.draft.removeStep(step.id) }
                )
                .editorRow()
            }
            .onMove { model.draft.moveSteps(from: $0, to: $1) }
            .onDelete { offsets in
                for id in offsets.map({ model.draft.steps[$0].id }) { model.draft.removeStep(id) }
            }

            Button {
                focus = .step(model.draft.addStep())
            } label: {
                Label("Add Step", systemImage: "plus.circle.fill")
                    .font(PQFont.bodyEmphasis)
                    .foregroundStyle(PQColor.ink)
            }
            .editorRow()
            .moveDisabled(true)
            .deleteDisabled(true)
        } header: {
            EditorSectionHeader(title: "Steps", sprite: SpriteLibrary.potSteamA) { arrangeButton }
        }
    }

    private var arrangeButton: some View {
        Button(editMode.isEditing ? "Done" : "Reorder") {
            focus = nil
            withAnimation(reduceMotion ? nil : .default) { editMode = editMode.isEditing ? .inactive : .active }
        }
        .font(PQFont.label)
        .foregroundStyle(PQColor.ink)
        .frame(minHeight: PQMetrics.minTouchTarget)
        .accessibilityHint(editMode.isEditing ? "Stops reordering" : "Shows handles to drag ingredients and steps into a new order")
    }

    private var shelvesSection: some View {
        Section {
            if collections.isEmpty {
                Text("No shelves yet. Create one below to group recipes your way.")
                    .font(PQFont.callout)
                    .foregroundStyle(PQColor.inkMuted)
                    .editorRow()
            } else {
                FlowLayout {
                    ForEach(collections) { shelf in
                        SelectableChip(
                            title: shelf.name,
                            sprite: SpriteLibrary.named(shelf.iconToken),
                            accent: PQAccent(token: shelf.colorToken),
                            isSelected: model.draft.collectionIDs.contains(shelf.id)
                        ) {
                            model.draft.toggleCollection(shelf.id)
                        }
                    }
                }
                .padding(.vertical, PQSpace.xs)
                .editorRow()
            }
            VStack(alignment: .leading, spacing: PQSpace.xs) {
                HStack(spacing: PQSpace.s) {
                    TextField("New shelf name", text: $newShelfName)
                        .focused($focus, equals: .newShelf)
                        .submitLabel(.done)
                        .onSubmit(createShelf)
                        .cozyField()
                    Button("Add", action: createShelf)
                        .font(PQFont.bodyEmphasis)
                        .foregroundStyle(PQColor.ink)
                        .frame(minWidth: PQMetrics.minTouchTarget, minHeight: PQMetrics.minTouchTarget)
                        .disabled(newShelfName.trimmed.isEmpty)
                }
                if let shelfError {
                    FieldMessage(text: shelfError)
                }
            }
            .editorRow()
        } header: {
            EditorSectionHeader(title: "Shelves", sprite: SpriteLibrary.jar)
        } footer: {
            Text("A recipe can sit on as many shelves as you like.")
                .font(PQFont.footnote)
                .foregroundStyle(PQColor.inkMuted)
        }
    }

    private var tagsSection: some View {
        Section {
            if !model.draft.tagNames.isEmpty {
                FlowLayout {
                    ForEach(model.draft.tagNames, id: \.self) { name in
                        EditableTagChip(name: name) { model.draft.removeTag(name) }
                    }
                }
                .padding(.vertical, PQSpace.xs)
                .editorRow()
            }
            HStack(spacing: PQSpace.s) {
                TextField("Add tags, separated by commas", text: $tagEntry)
                    .textInputAutocapitalization(.never)
                    .focused($focus, equals: .tagEntry)
                    .submitLabel(.done)
                    .onSubmit(addTags)
                    .cozyField()
                Button("Add", action: addTags)
                    .font(PQFont.bodyEmphasis)
                    .foregroundStyle(PQColor.ink)
                    .frame(minWidth: PQMetrics.minTouchTarget, minHeight: PQMetrics.minTouchTarget)
                    .disabled(tagEntry.trimmed.isEmpty)
            }
            .editorRow()
            let suggestions = tagSuggestions
            if !suggestions.isEmpty {
                VStack(alignment: .leading, spacing: PQSpace.s) {
                    Text("Your tags")
                        .pqLabelStyle()
                        .foregroundStyle(PQColor.inkMuted)
                    FlowLayout {
                        ForEach(suggestions, id: \.self) { name in
                            Button {
                                model.draft.addTags(from: name)
                            } label: {
                                Text("+ \(name)")
                                    .font(PQFont.caption)
                                    .foregroundStyle(PQColor.ink)
                                    .padding(.horizontal, PQSpace.s)
                                    .frame(minHeight: 36)
                                    .background(PixelPanelBackground(fill: PQColor.surface, border: PQColor.outline.opacity(0.35), showsShadow: false, showsHighlight: false))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Add tag \(name)")
                        }
                    }
                }
                .padding(.vertical, PQSpace.xs)
                .editorRow()
            }
        } header: {
            EditorSectionHeader(title: "Tags", sprite: SpriteLibrary.bookmark)
        }
    }

    private var sourceSection: some View {
        Section {
            VStack(alignment: .leading, spacing: PQSpace.xs) {
                TextField("Link, e.g. instagram.com/p/…", text: $model.draft.sourceURLText)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .cozyField()
                    .accessibilityLabel("Source link")
                if !model.draft.sourceURLText.trimmed.isEmpty, model.draft.sourceURL == nil {
                    FieldMessage(text: DraftIssue.invalidURL.message)
                }
            }
            .editorRow()
            TextField("Source name, e.g. Instagram or a blog", text: $model.draft.sourceName)
                .cozyField()
                .editorRow()
            TextField("Creator, e.g. @cozy.stovetop", text: $model.draft.creatorName)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .cozyField()
                .editorRow()
        } header: {
            EditorSectionHeader(title: "Source", sprite: SpriteLibrary.medal)
        } footer: {
            Text("Saved for credit and the Open Original button. Nothing is downloaded from the link.")
                .font(PQFont.footnote)
                .foregroundStyle(PQColor.inkMuted)
        }
    }

    private var notesSection: some View {
        Section {
            TextField("Swaps, tweaks, who loved it…", text: $model.draft.notes, axis: .vertical)
                .lineLimit(3...12)
                .font(PQFont.body)
                .editorRow()
        } header: {
            EditorSectionHeader(title: "Kitchen Notes", sprite: SpriteLibrary.sparkle)
        }
    }

    private var deleteSection: some View {
        Section {
            Button("Delete Recipe") { isConfirmingDelete = true }
                .buttonStyle(ChunkyButtonStyle(variant: .danger))
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
        }
    }

    // MARK: - Bindings by ID (safe while rows are added, removed and moved)

    private func sectionTitleBinding(_ id: UUID) -> Binding<String> {
        Binding(
            get: { model.draft.sections.first { $0.id == id }?.title ?? "" },
            set: { value in
                if let s = model.draft.sections.firstIndex(where: { $0.id == id }) {
                    model.draft.sections[s].title = value
                }
            }
        )
    }

    private func ingredientBinding(_ id: UUID) -> Binding<IngredientDraft> {
        Binding(
            get: {
                guard let (s, i) = model.draft.location(ofIngredient: id) else { return IngredientDraft(id: id) }
                return model.draft.sections[s].ingredients[i]
            },
            set: { value in
                if let (s, i) = model.draft.location(ofIngredient: id) {
                    model.draft.sections[s].ingredients[i] = value
                }
            }
        )
    }

    private func stepBinding(_ id: UUID) -> Binding<StepDraft> {
        Binding(
            get: { model.draft.steps.first { $0.id == id } ?? StepDraft(id: id) },
            set: { value in
                if let i = model.draft.steps.firstIndex(where: { $0.id == id }) {
                    model.draft.steps[i] = value
                }
            }
        )
    }

    // MARK: - Actions

    private var tagSuggestions: [String] {
        let chosen = Set(model.draft.tagNames.map(Tag.normalize))
        let query = Tag.normalize(tagEntry)
        return knownTags
            .filter { !chosen.contains($0.normalizedName) }
            .filter { query.isEmpty || $0.normalizedName.hasPrefix(query) }
            .prefix(10)
            .map(\.name)
    }

    private func addTags() {
        model.draft.addTags(from: tagEntry)
        tagEntry = ""
    }

    private func createShelf() {
        let name = newShelfName.trimmed
        guard !name.isEmpty else { return }
        let accents = PQAccent.allCases
        let icons = SpriteLibrary.shelfIcons
        do {
            let shelf = try makeRepository(modelContext).createCollection(
                named: name,
                colorToken: accents[collections.count % accents.count].rawValue,
                iconToken: icons[collections.count % icons.count].name
            )
            model.draft.toggleCollection(shelf.id)
            newShelfName = ""
            shelfError = nil
        } catch {
            shelfError = error.friendlyMessage
        }
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        isLoadingPhoto = true
        photoError = nil
        // A newer pick replaces an older one that is still loading.
        photoTask?.cancel()
        photoTask = Task {
            defer { if !Task.isCancelled { isLoadingPhoto = false } }
            do {
                guard let raw = try await item.loadTransferable(type: Data.self) else {
                    photoError = "That photo couldn't be opened. Try another one."
                    return
                }
                let resized = await Task.detached(priority: .userInitiated) {
                    ImageDownsampler.jpegData(from: raw)
                }.value
                guard !Task.isCancelled else { return }
                guard let resized else {
                    photoError = "That file isn't a photo Pantry Quest can use."
                    return
                }
                model.draft.imageData = resized
            } catch {
                photoError = "That photo couldn't be loaded. If it's in iCloud, check your connection and try again."
            }
        }
    }

    private func save(ignoringDuplicate: Bool) {
        model.showsValidation = true
        guard model.issues.isEmpty else {
            if model.issues.contains(.missingTitle) { focus = .title }
            return
        }
        let repository = makeRepository(modelContext)

        if !ignoringDuplicate,
           let url = model.draft.sourceURL,
           URLNormalizer.normalizedKey(for: url) != model.original.sourceURL.flatMap(URLNormalizer.normalizedKey(for:)),
           let match = try? repository.recipe(matchingSourceURL: url),
           match.id != model.draft.recipeID {
            duplicateTitle = match.title
            return
        }

        do {
            let saved = try repository.save(model.draft)
            model.clearStoredDraft()
            onSaved(saved)
            dismiss()
        } catch {
            errorMessage = error.friendlyMessage
        }
    }
}

#if DEBUG
#Preview("New recipe") {
    Text("Cookbook")
        .sheet(isPresented: .constant(true)) {
            RecipeEditorSheet(recipe: nil)
        }
        .modelContainer(PreviewContainer.shared)
}

#Preview("Edit multi-section") {
    RecipeEditorSheet(recipe: PreviewContainer.recipe(titled: "Grandma-Style Apple Hand Pies"))
        .modelContainer(PreviewContainer.shared)
}
#endif

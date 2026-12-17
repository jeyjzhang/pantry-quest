import SwiftData
import SwiftUI

/// All shelves: create, edit, delete (recipes are kept) and reorder.
struct ShelvesView: View {
    @Query(RecipeQueries.collections) private var shelves: [RecipeCollection]

    @Environment(\.modelContext) private var modelContext
    @Environment(\.recipeRepositoryFactory) private var makeRepository
    @State private var editing: ShelfEditorRoute?
    @State private var pendingDelete: RecipeCollection?
    @State private var errorMessage: String?

    var body: some View {
        Group {
            if shelves.isEmpty {
                ScrollView {
                    EmptyStateView(
                        title: "The shelves are bare",
                        message: "Shelves group recipes your way, like “Weeknight Dinners” or “Bake Sale”. A recipe can sit on more than one, and removing a shelf never deletes its recipes.",
                        actionTitle: "Make a Shelf",
                        action: { editing = .new }
                    ) {
                        PixelSprite(SpriteLibrary.jar, pixelSize: 5)
                    }
                    .padding(PQSpace.l)
                    .pixelPanel()
                    .padding(PQSpace.l)
                }
            } else {
                List {
                    Section {
                        ForEach(shelves) { shelf in
                            NavigationLink(value: shelf) {
                                ShelfRow(shelf: shelf)
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .swipeActions(edge: .trailing) {
                                Button("Delete", role: .destructive) { pendingDelete = shelf }
                                    .tint(PQColor.berry)
                                Button("Edit") { editing = .existing(shelf) }
                                    .tint(PQColor.cocoa)
                            }
                            .contextMenu {
                                Button("Edit Shelf", systemImage: "pencil") { editing = .existing(shelf) }
                                Button("Delete Shelf", systemImage: "trash", role: .destructive) { pendingDelete = shelf }
                            }
                        }
                        .onMove(perform: move)

                        // A row, not a section footer: plain-list footers draw an opaque background.
                        Text("Swipe a shelf to edit or delete it. Tap Edit to drag shelves into a new order. Deleting a shelf keeps its recipes.")
                            .font(PQFont.footnote)
                            .foregroundStyle(PQColor.inkMuted)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .padding(.top, PQSpace.s)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .background(PaperBackground())
        .navigationTitle("Shelves")
        .toolbar {
            if !shelves.isEmpty {
                ToolbarItem(placement: .topBarLeading) { EditButton() }
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editing = .new
                } label: {
                    Label("New Shelf", systemImage: "plus")
                }
            }
        }
        .sheet(item: $editing) { route in
            ShelfEditorSheet(route: route, shelfCount: shelves.count)
        }
        .confirmationDialog(
            pendingDelete.map { "Delete the “\($0.name)” shelf?" } ?? "",
            isPresented: Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } }),
            titleVisibility: .visible,
            presenting: pendingDelete
        ) { shelf in
            Button("Delete Shelf", role: .destructive) { delete(shelf) }
        } message: { shelf in
            Text(ShelfCopy.deleteMessage(for: shelf))
        }
        .alert(
            "Something went wrong",
            isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private func move(from source: IndexSet, to destination: Int) {
        var ordered = shelves
        ordered.move(fromOffsets: source, toOffset: destination)
        do {
            try makeRepository(modelContext).reorderCollections(ordered)
        } catch {
            errorMessage = "Couldn't save the new order. \(error.friendlyMessage)"
        }
    }

    private func delete(_ shelf: RecipeCollection) {
        do {
            try makeRepository(modelContext).delete(shelf)
        } catch {
            errorMessage = "Couldn't delete the shelf. \(error.friendlyMessage)"
        }
    }
}

enum ShelfCopy {
    static func deleteMessage(for shelf: RecipeCollection) -> String {
        switch shelf.recipeCount {
        case 0: "The shelf is empty. No recipes are affected."
        case 1: "Its 1 recipe stays in your cookbook. Only the shelf is removed."
        default: "Its \(shelf.recipeCount) recipes stay in your cookbook. Only the shelf is removed."
        }
    }
}

private struct ShelfRow: View {
    let shelf: RecipeCollection

    @ScaledMetric(relativeTo: .body) private var slotSize: CGFloat = 52

    var body: some View {
        HStack(spacing: PQSpace.m) {
            InventorySlot(accent: PQAccent(token: shelf.colorToken)) {
                PixelSprite(SpriteLibrary.named(shelf.iconToken), pixelSize: 2.5)
            }
            .frame(width: slotSize)
            VStack(alignment: .leading, spacing: PQSpace.xxs) {
                Text(shelf.name)
                    .font(PQFont.bodyEmphasis)
                    .foregroundStyle(PQColor.ink)
                Text(shelf.recipeCount == 1 ? "1 recipe" : "\(shelf.recipeCount) recipes")
                    .font(PQFont.footnote)
                    .foregroundStyle(PQColor.inkMuted)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, PQSpace.xs)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(shelf.name) shelf")
        .accessibilityValue(shelf.recipeCount == 1 ? "1 recipe" : "\(shelf.recipeCount) recipes")
    }
}

// MARK: - Editor

enum ShelfEditorRoute: Identifiable {
    case new
    case existing(RecipeCollection)

    var id: String {
        switch self {
        case .new: "new"
        case .existing(let shelf): shelf.id.uuidString
        }
    }
}

/// Name, color and icon for a new or existing shelf.
struct ShelfEditorSheet: View {
    /// "starEmpty" -> "star empty", so VoiceOver doesn't read sprite ids.
    static func spokenName(_ name: String) -> String {
        name.reduce(into: "") { text, ch in
            if ch.isUppercase || (ch.isNumber && !(text.last?.isNumber ?? true)) { text += " " }
            text += String(ch).lowercased()
        }
    }

    let route: ShelfEditorRoute
    var shelfCount = 0

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.recipeRepositoryFactory) private var makeRepository
    @State private var name = ""
    @State private var accent: PQAccent = .moss
    @State private var icon = SpriteLibrary.potSteamA.name
    @State private var errorMessage: String?
    @FocusState private var nameFocused: Bool

    private var isNew: Bool {
        if case .new = route { true } else { false }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PQSpace.xl) {
                    HStack {
                        Spacer()
                        InventorySlot(accent: accent) {
                            PixelSprite(SpriteLibrary.named(icon), pixelSize: 4)
                        }
                        .frame(width: 96)
                        .accessibilityHidden(true)
                        Spacer()
                    }

                    VStack(alignment: .leading, spacing: PQSpace.s) {
                        Text("Name")
                            .pqLabelStyle()
                            .foregroundStyle(PQColor.inkMuted)
                        TextField("e.g. Weeknight Dinners", text: $name)
                            .font(PQFont.body)
                            .submitLabel(.done)
                            .focused($nameFocused)
                            .onSubmit(save)
                            .cozyField()
                        if let errorMessage {
                            FieldMessage(text: errorMessage)
                        }
                    }

                    VStack(alignment: .leading, spacing: PQSpace.s) {
                        Text("Color")
                            .pqLabelStyle()
                            .foregroundStyle(PQColor.inkMuted)
                        HStack(spacing: PQSpace.m) {
                            ForEach(PQAccent.allCases) { option in
                                Button {
                                    accent = option
                                } label: {
                                    PixelCornerShape()
                                        .fill(option.fill)
                                        .frame(width: 40, height: 40)
                                        .padding(PQMetrics.borderWidth)
                                        .background(PixelCornerShape().fill(accent == option ? PQColor.outline : .clear))
                                        .frame(minWidth: PQMetrics.minTouchTarget, minHeight: PQMetrics.minTouchTarget)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(option.rawValue.capitalized + " color")
                                .accessibilityAddTraits(accent == option ? .isSelected : [])
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: PQSpace.s) {
                        Text("Icon")
                            .pqLabelStyle()
                            .foregroundStyle(PQColor.inkMuted)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 60), spacing: PQSpace.m)], spacing: PQSpace.m) {
                            ForEach(SpriteLibrary.shelfIcons, id: \.name) { sprite in
                                Button {
                                    icon = sprite.name
                                } label: {
                                    InventorySlot(accent: accent, isSelected: icon == sprite.name) {
                                        PixelSprite(sprite, pixelSize: 2.5)
                                    }
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(Self.spokenName(sprite.name))
                                .accessibilityAddTraits(icon == sprite.name ? .isSelected : [])
                            }
                        }
                    }
                }
                .padding(PQSpace.l)
            }
            .background(PaperBackground())
            .navigationTitle(isNew ? "New Shelf" : "Edit Shelf")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .fontWeight(.semibold)
                        .disabled(name.trimmed.isEmpty)
                }
            }
            .onAppear(perform: load)
            .task {
                // Focusing during the sheet's slide-in is ignored, so wait for it to settle.
                guard isNew else { return }
                try? await Task.sleep(for: .milliseconds(500))
                nameFocused = true
            }
            .onChange(of: name) { errorMessage = nil }
        }
        .presentationDetents([.large])
    }

    private func load() {
        switch route {
        case .new:
            let accents = PQAccent.allCases
            let icons = SpriteLibrary.shelfIcons
            accent = accents[shelfCount % accents.count]
            icon = icons[shelfCount % icons.count].name
        case .existing(let shelf):
            name = shelf.name
            accent = PQAccent(token: shelf.colorToken)
            icon = shelf.iconToken
        }
    }

    private func save() {
        let repository = makeRepository(modelContext)
        do {
            switch route {
            case .new:
                try repository.createCollection(named: name, colorToken: accent.rawValue, iconToken: icon)
            case .existing(let shelf):
                try repository.update(shelf, name: name, colorToken: accent.rawValue, iconToken: icon)
            }
            dismiss()
        } catch {
            errorMessage = error.friendlyMessage
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack { ShelvesView() }
        .modelContainer(PreviewContainer.shared)
}
#endif

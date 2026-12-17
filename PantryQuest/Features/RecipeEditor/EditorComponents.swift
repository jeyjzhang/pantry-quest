import SwiftUI

/// Field focus targets in the editor.
enum EditorField: Hashable {
    case title
    case ingredientName(UUID)
    case step(UUID)
    case tagEntry
    case newShelf
}

extension View {
    /// Soft inset well behind a text field.
    func cozyField() -> some View {
        self
            .font(PQFont.body)
            .foregroundStyle(PQColor.ink)
            .padding(.horizontal, PQSpace.s)
            .padding(.vertical, PQSpace.s - 1)
            .background(PixelCornerShape(step: 2).fill(PQColor.surfaceSunken))
    }

    /// Standard row styling for editor list rows.
    func editorRow() -> some View {
        self
            .listRowBackground(PQColor.surface)
            .listRowSeparatorTint(PQColor.outline.opacity(0.15))
    }
}

/// Section header for the editor: small sprite + rounded heading, optional trailing control.
struct EditorSectionHeader<Trailing: View>: View {
    let title: String
    var sprite: SpriteArt?
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: PQSpace.s) {
            if let sprite { PixelSprite(sprite, pixelSize: 1.5) }
            Text(title)
                .pqHeadingStyle()
                .foregroundStyle(PQColor.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: PQSpace.s)
            trailing()
        }
        .textCase(nil)
        .padding(.bottom, PQSpace.xxs)
    }
}

extension EditorSectionHeader where Trailing == EmptyView {
    init(title: String, sprite: SpriteArt? = nil) {
        self.init(title: title, sprite: sprite, trailing: { EmptyView() })
    }
}

/// Inline validation message (icon + text, never color alone).
struct FieldMessage: View {
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: PQSpace.xs) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(PQColor.berry)
                .accessibilityHidden(true)
            Text(text)
                .font(PQFont.footnote)
                .foregroundStyle(PQColor.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Error: \(text)")
    }
}

/// Selectable chip used for status and shelves.
struct SelectableChip: View {
    let title: String
    var sprite: SpriteArt?
    var accent: PQAccent = .moss
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: PQSpace.xs) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.bold))
                        .accessibilityHidden(true)
                } else if let sprite {
                    PixelSprite(sprite, pixelSize: 1.5)
                }
                Text(title)
                    .pqLabelStyle()
            }
            .foregroundStyle(PQColor.ink)
            .padding(.horizontal, PQSpace.m)
            .frame(minHeight: PQMetrics.minTouchTarget)
            .background(
                ZStack {
                    PixelPanelBackground(
                        fill: PQColor.surface,
                        border: isSelected ? PQColor.outline : PQColor.outline.opacity(0.35),
                        showsShadow: false,
                        showsHighlight: false
                    )
                    if isSelected {
                        PixelCornerShape().fill(accent.wash).padding(PQMetrics.borderWidth)
                    }
                }
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

/// Removable tag chip.
struct EditableTagChip: View {
    let name: String
    let onRemove: () -> Void

    var body: some View {
        Button(action: onRemove) {
            HStack(spacing: PQSpace.xs) {
                Text("#\(name)")
                    .font(PQFont.caption)
                Image(systemName: "xmark")
                    .font(.caption2.weight(.bold))
                    .accessibilityHidden(true)
            }
            .foregroundStyle(PQColor.ink)
            .padding(.horizontal, PQSpace.s)
            .frame(minHeight: PQMetrics.minTouchTarget)
            .background(PixelPanelBackground(fill: PQColor.surfaceSunken, showsShadow: false, showsHighlight: false))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Tag \(name)")
        .accessibilityHint("Removes this tag")
    }
}

/// Banner offering to resume an autosaved draft.
struct ResumeDraftBanner: View {
    enum Kind: Equatable {
        /// Earlier unsaved edits to the recipe being edited.
        case sameRecipe
        /// A different unfinished new recipe, found while reviewing an import.
        case otherUnfinishedRecipe(title: String)
    }

    let savedAt: Date
    var kind: Kind = .sameRecipe
    let onResume: () -> Void
    let onDiscard: () -> Void

    private var heading: String {
        switch kind {
        case .sameRecipe: "You have unsaved changes"
        case .otherUnfinishedRecipe(let title):
            title.trimmed.isEmpty ? "You have another unfinished recipe" : "You have an unfinished recipe: “\(title.trimmed)”"
        }
    }

    private var detail: String {
        switch kind {
        case .sameRecipe: "Autosaved \(savedAt.formatted(.relative(presentation: .named)))."
        case .otherUnfinishedRecipe:
            "Autosaved \(savedAt.formatted(.relative(presentation: .named))). Only one unfinished new recipe is kept, so choose which to keep before this one is autosaved."
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: PQSpace.m) {
            HStack(alignment: .top, spacing: PQSpace.s) {
                PixelSprite(SpriteLibrary.cookbook, pixelSize: 2)
                VStack(alignment: .leading, spacing: PQSpace.xxs) {
                    Text(heading)
                        .pqHeadingStyle()
                        .foregroundStyle(PQColor.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(detail)
                        .font(PQFont.footnote)
                        .foregroundStyle(PQColor.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            HStack(spacing: PQSpace.m) {
                Button(kind == .sameRecipe ? "Resume" : "Open That One", action: onResume)
                    .buttonStyle(ChunkyButtonStyle(variant: kind == .sameRecipe ? .primary : .secondary))
                Button(kind == .sameRecipe ? "Start Over" : "Discard It", action: onDiscard)
                    .buttonStyle(ChunkyButtonStyle(variant: .secondary))
            }
        }
        .accessibilityElement(children: .contain)
    }
}

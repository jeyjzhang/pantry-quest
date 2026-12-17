import SwiftUI

/// Top-of-editor summary after sorting pasted text: what was found, and what still needs a look.
struct ImportReviewBanner: View {
    let report: ImportReport
    /// Live count from the draft, so it drops as rows are confirmed or fixed.
    let remainingUncertain: Int
    let hasTitle: Bool
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: PQSpace.m) {
            HStack(alignment: .top, spacing: PQSpace.s) {
                PixelSprite(SpriteLibrary.sparkle, pixelSize: 2)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: PQSpace.xxs) {
                    Text(heading)
                        .pqHeadingStyle()
                        .foregroundStyle(PQColor.ink)
                    Text(foundLine)
                        .font(PQFont.callout)
                        .foregroundStyle(PQColor.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(PQColor.inkMuted)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.top, -PQSpace.m)
                .padding(.trailing, -PQSpace.m)
                .accessibilityLabel("Hide import summary")
            }

            VStack(alignment: .leading, spacing: PQSpace.s) {
                ForEach(checklist, id: \.self) { item in
                    HStack(alignment: .firstTextBaseline, spacing: PQSpace.s) {
                        Text("•")
                            .font(PQFont.footnote.weight(.bold))
                            .foregroundStyle(PQColor.inkMuted)
                            .accessibilityHidden(true)
                        Text(item)
                            .font(PQFont.footnote)
                            .foregroundStyle(PQColor.inkMuted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding(.vertical, PQSpace.xs)
        .accessibilityElement(children: .contain)
    }

    private var heading: String {
        switch report.origin {
        case .pastedText: report.foundNothing ? "Kept your text" : "Sorted from your text"
        case .webPage(let host): report.foundNothing ? "Saved the link to \(host)" : "Read from \(host)"
        }
    }

    private var foundLine: String {
        if report.foundNothing {
            switch report.origin {
            case .pastedText: return "We couldn't find ingredients or steps, so fill them in below."
            case .webPage:
                return "The page didn't share its ingredients or steps in a form we can read. Fill them in below, or cancel and paste the recipe text."
            }
        }
        var parts: [String] = []
        if report.ingredientCount > 0 {
            let ingredients = report.ingredientCount == 1 ? "1 ingredient" : "\(report.ingredientCount) ingredients"
            parts.append(report.sectionCount > 1 ? "\(ingredients) in \(report.sectionCount) sections" : ingredients)
        }
        if report.stepCount > 0 {
            parts.append(report.stepCount == 1 ? "1 step" : "\(report.stepCount) steps")
        }
        parts.append(contentsOf: report.extras)
        return "Found " + ListFormatter.localizedString(byJoining: parts) + "."
    }

    private var checklist: [String] {
        var items: [String] = []
        if remainingUncertain > 0 {
            let rows = remainingUncertain == 1 ? "1 line is" : "\(remainingUncertain) lines are"
            items.append("\(rows) marked Double-check. Fix them or tap “Looks right”.")
        } else if report.uncertainCount > 0 {
            items.append("Every guessed line has been checked.")
        }
        if report.origin == .pastedText, !report.foundHeadings, !report.foundNothing {
            items.append("Your text had no “Ingredients” or “Method” headings, so lines were sorted by how they look.")
        }
        if !hasTitle {
            items.append("Add a title. We didn't want to guess one.")
        } else if report.foundTitle {
            items.append(report.origin == .pastedText
                ? "The title is the first line of your text. Change it if you like."
                : "The title comes from the page. Change it if you like.")
        }
        items.append(report.origin == .pastedText
            ? "Nothing is saved until you tap Save. Your original text is kept with the recipe."
            : "Nothing is saved until you tap Save. The link is kept so you can open the original.")
        return items
    }
}

#Preview {
    List {
        ImportReviewBanner(
            report: ImportReport(parsed: ParsedRecipe(
                title: "Garlic Noodles",
                sections: [.init(ingredients: [.init(name: "noodles"), .init(name: "garlic", isUncertain: true)])],
                steps: [.init(text: "Boil noodles.")],
                tags: ["noodles"],
                servings: "2"
            )),
            remainingUncertain: 1,
            hasTitle: true,
            onDismiss: {}
        )
    }
}

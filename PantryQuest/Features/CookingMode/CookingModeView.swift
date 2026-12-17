import SwiftData
import SwiftUI

/// Full-screen, one-step-at-a-time cooking. Exit is always visible, the screen
/// stays awake, and the step and ingredient checks are saved on every change.
struct CookingModeView: View {
    let recipe: Recipe
    let session: CookingSession

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.recipeRepositoryFactory) private var makeRepository
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var steps: [InstructionStep]
    @State private var stepIndex: Int
    @State private var checkedIDs: Set<UUID>
    @State private var showsIngredients = false
    @State private var isFinishing = false
    @State private var errorMessage: String?
    @State private var warnedAboutSaving = false
    @State private var confirmsLeavingUnsaved = false

    init(recipe: Recipe, session: CookingSession) {
        self.recipe = recipe
        self.session = session
        let steps = recipe.orderedSteps
        _steps = State(initialValue: steps)
        _stepIndex = State(initialValue: min(max(session.currentStepIndex, 0), max(steps.count - 1, 0)))
        _checkedIDs = State(initialValue: session.checkedIngredientIDs)
    }

    private var isLastStep: Bool { stepIndex >= steps.count - 1 }
    private var ingredientCount: Int { recipe.ingredientCount }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            if steps.isEmpty {
                noSteps
            } else if isFinishing {
                FinishCookingPanel(
                    recipe: recipe,
                    markAsCooked: { finish(markAsCooked: true) },
                    finishWithoutMarking: { finish(markAsCooked: false) },
                    backToSteps: { move { isFinishing = false } }
                )
            } else {
                stepPager
                bottomBar
            }
        }
        .background(PaperBackground().ignoresSafeArea())
        .keepsScreenAwake()
        .onChange(of: stepIndex) { saveProgress() }
        .onChange(of: checkedIDs) { saveProgress() }
        .sheet(isPresented: $showsIngredients) {
            CookingIngredientsDrawer(sections: recipe.orderedSections, checkedIDs: $checkedIDs)
        }
        .confirmationDialog(
            "Your place couldn't be saved",
            isPresented: $confirmsLeavingUnsaved,
            titleVisibility: .visible
        ) {
            Button("Leave Anyway", role: .destructive) { dismiss() }
            Button("Keep Cooking", role: .cancel) {}
        } message: {
            Text("If you leave now, you'll start from step 1 next time.")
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

    // MARK: Pieces

    private var topBar: some View {
        // At accessibility sizes the title gets its own row so it isn't squeezed to a sliver.
        let largeText = dynamicTypeSize.isAccessibilitySize
        return VStack(spacing: PQSpace.m) {
            if largeText { title }
            HStack(spacing: PQSpace.m) {
                Button {
                    if saveProgress(warn: false) { dismiss() } else { confirmsLeavingUnsaved = true }
                } label: {
                    Text("Exit")
                        .padding(.horizontal, PQSpace.s)
                }
                .buttonStyle(ChunkyButtonStyle(variant: .secondary, fullWidth: false))
                .accessibilityHint("Leaves cooking mode. Your place is saved.")

                if largeText { Spacer(minLength: 0) } else { title }

                Button {
                    showsIngredients = true
                } label: {
                    HStack(spacing: PQSpace.xs) {
                        PixelSprite(SpriteLibrary.carrot, pixelSize: 1.5)
                            .accessibilityHidden(true)
                        if ingredientCount > 0 {
                            Text("\(checkedIDs.count)/\(ingredientCount)")
                                .monospacedDigit()
                        }
                    }
                }
                .buttonStyle(ChunkyButtonStyle(variant: .secondary, fullWidth: false))
                .accessibilityLabel("Ingredients")
                .accessibilityValue(ingredientCount > 0 ? "\(checkedIDs.count) of \(ingredientCount) checked" : "None listed")
            }

            if !steps.isEmpty {
                StepProgressBar(current: isFinishing ? steps.count : stepIndex + 1, total: steps.count)
            }
        }
        .padding(.horizontal, PQSpace.l)
        .padding(.top, PQSpace.s)
        .padding(.bottom, PQSpace.m)
    }

    private var title: some View {
        Text(recipe.title)
            .font(PQFont.heading)
            .foregroundStyle(PQColor.ink)
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
            .minimumScaleFactor(dynamicTypeSize.isAccessibilitySize ? 1 : 0.8)
            .frame(maxWidth: .infinity)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: dynamicTypeSize.isAccessibilitySize)
            .accessibilityAddTraits(.isHeader)
    }

    private var stepPager: some View {
        TabView(selection: $stepIndex) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                ScrollView {
                    StepCard(number: index + 1, total: steps.count, step: step, onNext: goNext, onBack: goBack)
                        .padding(.horizontal, PQSpace.l)
                        .padding(.vertical, PQSpace.s)
                }
                .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
    }

    private var bottomBar: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: PQSpace.m))
            : AnyLayout(HStackLayout(spacing: PQSpace.m))
        return layout {
            Button("Previous", action: goBack)
                .buttonStyle(ChunkyButtonStyle(variant: .secondary))
                .disabled(stepIndex == 0)
                .accessibilityHint(stepIndex == 0 ? "" : "Goes to step \(stepIndex)")
            Button(isLastStep ? "Finish" : "Next", action: goNext)
                .buttonStyle(ChunkyButtonStyle(variant: isLastStep ? .positive : .primary))
                .accessibilityHint(isLastStep ? "Ends cooking" : "Goes to step \(stepIndex + 2)")
        }
        .padding(.horizontal, PQSpace.l)
        .padding(.top, PQSpace.m)
        .padding(.bottom, PQSpace.l)
    }

    private var noSteps: some View {
        VStack(spacing: PQSpace.l) {
            Spacer()
            EmptyStateView(
                title: "No steps yet",
                message: "Add steps in the editor to cook along one at a time.",
                actionTitle: "Back to Recipe",
                action: { dismiss() },
                art: { PixelSprite(SpriteLibrary.potSteamA, pixelSize: 5) }
            )
            Spacer()
        }
        .padding(PQSpace.l)
    }

    // MARK: Actions

    private func goNext() {
        if isLastStep {
            move { isFinishing = true }
        } else {
            move { stepIndex += 1 }
        }
    }

    private func goBack() {
        guard stepIndex > 0 else { return }
        move { stepIndex -= 1 }
    }

    private func move(_ change: () -> Void) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: PQMotion.quick), change)
        // Paging doesn't move VoiceOver focus, so read the new step out.
        let spoken = steps.isEmpty ? "" : isFinishing
            ? "All steps done"
            : "Step \(stepIndex + 1) of \(steps.count). \(steps[stepIndex].text)"
        if !spoken.isEmpty { AccessibilityNotification.Announcement(spoken).post() }
    }

    /// Saves the step and checkmarks. Warns once per session if saving keeps failing,
    /// instead of an alert on every tap.
    @discardableResult
    private func saveProgress(warn: Bool = true) -> Bool {
        do {
            try makeRepository(modelContext).saveCookingProgress(session, stepIndex: stepIndex, checkedIngredientIDs: checkedIDs)
            return true
        } catch {
            if warn, !warnedAboutSaving {
                warnedAboutSaving = true
                errorMessage = "Couldn't save your place. You can keep cooking; it just won't be remembered. \(error.friendlyMessage)"
            }
            return false
        }
    }

    private func finish(markAsCooked: Bool) {
        do {
            try makeRepository(modelContext).finishCooking(session, markAsCooked: markAsCooked)
            dismiss()
        } catch {
            errorMessage = "Couldn't finish cooking. \(error.friendlyMessage)"
        }
    }
}

/// One step, large enough to read from across the counter.
private struct StepCard: View {
    let number: Int
    let total: Int
    let step: InstructionStep
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    @ScaledMetric(relativeTo: .title) private var badgeSize: CGFloat = 44

    var body: some View {
        VStack(alignment: .leading, spacing: PQSpace.l) {
            Text("\(number)")
                .font(PQFont.display)
                .monospacedDigit()
                .foregroundStyle(PQColor.onAccent)
                .minimumScaleFactor(0.5)
                .frame(width: badgeSize, height: badgeSize)
                .background(PixelPanelBackground(fill: PQColor.moss, showsShadow: false, showsHighlight: true))
            Text(step.text)
                .font(.system(.title2, design: .rounded, weight: .medium))
                .lineSpacing(4)
                .foregroundStyle(PQColor.ink)
                .fixedSize(horizontal: false, vertical: true)
            if step.isUncertain {
                UncertainBadge()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(PQSpace.xl)
        .pixelPanel()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(number) of \(total). \(step.text)" + (step.isUncertain ? ". Imported automatically, please double-check" : ""))
        .accessibilityHint("Swipe up or down for the next or previous step.")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onNext()
            case .decrement: onBack()
            @unknown default: break
            }
        }
        .accessibilityAction(named: "Next step", onNext)
        .accessibilityAction(named: "Previous step", onBack)
    }
}

/// A row of pixel blocks, one per step.
private struct StepProgressBar: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: PQSpace.s) {
            Text("Step \(min(current, total)) of \(total)")
                .font(PQFont.label)
                .monospacedDigit()
                .foregroundStyle(PQColor.inkMuted)
                .fixedSize()
            GeometryReader { proxy in
                let gap: CGFloat = total > 24 ? 1 : 3
                let width = max((proxy.size.width - gap * CGFloat(total - 1)) / CGFloat(max(total, 1)), 1)
                HStack(spacing: gap) {
                    ForEach(0..<total, id: \.self) { index in
                        Rectangle()
                            .fill(index < current ? PQColor.progressFill : PQColor.slotFill)
                            .frame(width: width)
                    }
                }
            }
            .frame(height: 10)
            .padding(2)
            .overlay(Rectangle().strokeBorder(PQColor.outline, lineWidth: 2))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(min(current, total)) of \(total)")
    }
}

/// Shown after the last step.
private struct FinishCookingPanel: View {
    let recipe: Recipe
    let markAsCooked: () -> Void
    let finishWithoutMarking: () -> Void
    let backToSteps: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: PQSpace.l) {
                SimmeringPot(pixelSize: 6)
                    .accessibilityHidden(true)
                Text("All steps done!")
                    .pqHeadingStyle(PQFont.title)
                    .foregroundStyle(PQColor.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(recipe.lastCookedAt == nil
                    ? "Enjoy it. Mark it as cooked to remember when you made it."
                    : "Enjoy it. Marking it as cooked updates the last time you made it.")
                    .font(PQFont.body)
                    .foregroundStyle(PQColor.inkMuted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: PQSpace.m) {
                    Button(action: markAsCooked) {
                        HStack(spacing: PQSpace.s) {
                            PixelSprite(SpriteLibrary.check, pixelSize: 2)
                                .accessibilityHidden(true)
                            Text("Mark as Cooked")
                        }
                    }
                    .buttonStyle(ChunkyButtonStyle(variant: .positive))
                    Button("Finish Without Marking", action: finishWithoutMarking)
                        .buttonStyle(ChunkyButtonStyle(variant: .secondary))
                    Button("Back to Steps", action: backToSteps)
                        .font(PQFont.button)
                        .foregroundStyle(PQColor.ink)
                        .frame(minHeight: PQMetrics.minTouchTarget)
                }
                .padding(.top, PQSpace.s)
            }
            .padding(PQSpace.xl)
            .pixelPanel()
            .padding(PQSpace.l)
        }
    }
}

/// Ingredients with checkmarks that are saved with the cooking session.
private struct CookingIngredientsDrawer: View {
    let sections: [IngredientSection]
    @Binding var checkedIDs: Set<UUID>

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                IngredientChecklistView(sections: sections, checkedIDs: $checkedIDs)
                    .padding(PQSpace.l)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(PaperBackground())
            .navigationTitle("Ingredients")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if !checkedIDs.isEmpty {
                        Button("Clear") { checkedIDs.removeAll() }
                            .accessibilityLabel("Clear ingredient checkmarks")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Screen awake

private struct KeepsScreenAwake: ViewModifier {
    @Environment(\.scenePhase) private var scenePhase
    @State private var previousValue: Bool?

    func body(content: Content) -> some View {
        content
            .onAppear { enable() }
            .onDisappear { restore() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { enable() } else { restore() }
            }
    }

    private func enable() {
        if previousValue == nil { previousValue = UIApplication.shared.isIdleTimerDisabled }
        UIApplication.shared.isIdleTimerDisabled = true
    }

    private func restore() {
        guard let previousValue else { return }
        UIApplication.shared.isIdleTimerDisabled = previousValue
        self.previousValue = nil
    }
}

extension View {
    /// Keeps the screen from dimming while shown and the app is active; restores the previous setting otherwise.
    func keepsScreenAwake() -> some View {
        modifier(KeepsScreenAwake())
    }
}

#if DEBUG
#Preview {
    let recipe = PreviewContainer.recipe(titled: "Grandma-Style Apple Hand Pies")
    return CookingModeView(recipe: recipe, session: CookingSession())
        .modelContainer(PreviewContainer.shared)
}
#endif

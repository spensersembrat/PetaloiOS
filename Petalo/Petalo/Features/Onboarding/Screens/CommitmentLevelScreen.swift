//
//  CommitmentLevelScreen.swift
//  Petalo — Features / Onboarding (v2, screen 27 of 30)
//
//  "How committed are you to your recovery?" — single-select between three
//  levels. Not gating; everyone gets the full app. The answer is logged
//  and routed into `CommitmentCopy` which varies in-app phrasing (greetings,
//  milestone CTAs, miss-day nudges).
//
//  Mood: dustyRose, the only screen in the post-payoff section to use a
//  saturated rose mood. Signals "this is a weighty question" to the user
//  without using guilty language. Fires `commitmentSeal` haptic on pick.
//

import SwiftUI

struct CommitmentLevelScreen: View {

    @Bindable var store: OnboardingStore
    let onContinue: () -> Void
    let onBack: () -> Void

    /// Local binding so PillSingleSelect's binding doesn't reach into the
    /// store directly. We mirror to the store on tap so we can fire haptic
    /// + analytics at the right moment.
    @State private var localSelection: CommitmentLevel?

    init(store: OnboardingStore, onContinue: @escaping () -> Void, onBack: @escaping () -> Void) {
        self.store = store
        self.onContinue = onContinue
        self.onBack = onBack
        self._localSelection = State(initialValue: store.commitmentLevel)
    }

    var body: some View {
        OnboardingScaffold(
            mood: .dustyRose,
            onBack: onBack,
            progress: nil,
            content: {
                VStack(alignment: .leading, spacing: PetaloSpacing.md) {
                    Text(title)
                        .font(PetaloTypography.Bloom.title(28))
                        .foregroundStyle(BloomMood.dustyRose.ink)
                        .padding(.top, PetaloSpacing.lg)

                    EmphasizedBody("No wrong answer. Your choice shapes how Petalo **talks to you** over the next few weeks.")
                        .font(PetaloTypography.Bloom.body(15))
                        .foregroundStyle(BloomMood.dustyRose.inkSoft)
                        .padding(.bottom, PetaloSpacing.sm)

                    PillSingleSelect(
                        items: CommitmentLevel.allCases,
                        selection: $localSelection,
                        mood: .dustyRose
                    )
                    .onChange(of: localSelection) { _, newValue in
                        guard let newValue else { return }
                        HapticEngine.shared.fire(.commitmentSeal)
                        store.commitmentLevel = newValue
                    }
                }
            },
            footer: {
                Button(action: handleContinue) {
                    Text("Continue")
                }
                .buttonStyle(.petaloPrimary)
                .disabled(localSelection == nil)
                .opacity(localSelection == nil ? 0.6 : 1)
            }
        )
    }

    private var title: String {
        if let name = store.normalizedFirstName {
            return "How committed are you, \(name)?"
        }
        return "How committed are you?"
    }

    private func handleContinue() {
        guard let level = localSelection else { return }
        HapticEngine.shared.fire(.petalTap)
        AnalyticsService.shared.track(.onbCommitmentLevelSelected(level: level.rawValue))
        onContinue()
    }
}

#Preview {
    CommitmentLevelScreen(store: OnboardingStore(), onContinue: {}, onBack: {})
}

//
//  PlanMadeScreen.swift
//  Petalo — Features / Onboarding (v2 flow — NEW)
//
//  The "plan made" deliverable. Closes the bookend opened by
//  `ProfilePreviewScreen`: same card, same composition, this time with the
//  user's real personalization. Big payoff moment.
//
//  Midnight-warm Bloom mood — matches the opener for visual continuity.
//

import SwiftUI
import Pow

struct PlanMadeScreen: View {

    let store: OnboardingStore
    let onContinue: () -> Void
    let onBack: () -> Void

    /// Drives the plan card's reveal. False on first appear so the
    /// Pow.rise transition has a "from" state; flips true after a tiny
    /// settle delay so the user perceives the card *arriving* rather
    /// than already being there.
    @State private var planCardVisible = false

    private var curve: PersonalizedRecoveryCurve {
        let profile = UserProfile(
            signupDate: .now,
            weeksPostpartumAtSignup: store.weeksPostpartum,
            factors: Array(store.factors),
            hairTexture: store.hairTexture,
            hairDensity: store.hairDensity,
            baselineShedScore: store.baselineShedScore
        )
        return RecoveryCurveCalculator.curve(for: profile)
    }

    var body: some View {
        OnboardingScaffold(
            mood: .midnightWarm,
            onBack: onBack,
            progress: nil,
            content: {
                VStack(spacing: PetaloSpacing.lg) {
                    Text(EmphasizedText.attributed(titleCopy))
                        .font(PetaloTypography.Bloom.title(28))
                        .foregroundStyle(BloomMood.midnightWarm.ink)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PetaloSpacing.sm)
                        .padding(.top, PetaloSpacing.md)
                        // Pow shine sweeps once when the title appears.
                        // Layered with the card's glare so the user gets
                        // two "freshly made" beats: title shimmers, then
                        // the card lands underneath it.
                        .changeEffect(
                            .shine.delay(0.4),
                            value: planCardVisible,
                            isEnabled: planCardVisible
                        )

                    Group {
                        if planCardVisible {
                            PetaloPlanCard(
                                nameLabel: store.normalizedFirstName ?? "Yours",
                                phaseLabel: curve.phaseLabel,
                                stableLabel: "Week \(curve.stabilizationWeek)",
                                monogram: "PTL",
                                isPlaceholder: false
                            )
                            // Two effects layered:
                            //  1. Pow.movingParts.glare — a single
                            //     diagonal shimmer sweeps across the
                            //     card on insert. Makes the reveal
                            //     read as "freshly minted" rather than
                            //     "loaded from cache."
                            //  2. Pow.movingParts.anvil + offset —
                            //     card drops into place from above.
                            .transition(
                                .asymmetric(
                                    insertion: .movingParts.glare(
                                        angle: .degrees(40),
                                        color: PetaloColors.Bloom.gold
                                    )
                                    .combined(with: .move(edge: .top))
                                    .combined(with: .opacity),
                                    removal: .opacity
                                )
                            )
                        }
                    }
                    .padding(.vertical, PetaloSpacing.md)

                    Spacer(minLength: PetaloSpacing.md)
                }
            },
            footer: {
                Button("See my recovery date", action: onContinue)
                    .buttonStyle(.petaloPrimary)
            }
        )
        .onAppear {
            // Small settle delay so the user reads the title before the
            // card lands. The bloom haptic fires the instant the card
            // begins its rise so the haptic *is* the reveal.
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 280_000_000)
                HapticEngine.shared.fire(.petalBloom)
                withAnimation(.spring(response: 0.7, dampingFraction: 0.78)) {
                    planCardVisible = true
                }
            }
        }
    }

    private var titleCopy: String {
        if let name = store.normalizedFirstName {
            return "\(name), based on your answers we've **built a plan just for you.**"
        }
        return "Based on your answers, we've **built a plan just for you.**"
    }
}

#Preview {
    PlanMadeScreen(store: OnboardingStore(), onContinue: {}, onBack: {})
}

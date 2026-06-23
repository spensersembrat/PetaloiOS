//
//  RecoveryCurveInfoScreen.swift
//  Petalo — Features / Onboarding (v2 flow — NEW info card 3 of 3)
//
//  Lifts `RecoveryCurveCard` out of the old TimelineReveal screen and shows
//  it on its own canvas. This is the visual "aha" that lands before we
//  ask for the rating + reveal the personal plan. Midnight-warm Bloom mood.
//
//  Headline + one-line body above, the curve card centered, a soft body
//  caption below. Single CTA pinned to the bottom.
//

import SwiftUI

struct RecoveryCurveInfoScreen: View {

    let store: OnboardingStore
    let onContinue: () -> Void
    let onBack: () -> Void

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
                    Text(EmphasizedText.attributed("Here's what your **recovery curve** looks like."))
                        .font(PetaloTypography.Bloom.title(28))
                        .foregroundStyle(BloomMood.midnightWarm.ink)
                        .multilineTextAlignment(.center)
                        .padding(.top, PetaloSpacing.md)
                        .padding(.horizontal, PetaloSpacing.sm)

                    Text("Tracked weekly, postpartum shedding follows a predictable arc. It peaks, then steadily falls.")
                        .font(PetaloTypography.Bloom.body(16))
                        .foregroundStyle(BloomMood.midnightWarm.inkSoft)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PetaloSpacing.md)

                    RecoveryCurveCard(curve: curve, palette: .dark)
                        .padding(.top, PetaloSpacing.sm)

                    Text(EmphasizedText.attributed("Most stabilize around **week \(curve.stabilizationWeek)** with **visible regrowth by week \(curve.regrowthWeek).**"))
                        .font(PetaloTypography.Bloom.body(15))
                        .foregroundStyle(BloomMood.midnightWarm.inkSoft)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PetaloSpacing.md)
                        .padding(.top, PetaloSpacing.xs)
                }
            },
            footer: {
                Button("Continue", action: onContinue)
                    .buttonStyle(.petaloPrimary)
            }
        )
    }
}

#Preview {
    RecoveryCurveInfoScreen(
        store: OnboardingStore(),
        onContinue: {},
        onBack: {}
    )
}

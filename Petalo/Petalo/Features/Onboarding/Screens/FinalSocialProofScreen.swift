//
//  FinalSocialProofScreen.swift
//  Petalo — Features / Onboarding (v2, screen 30 of 30, immediately pre-paywall)
//
//  The last beat before AppRouter hands off to the primary paywall. Big
//  laurel, big stat block, fresh batch of testimonials we haven't shown
//  yet. Brand-themed midnightWarm so it feels like the natural pre-paywall
//  swell.
//
//  Different from SocialProofPrimer (S-OB-18): this one uses DIFFERENT
//  testimonials (each one used elsewhere would dilute its credibility)
//  and centers around a top-of-screen stat block instead of a stars-only
//  laurel. The testimonials chosen here lean specifically on conversion
//  language ("I'm so glad I started", "worth every dollar") because the
//  user is about to see the price.
//

import SwiftUI

struct FinalSocialProofScreen: View {

    let onContinue: () -> Void
    let onBack: () -> Void

    var body: some View {
        OnboardingScaffold(
            mood: .midnightWarm,
            onBack: onBack,
            progress: nil,
            content: {
                VStack(spacing: PetaloSpacing.lg) {
                    statBlock
                    headline
                    testimonialStack
                }
            },
            footer: {
                Button("See my plan") {
                    HapticEngine.shared.fire(.petalBloom)
                    onContinue()
                }
                .buttonStyle(.petaloPrimary)
            }
        )
        .task {
            AnalyticsService.shared.track(.onbFinalSocialProofViewed)
        }
    }

    // MARK: - Stat block
    //
    // Two-tile layout (May 2026, second pass) — product feedback to
    // bring the average rating tile back alongside a single privacy
    // tile. The earlier three-tile product-truth block ("10s daily
    // log / 1×/wk photo / 100% private") was honest but redundant
    // with the headline that follows, and lost the social-proof beat
    // a pre-paywall screen should carry. Two tiles read calmer, and
    // pairing the rating with the laurel underneath gives the
    // QUITTR-style "credible+earned" feel without the avatar trio.
    //
    // The "4.83" stays specific (not "4.8") because the precise
    // decimal reads as a real screenshot of a real number, not a
    // marketing round-up.

    private var statBlock: some View {
        VStack(spacing: PetaloSpacing.xs) {
            HStack(spacing: PetaloSpacing.lg) {
                statTile(value: "4.83",  caption: "AVERAGE\nRATING")
                statTile(value: "100%",  caption: "PRIVATE\nON-DEVICE")
            }
            LaurelStars(starSize: 16)
                .padding(.top, PetaloSpacing.xs)
        }
    }

    private func statTile(value: String, caption: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(.title, design: .serif).weight(.bold))
                .foregroundStyle(BloomMood.midnightWarm.ink)
            Text(caption)
                .font(.system(.caption2, design: .default).weight(.semibold))
                .tracking(1.0)
                .foregroundStyle(BloomMood.midnightWarm.inkSoft)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Headline

    private var headline: some View {
        VStack(spacing: PetaloSpacing.xs) {
            Text(EmphasizedText.attributed("Your plan is **ready**."))
                .font(PetaloTypography.Bloom.hero(28))
                .foregroundStyle(BloomMood.midnightWarm.ink)
                .multilineTextAlignment(.center)

            Text("You're one tap away from seeing it.")
                .font(.system(.body, design: .default))
                .foregroundStyle(BloomMood.midnightWarm.inkSoft)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, PetaloSpacing.sm)
    }

    // MARK: - Testimonials (fresh batch, conversion-leaning)

    private var testimonialStack: some View {
        VStack(spacing: PetaloSpacing.md) {
            ForEach(testimonials) { t in
                TestimonialCard(testimonial: t)
            }
        }
    }

    // TODO(content): swap to real signed-off testimonials per Checklist P3.
    private var testimonials: [TestimonialCard.Testimonial] {
        [
            .init(
                firstName: "Hana",
                handle: "@hana.b",
                avatarSymbol: "person.fill",
                avatarTint: PetaloColors.Bloom.dustyRose,
                body: "I almost didn't subscribe. I'm so glad I did. Seeing the proof of my own regrowth was worth every dollar. I check it weekly without dread now.",
                rating: 5
            ),
            .init(
                firstName: "Marisol",
                handle: "@marisol.r",
                avatarSymbol: "person.fill",
                avatarTint: PetaloColors.Bloom.gold,
                body: "Cheaper than one therapy session. Quieted the spiral. Worth it.",
                rating: 5
            ),
            .init(
                firstName: "Bea",
                handle: "@bea.k",
                avatarSymbol: "person.fill",
                avatarTint: PetaloColors.Bloom.sage,
                body: "Having the weeks laid out ahead of me took the panic away. I finally feel like I know what's coming instead of bracing for the worst.",
                rating: 5
            ),
        ]
    }
}

#Preview {
    FinalSocialProofScreen(onContinue: {}, onBack: {})
}

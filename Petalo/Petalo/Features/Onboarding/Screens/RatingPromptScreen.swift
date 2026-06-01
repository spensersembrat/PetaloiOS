//
//  RatingPromptScreen.swift
//  Petalo — Features / Onboarding (v2 flow — NEW)
//
//  QUITTR's "Give us a rating" pattern, brand-adapted:
//
//      laurel + 5 stars
//      "Designed for moms like you"
//      avatar trio + "+ 12,000 moms"
//      testimonial cards
//      Next CTA
//
//  Review-prompt behavior:
//    The screen appears, the user reads the social proof, and ~3 seconds
//    later we ask the system to show the in-app App Store review sheet via
//    `SKStoreReviewController.requestReview(in:)`. iOS gates this to three
//    presentations per 365-day window per user across the whole device, so
//    we don't manage throttling ourselves — but we do guard against the
//    same screen re-firing inside a single onboarding session via a local
//    `@State` flag, in case the user goes back and returns.
//

import SwiftUI
import StoreKit

struct RatingPromptScreen: View {

    let onContinue: () -> Void
    let onBack: () -> Void

    @Environment(\.requestReview) private var requestReview
    @State private var hasPromptedThisSession = false

    var body: some View {
        OnboardingScaffold(
            mood: .midnightWarm,
            onBack: onBack,
            progress: nil,
            content: {
                VStack(spacing: PetaloSpacing.md) {
                    Text("Give us a rating")
                        .font(PetaloTypography.Bloom.title(30))
                        .foregroundStyle(BloomMood.midnightWarm.ink)

                    LaurelStars(starSize: 22)
                        .padding(.vertical, PetaloSpacing.sm)

                    Text("This app was designed for **moms like you.**")
                        .font(.system(.body, design: .default))
                        .foregroundStyle(BloomMood.midnightWarm.inkSoft)
                        .multilineTextAlignment(.center)
                        .padding(.bottom, PetaloSpacing.md)

                    VStack(spacing: PetaloSpacing.md) {
                        ForEach(testimonials) { t in
                            TestimonialCard(testimonial: t)
                        }
                    }
                }
            },
            footer: {
                Button("Next", action: onContinue)
                    .buttonStyle(.petaloPrimary)
            }
        )
        .task {
            // ~0.8 s dwell. Per product feedback we want the system review
            // sheet to land fast so the user doesn't sit on a screen
            // wondering if anything's happening; the social proof has
            // already done its job by the time they got here, and a slow
            // delay reads as a bug, not patience.
            guard !hasPromptedThisSession else { return }
            try? await Task.sleep(nanoseconds: 800_000_000)
            guard !hasPromptedThisSession else { return }
            hasPromptedThisSession = true
            AnalyticsService.shared.track(.onbReviewSheetRequested)
            requestReview()
        }
    }

    // The "+ 12,000 moms" social-proof avatar trio was removed in
    // May 2026. We didn't have a real number behind it and the
    // testimonials below already do the social-proof work.
    //
    // TODO(content): swap to real testimonials when available.
    private var testimonials: [TestimonialCard.Testimonial] {
        [
            .init(
                firstName: "Maya",
                handle: "@maya.r",
                avatarSymbol: "person.fill",
                avatarTint: PetaloColors.Bloom.dustyRose,
                body: "I cried looking at my hairbrush for three months. Petalo showed me my own curve. It really does peak and stop. First app that didn't gaslight me.",
                rating: 5
            ),
            .init(
                firstName: "Jules",
                handle: "@julesmom",
                avatarSymbol: "person.fill",
                avatarTint: PetaloColors.Bloom.sage,
                body: "Weekly photo, daily shed tap. That's it. I can actually see it slowing down now. Week 22 vs week 14 is a night-and-day difference.",
                rating: 5
            ),
        ]
    }
}

#Preview {
    RatingPromptScreen(onContinue: {}, onBack: {})
}

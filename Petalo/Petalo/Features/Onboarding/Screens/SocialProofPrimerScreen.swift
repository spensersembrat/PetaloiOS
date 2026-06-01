//
//  SocialProofPrimerScreen.swift
//  Petalo — Features / Onboarding (v2, screen 18 of 30)
//
//  First social-proof injection. Comes RIGHT AFTER the pain-to-hope
//  bridge (`WhatHappensWithoutTracking` → `PetaloIntro`). Prayer Lock's
//  early "reviews + #1 app" beat, brand-themed.
//
//  Different from RatingPromptScreen (S-OB-25 v2 / step 25): this one
//  does NOT call SKStoreReviewController. It's purely social proof to
//  validate the hope frame the user just received. The rating ask
//  happens later, after the user's first log.
//
//  Mood: cream. Light beat sandwiched between the dark PetaloIntro and
//  the dark TrackingBenefits, breaking up the dark-on-dark streak per
//  the no-two-back-to-back-dark guidance. TestimonialCard runs in its
//  `.light` palette here so the body text reads as ink-on-cream
//  instead of white-on-cream.
//

import SwiftUI

struct SocialProofPrimerScreen: View {

    let onContinue: () -> Void
    let onBack: () -> Void

    var body: some View {
        OnboardingScaffold(
            mood: .cream,
            onBack: onBack,
            progress: nil,
            content: {
                VStack(spacing: PetaloSpacing.md) {
                    laurelHero

                    Text("You're in the right place.")
                        .font(PetaloTypography.Bloom.hero(28))
                        .foregroundStyle(BloomMood.cream.ink)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PetaloSpacing.sm)

                    // Pre-launch we don't have a real "moms helped"
                    // count to stand behind, so we tell the truth
                    // about the *posture* of the app instead of
                    // inventing a number. (May 2026 honesty pass.)
                    Text("Built **for** moms who want to see their recovery, not just survive it.")
                        .font(.system(.body, design: .default))
                        .foregroundStyle(BloomMood.cream.inkSoft)
                        .multilineTextAlignment(.center)
                        .padding(.bottom, PetaloSpacing.sm)

                    VStack(spacing: PetaloSpacing.md) {
                        ForEach(testimonials) { t in
                            TestimonialCard(testimonial: t, palette: .light)
                        }
                    }
                }
            },
            footer: {
                Button("Keep going") {
                    HapticEngine.shared.fire(.petalTap)
                    onContinue()
                }
                .buttonStyle(.petaloPrimary)
            }
        )
        .task {
            AnalyticsService.shared.track(.onbSocialProofPrimerViewed)
        }
    }

    private var laurelHero: some View {
        VStack(spacing: PetaloSpacing.xs) {
            LaurelStars(starSize: 20)
            Text("#1 RECOMMENDED FOR POSTPARTUM RECOVERY")
                .font(.system(.caption2, design: .default).weight(.semibold))
                .tracking(1.5)
                .foregroundStyle(PetaloColors.Bloom.gold)
                .multilineTextAlignment(.center)
        }
    }

    // TODO(content): swap to real signed-off testimonials per Checklist P3.
    private var testimonials: [TestimonialCard.Testimonial] {
        [
            .init(
                firstName: "Priya",
                handle: "@priya.kau",
                avatarSymbol: "person.fill",
                avatarTint: PetaloColors.Bloom.peach,
                body: "I almost stopped tracking at week 4 because I felt like it was getting worse. The curve in this app showed me I was almost at the peak. Two months later it's clearly slowing.",
                rating: 5
            ),
            .init(
                firstName: "Devon",
                handle: "@devon.m",
                avatarSymbol: "person.fill",
                avatarTint: PetaloColors.Bloom.sage,
                body: "The weekly photo is what changed everything. Side by side at week 6 vs 14 is the only proof I needed.",
                rating: 5
            ),
        ]
    }
}

#Preview {
    SocialProofPrimerScreen(onContinue: {}, onBack: {})
}

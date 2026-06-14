//
//  AnimatedLogoScreen.swift
//  Petalo — Features / Onboarding (v2, screen 1 of 30)
//
//  The first screen a new user ever sees. Title + positioning line enter on
//  a quiet timeline so the opener feels unhurried and brand-confident.
//
//  Composition
//  -----------
//    [<>]                                ← top nav suppressed (this IS the first screen)
//
//         "Welcome to Petalo"             ← headline, fades in first
//         "#1 postpartum hair loss …"     ← subhead, fades second
//
//    [          Begin          ]         ← primary CTA pinned to bottom safe area
//
//  Restore is no longer surfaced here — it lives on the paywall ("Restore")
//  and in Settings, which keeps the opener to a single, unambiguous action.
//
//  Haptic: `softInhale` fires once on appear (programmatic continuous wash).
//  This is the only screen in the app that uses that pattern as an opener.
//

import SwiftUI

struct AnimatedLogoScreen: View {

    let onBegin: () -> Void
    /// DEBUG-only fast-forward straight to the paywall, so we don't have
    /// to walk the full onboarding every launch while testing purchases.
    /// nil in RELEASE (the button is compiled out anyway).
    var onDebugSkip: (() -> Void)? = nil

    @State private var wordmarkVisible = false
    @State private var subheadVisible = false
    @State private var ctaVisible = false

    var body: some View {
        ZStack {
            BloomBackground(.rose)

            VStack(spacing: PetaloSpacing.lg) {
                Spacer()
                hero
                Spacer()
                cta
                    .opacity(ctaVisible ? 1 : 0)
                    .offset(y: ctaVisible ? 0 : 12)
                    .animation(.easeOut(duration: 0.45), value: ctaVisible)
                    .padding(.horizontal, PetaloSpacing.screenHorizontal)
                    .padding(.bottom, PetaloSpacing.md)
            }
        }
        .task {
            AnalyticsService.shared.track(.onbWelcomeViewed)
            HapticEngine.shared.fire(.softInhale)
            await runIntroSequence()
        }
    }

    // MARK: - Hero

    private var hero: some View {
        VStack(spacing: PetaloSpacing.lg) {
            VStack(spacing: PetaloSpacing.md) {
                Text("Welcome to Petalo")
                    .font(PetaloTypography.Bloom.hero(36))
                    .foregroundStyle(BloomMood.rose.ink)
                    .multilineTextAlignment(.center)
                    .opacity(wordmarkVisible ? 1 : 0)
                    .offset(y: wordmarkVisible ? 0 : 8)
                    .animation(.easeOut(duration: 0.55), value: wordmarkVisible)

                Text("The #1 postpartum hair loss recovery app for moms like you.")
                    .font(PetaloTypography.Bloom.body(17))
                    .foregroundStyle(BloomMood.rose.inkSoft)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, PetaloSpacing.md)
                    .opacity(subheadVisible ? 1 : 0)
                    .offset(y: subheadVisible ? 0 : 6)
                    .animation(.easeOut(duration: 0.55), value: subheadVisible)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, PetaloSpacing.screenHorizontal)
    }

    // MARK: - CTAs

    private var cta: some View {
        VStack(spacing: PetaloSpacing.xs) {
            Button {
                HapticEngine.shared.fire(.petalTap)
                onBegin()
            } label: {
                Text("Begin")
            }
            .buttonStyle(.petaloPrimary)

            #if DEBUG
            if PetaloDebugTools.showsInAppControls, let onDebugSkip {
                Button {
                    HapticEngine.shared.fire(.petalTapSecondary)
                    onDebugSkip()
                } label: {
                    Text("Skip to paywall (DEBUG)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(BloomMood.rose.inkSoft)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(PetaloColors.Bloom.cream.opacity(0.6)))
                        .overlay(Capsule().stroke(BloomMood.rose.inkSoft.opacity(0.3), lineWidth: 0.5))
                }
                .padding(.top, PetaloSpacing.xs)
            }
            #endif
        }
    }

    // MARK: - Intro choreography

    private func runIntroSequence() async {
        try? await Task.sleep(for: .milliseconds(120))
        wordmarkVisible = true
        try? await Task.sleep(for: .milliseconds(300))
        subheadVisible = true
        try? await Task.sleep(for: .milliseconds(400))
        ctaVisible = true
    }
}

#Preview {
    AnimatedLogoScreen(onBegin: {})
}

//
//  AnimatedLogoScreen.swift
//  Petalo — Features / Onboarding (v2, screen 1 of 30)
//
//  Replaces the old WelcomeScreen as the first beat. Petal mark + wordmark
//  enter on a quiet 1.2 s timeline so the user's first impression of the
//  app is "this is unhurried, this is brand-confident", not "click here
//  fast". Prayer Lock equivalent: their animated logo splash.
//
//  Composition
//  -----------
//    [<>]                                ← top nav suppressed (this IS the first screen)
//
//         (petal mark scales 0.8 → 1.0)
//         (wordmark fades in 600 ms after mark)
//         "for postpartum hair recovery"  ← subhead, fades last
//
//    [          Begin          ]         ← primary CTA pinned to bottom safe area
//    [ I already have an account ]       ← secondary, restore route
//
//  Haptic: `softInhale` fires once on appear (programmatic continuous wash).
//  This is the only screen in the app that uses that pattern as an opener.
//

import SwiftUI

struct AnimatedLogoScreen: View {

    let onBegin: () -> Void
    let onRestore: () -> Void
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
            AnalyticsService.shared.track(.onbAnimatedLogoViewed)
            HapticEngine.shared.fire(.softInhale)
            await runIntroSequence()
        }
    }

    // MARK: - Hero

    private var hero: some View {
        VStack(spacing: PetaloSpacing.lg) {
            VStack(spacing: 8) {
                Text("Petalo")
                    .font(PetaloTypography.Bloom.hero(48))
                    .foregroundStyle(BloomMood.rose.ink)
                    .opacity(wordmarkVisible ? 1 : 0)
                    .offset(y: wordmarkVisible ? 0 : 8)
                    .animation(.easeOut(duration: 0.55), value: wordmarkVisible)

                Text("for postpartum hair recovery")
                    .font(.system(.subheadline, design: .default).weight(.regular))
                    .foregroundStyle(BloomMood.rose.inkSoft)
                    .tracking(0.4)
                    .opacity(subheadVisible ? 1 : 0)
                    .animation(.easeOut(duration: 0.55), value: subheadVisible)
            }
        }
        .frame(maxWidth: .infinity)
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

            Button {
                HapticEngine.shared.fire(.petalTapSecondary)
                onRestore()
            } label: {
                Text("I already have an account")
                    .font(.system(.footnote, design: .default).weight(.semibold))
            }
            .buttonStyle(.petaloSecondary)
            .foregroundStyle(BloomMood.rose.inkSoft)

            #if DEBUG
            if let onDebugSkip {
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
    AnimatedLogoScreen(onBegin: {}, onRestore: {})
}

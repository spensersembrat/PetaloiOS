//
//  BloomBackground.swift
//  Petalo — Core / Common
//
//  Full-bleed colored background for Bloom-mode screens (onboarding +
//  paywall + splash). Each screen can carry its own emotional beat via
//  its `BloomMood`.
//
//  Previously this view overlaid a scattered "petal field" of soft dots.
//  That was pulled per product feedback (the dots read as smudges /
//  dirt on saturated backgrounds, not as deliberate ornament). Kept the
//  `particleDensity` initializer argument so existing callers still
//  compile; it is now a no-op.
//

import SwiftUI

/// Full-screen Bloom background. Use as the bottom layer of every onboarding
/// screen; ignores the safe area so color reaches every edge.
struct BloomBackground: View {

    let mood: BloomMood
    let particleDensity: Double

    init(_ mood: BloomMood, particleDensity: Double = 1.0) {
        self.mood = mood
        self.particleDensity = particleDensity
    }

    var body: some View {
        mood.gradient
            .ignoresSafeArea()
    }
}

#Preview("All moods") {
    ScrollView {
        VStack(spacing: 0) {
            ForEach(BloomMood.allCases, id: \.self) { mood in
                ZStack {
                    BloomBackground(mood)
                    VStack {
                        Text(mood.rawValue)
                            .font(PetaloTypography.Bloom.title(28))
                            .foregroundStyle(mood.ink)
                        Text("Subtitle on \(mood.rawValue) mood")
                            .font(PetaloTypography.Bloom.body(16))
                            .foregroundStyle(mood.inkSoft)
                    }
                }
                .frame(height: 280)
            }
        }
    }
    .ignoresSafeArea()
}

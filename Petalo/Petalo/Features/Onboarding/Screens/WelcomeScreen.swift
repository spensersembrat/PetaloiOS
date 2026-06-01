//
//  WelcomeScreen.swift
//  Petalo — Features / Onboarding (S-OB-01)
//
//  First tap. Sets the brand. Bloom-mode rose gradient + hero PetalArrangement
//  + a single primary CTA. Restoration sits as the soft secondary.
//

import SwiftUI

struct WelcomeScreen: View {

    let onBegin: () -> Void
    let onRestore: () -> Void

    var body: some View {
        InfoScreen(
            mood: .rose,
            title: "Postpartum hair changes, gently tracked.",
            body: "In **3 minutes** we'll show you where you are in recovery and what to expect next.",
            primaryTitle: "Begin",
            primaryAction: onBegin,
            secondaryTitle: "I already have an account",
            secondaryAction: onRestore,
            onBack: nil,
            progress: nil,
            onAppearAnalytics: .onbWelcomeViewed,
            hero: { PetalArrangement(layout: .bouquet, tint: PetaloColors.Bloom.dustyRose, size: 200) }
        )
    }
}

#Preview {
    WelcomeScreen(onBegin: {}, onRestore: {})
}

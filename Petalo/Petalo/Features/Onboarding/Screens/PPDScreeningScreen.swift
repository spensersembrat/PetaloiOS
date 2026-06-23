//
//  PPDScreeningScreen.swift
//  Petalo — Features / Onboarding (S-OB-07)
//
//  Concept §15 R7. Flows §4.2: "Tone: soft, never gating. Never asks her
//  to disclose." Dusty-rose Bloom mood, soft body copy, two equally-weighted
//  CTAs (primary "I'm doing okay", secondary "Show me resources").
//

import SwiftUI
import UIKit

struct PPDScreeningScreen: View {

    let onContinue: () -> Void
    let onShowResources: () -> Void
    let onBack: () -> Void
    let progress: ProgressDots

    var body: some View {
        InfoScreen(
            mood: .dustyRose,
            title: "One quick check-in.",
            body: "Postpartum hair changes can be hard. If you've also been feeling **persistently down, anxious, or disconnected** for more than two weeks, please know support helps. A lot.",
            primaryTitle: "I'm doing okay",
            primaryAction: onContinue,
            secondaryTitle: "Show me resources",
            secondaryAction: {
                onShowResources()
                if let url = URL(string: "https://www.postpartum.net/get-help/") {
                    UIApplication.shared.open(url)
                }
            },
            onBack: onBack,
            progress: progress,
            onAppearAnalytics: .onbPPDViewed,
            hero: {
                PetalArrangement(
                    layout: .single,
                    tint: PetaloColors.Bloom.cream,
                    size: 160
                )
                .opacity(0.85)
            }
        )
    }
}

#Preview {
    PPDScreeningScreen(
        onContinue: {},
        onShowResources: {},
        onBack: {},
        progress: ProgressDots(current: 4, total: 6)
    )
}

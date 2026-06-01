//
//  PetaloIntroScreen.swift
//  Petalo — Features / Onboarding (v2 flow — NEW info card 1 of 3)
//
//  Education beat #1 after the symptom quiz. Names the thing
//  ("postpartum hair loss — telogen effluvium") and frames the deliverable
//  ("a timeline to record, measure, and treat"). This is the screen that
//  converts "I'm losing my hair, why is this happening" into "this has a
//  name, a curve, and a known recovery."
//
//  Cream Bloom mood — light, hopeful, clinical-but-warm.
//

import SwiftUI

struct PetaloIntroScreen: View {

    let onContinue: () -> Void
    let onBack: () -> Void

    var body: some View {
        InfoScreen(
            mood: .cream,
            title: "Welcome to Petalo.",
            body: "We show you a **timeline to record, measure, and treat** postpartum hair loss, clinically known as **telogen effluvium.**\n\nNormal. Temporary. Almost always recoverable.",
            primaryTitle: "Continue",
            primaryAction: onContinue,
            onBack: onBack,
            progress: nil,
            hero: {
                PetalArrangement(
                    layout: .bouquet,
                    tint: PetaloColors.Bloom.dustyRose,
                    size: 200
                )
            }
        )
    }
}

#Preview {
    PetaloIntroScreen(onContinue: {}, onBack: {})
}

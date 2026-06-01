//
//  FactorsScreen.swift
//  Petalo — Features / Onboarding (S-OB-04)
//
//  Multi-select pill cards (QUITTR pattern). Sage Bloom mood — calmer than
//  the rose hero screens, signals "now we're listening". None required.
//

import SwiftUI

struct FactorsScreen: View {

    @Binding var factors: Set<Factor>
    let onContinue: () -> Void
    let onBack: () -> Void
    let progress: ProgressDots

    var body: some View {
        OnboardingScaffold(
            mood: .sage,
            onBack: onBack,
            progress: progress,
            content: {
                VStack(alignment: .leading, spacing: PetaloSpacing.md) {
                    Text("Anything else going on?")
                        .font(PetaloTypography.Bloom.title(28))
                        .foregroundStyle(BloomMood.sage.ink)
                        .padding(.top, PetaloSpacing.lg)

                    EmphasizedBody("We'll use this to **fine-tune your timeline**. Skip anything you'd rather not say.")
                        .font(PetaloTypography.Bloom.body(15))
                        .foregroundStyle(BloomMood.sage.inkSoft)
                        .padding(.bottom, PetaloSpacing.sm)

                    PillMultiSelect(
                        items: Factor.allCases,
                        selection: $factors,
                        mood: .sage
                    )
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
    @Previewable @State var sel: Set<Factor> = [.breastfeeding, .troubleSleeping]
    return FactorsScreen(
        factors: $sel,
        onContinue: {},
        onBack: {},
        progress: ProgressDots(current: 1, total: 6)
    )
}

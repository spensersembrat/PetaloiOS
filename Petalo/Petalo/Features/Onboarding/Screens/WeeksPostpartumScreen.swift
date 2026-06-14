//
//  WeeksPostpartumScreen.swift
//  Petalo — Features / Onboarding (S-OB-03)
//
//  Quiz step 1. Cream Bloom mood, wheel picker, helper line under the wheel.
//

import SwiftUI

struct WeeksPostpartumScreen: View {

    @Binding var weeks: Int
    let onContinue: () -> Void
    let onBack: () -> Void
    let progress: ProgressDots

    var body: some View {
        OnboardingScaffold(
            mood: .cream,
            onBack: onBack,
            progress: progress,
            content: {
                VStack(alignment: .leading, spacing: PetaloSpacing.md) {
                    Text("How many weeks since your baby was born?")
                        .font(PetaloTypography.Bloom.title(28))
                        .foregroundStyle(BloomMood.cream.ink)
                        .multilineTextAlignment(.leading)
                        .padding(.top, PetaloSpacing.lg)

                    EmphasizedBody("If you're unsure, **a rough number is fine**. You can change it later.")
                        .font(PetaloTypography.Bloom.body(15))
                        .foregroundStyle(BloomMood.cream.inkSoft)

                    Picker("Weeks postpartum", selection: $weeks) {
                        ForEach(0...104, id: \.self) { i in
                            Text("\(i) week\(i == 1 ? "" : "s")")
                                .tag(i)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(maxWidth: .infinity, minHeight: 200)
                    .onChange(of: weeks) { _, _ in
                        HapticEngine.shared.selection()
                    }

                    Text(monthEquivalent)
                        .font(PetaloTypography.Bloom.body(15))
                        .foregroundStyle(BloomMood.cream.inkSoft)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            },
            footer: {
                VStack(spacing: PetaloSpacing.xs) {
                    Button("Continue", action: onContinue)
                        .buttonStyle(.petaloPrimary)

                    // Soft escape hatch, mirroring the "Show me resources"
                    // secondary on the PPD check-in. Skipping drops in the
                    // most common starting point (~8 weeks postpartum) so the
                    // plan still personalizes sensibly; she can refine it later.
                    Button("Skip for now") {
                        HapticEngine.shared.fire(.petalTapSecondary)
                        weeks = 8
                        onContinue()
                    }
                    .buttonStyle(.petaloSecondary)
                    .foregroundStyle(BloomMood.cream.inkSoft)
                }
            }
        )
    }

    private var monthEquivalent: String {
        let months = max(1, Int(round(Double(weeks) / 4.345)))
        return "≈ \(months) month\(months == 1 ? "" : "s") postpartum."
    }
}

#Preview {
    @Previewable @State var w = 16
    return WeeksPostpartumScreen(
        weeks: $w,
        onContinue: {},
        onBack: {},
        progress: ProgressDots(current: 0, total: 6)
    )
}

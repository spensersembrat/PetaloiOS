//
//  HairTypeScreen.swift
//  Petalo — Features / Onboarding (S-OB-05)
//
//  Two single-select pill groups (texture + density), grouped section
//  headers like QUITTR's "Social / Faith" groups. Peach Bloom mood —
//  warm, tactile, hair-aware.
//

import SwiftUI

struct HairTypeScreen: View {

    @Binding var texture: HairTexture?
    @Binding var density: HairDensity?
    let onContinue: () -> Void
    let onBack: () -> Void
    let progress: ProgressDots

    var body: some View {
        OnboardingScaffold(
            mood: .peach,
            onBack: onBack,
            progress: progress,
            content: {
                VStack(alignment: .leading, spacing: PetaloSpacing.md) {
                    Text("How would you describe your hair?")
                        .font(PetaloTypography.Bloom.title(28))
                        .foregroundStyle(BloomMood.peach.ink)
                        .padding(.top, PetaloSpacing.lg)

                    EmphasizedBody("**No wrong answers.** You can change this any time.")
                        .font(PetaloTypography.Bloom.body(15))
                        .foregroundStyle(BloomMood.peach.inkSoft)
                        .padding(.bottom, PetaloSpacing.sm)

                    sectionHeader("Texture")
                    PillSingleSelect(items: HairTexture.allCases, selection: $texture, mood: .peach)

                    sectionHeader("Density")
                        .padding(.top, PetaloSpacing.sm)
                    PillSingleSelect(items: HairDensity.allCases, selection: $density, mood: .peach)
                }
            },
            footer: {
                Button("Continue", action: onContinue)
                    .buttonStyle(.petaloPrimary)
            }
        )
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(.subheadline, design: .default).weight(.semibold))
            .foregroundStyle(BloomMood.peach.inkSoft)
            .textCase(.uppercase)
            .tracking(0.8)
    }
}

#Preview {
    @Previewable @State var t: HairTexture? = .wavy
    @Previewable @State var d: HairDensity? = .medium
    return HairTypeScreen(
        texture: $t,
        density: $d,
        onContinue: {},
        onBack: {},
        progress: ProgressDots(current: 2, total: 6)
    )
}

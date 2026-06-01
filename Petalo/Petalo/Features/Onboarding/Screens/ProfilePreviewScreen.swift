//
//  ProfilePreviewScreen.swift
//  Petalo — Features / Onboarding (S-OB-02 in the v2 flow — NEW)
//
//  The empty-card bookend. Shows a PetaloPlanCard in its placeholder
//  variant — the artifact the user will earn by the end of onboarding —
//  alongside the line that turns the empty card into an invitation:
//
//      "Here's your tracked profile card.
//       Now, let's build the app around you."
//
//  Echoes QUITTR's "Based on your answers, we've built a plan just for you"
//  but moves the deliverable to the FRONT of the funnel so the user can
//  see what they're working toward. The same card returns in
//  `PlanMadeScreen` (S-OB-12), filled in.
//

import SwiftUI

struct ProfilePreviewScreen: View {

    let store: OnboardingStore
    let onContinue: () -> Void
    let onBack: () -> Void

    var body: some View {
        OnboardingScaffold(
            mood: .midnightWarm,
            onBack: onBack,
            progress: nil,
            content: {
                VStack(spacing: PetaloSpacing.lg) {
                    Text(EmphasizedText.attributed(titleCopy))
                        .font(PetaloTypography.Bloom.title(28))
                        .foregroundStyle(BloomMood.midnightWarm.ink)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PetaloSpacing.sm)

                    Text("Now, let's build your app around you.")
                        .font(PetaloTypography.Bloom.body(16))
                        .foregroundStyle(BloomMood.midnightWarm.inkSoft)
                        .multilineTextAlignment(.center)

                    PetaloPlanCard(
                        nameLabel: store.normalizedFirstName ?? "Yours",
                        phaseLabel: "Complete questions",
                        stableLabel: "—",
                        monogram: "PTL",
                        isPlaceholder: true
                    )
                    .padding(.vertical, PetaloSpacing.md)

                    Spacer(minLength: PetaloSpacing.md)
                }
            },
            footer: {
                Button("Let's go", action: onContinue)
                    .buttonStyle(.petaloPrimary)
            }
        )
    }

    private var titleCopy: String {
        if let name = store.normalizedFirstName {
            return "Here's **\(name)'s tracked profile.**"
        }
        return "Here's your **tracked profile card.**"
    }
}

#Preview {
    ProfilePreviewScreen(store: OnboardingStore(), onContinue: {}, onBack: {})
}

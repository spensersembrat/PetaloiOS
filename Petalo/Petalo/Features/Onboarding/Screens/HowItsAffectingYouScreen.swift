//
//  HowItsAffectingYouScreen.swift
//  Petalo — Features / Onboarding (v2 quiz · 2 of 8)
//
//  The emotional-check question. Comes right after WeeksPostpartum so the
//  user has just typed in a factual answer and is warmed up. Prayer Lock
//  asks "how is this affecting your faith" here; we ask the postpartum
//  equivalent. None required.
//
//  Mood: dustyRose. Slightly more saturated than `sage` (FactorsScreen)
//  so the user feels this question is weightier than the bio quiz.
//

import SwiftUI

struct HowItsAffectingYouScreen: View {

    @Binding var selection: Set<AffectingFactor>
    let firstName: String?
    let onContinue: () -> Void
    let onBack: () -> Void
    let progress: ProgressDots

    var body: some View {
        OnboardingScaffold(
            mood: .dustyRose,
            onBack: onBack,
            progress: progress,
            content: {
                VStack(alignment: .leading, spacing: PetaloSpacing.md) {
                    Text(title)
                        .font(PetaloTypography.Bloom.title(28))
                        .foregroundStyle(BloomMood.dustyRose.ink)
                        .padding(.top, PetaloSpacing.lg)

                    EmphasizedBody("Pick anything that fits. **Nothing here is shared.**")
                        .font(PetaloTypography.Bloom.body(15))
                        .foregroundStyle(BloomMood.dustyRose.inkSoft)
                        .padding(.bottom, PetaloSpacing.sm)

                    PillMultiSelect(
                        items: AffectingFactor.allCases,
                        selection: $selection,
                        mood: .dustyRose
                    )
                }
            },
            footer: {
                Button(action: {
                    HapticEngine.shared.fire(.petalTap)
                    AnalyticsService.shared.track(.onbAffectingFactorsSelected(count: selection.count))
                    onContinue()
                }) {
                    Text(selection.isEmpty ? "Skip for now" : "Continue")
                }
                .buttonStyle(.petaloPrimary)
            }
        )
    }

    private var title: String {
        if let name = firstName {
            return "How's it affecting you right now, \(name)?"
        }
        return "How's it affecting you right now?"
    }
}

#Preview {
    @Previewable @State var sel: Set<AffectingFactor> = [.avoidingMirrors]
    return HowItsAffectingYouScreen(
        selection: $sel,
        firstName: "Sam",
        onContinue: {},
        onBack: {},
        progress: ProgressDots(current: 1, total: 8)
    )
}

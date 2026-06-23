//
//  StrugglesScreen.swift
//  Petalo — Features / Onboarding (v2 quiz · 7 of 8)
//
//  "What's gotten in the way of tracking before?" — multi-select frictions.
//  Sits between Goals and PPD so we see the user's optimism (Goals) and
//  their friction (this) in adjacent screens. The answer informs default
//  reminder cadence + first-week nudge copy.
//
//  Mood: cream — soft, non-judgmental. Friction is sensitive territory;
//  the cream palette signals "we're listening, not auditing".
//

import SwiftUI

struct StrugglesScreen: View {

    @Binding var selection: Set<Struggle>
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
                    Text("What's gotten in the way before when you've logged?")
                        .font(PetaloTypography.Bloom.title(28))
                        .foregroundStyle(BloomMood.cream.ink)
                        .padding(.top, PetaloSpacing.lg)

                    EmphasizedBody("All of these are normal. **We design around them.**")
                        .font(PetaloTypography.Bloom.body(15))
                        .foregroundStyle(BloomMood.cream.inkSoft)
                        .padding(.bottom, PetaloSpacing.sm)

                    PillMultiSelect(
                        items: Struggle.allCases,
                        selection: $selection,
                        mood: .cream
                    )
                }
            },
            footer: {
                Button(action: {
                    HapticEngine.shared.fire(.petalTap)
                    AnalyticsService.shared.track(.onbStrugglesSelected(count: selection.count))
                    onContinue()
                }) {
                    Text(selection.isEmpty ? "Skip for now" : "Continue")
                }
                .buttonStyle(.petaloPrimary)
            }
        )
    }
}

#Preview {
    @Previewable @State var sel: Set<Struggle> = [.forgotEveryWeek]
    return StrugglesScreen(
        selection: $sel,
        onContinue: {},
        onBack: {},
        progress: ProgressDots(current: 6, total: 8)
    )
}

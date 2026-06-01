//
//  LetsFindThePathScreen.swift
//  Petalo — Features / Onboarding (v2 flow — NEW, screen 16)
//
//  Final motivational beat before the paywall. After we've revealed the
//  plan + recovery date, we pause for one shared moment: a single line,
//  a single button, no progress chrome. Punctuates the end of "free
//  onboarding" before the StoreKit ask.
//
//  Mood: midnightWarm to thematically chain with PlanMade + RecoveryDate.
//

import SwiftUI

struct LetsFindThePathScreen: View {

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
                    Spacer(minLength: PetaloSpacing.xl)

                    pathArtwork
                        .padding(.vertical, PetaloSpacing.md)

                    Text(EmphasizedText.attributed(headline))
                        .font(PetaloTypography.Bloom.title(30))
                        .foregroundStyle(BloomMood.midnightWarm.ink)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PetaloSpacing.md)

                    Text("From peak shedding to visible regrowth. Together, week by week.")
                        .font(PetaloTypography.Bloom.body(16))
                        .foregroundStyle(BloomMood.midnightWarm.inkSoft)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PetaloSpacing.lg)
                        .padding(.top, PetaloSpacing.xs)

                    Spacer(minLength: PetaloSpacing.lg)
                }
            },
            footer: {
                Button("I'm ready", action: onContinue)
                    .buttonStyle(.petaloPrimary)
            }
        )
        .onAppear { HapticEngine.shared.fire(.petalBloom) }
    }

    private var headline: String {
        if let name = store.normalizedFirstName {
            return "\(name), let's find your **path to hair recovery.**"
        }
        return "Let's find your **path to hair recovery.**"
    }

    // MARK: - Path artwork
    //
    // Three petals arranged on a faint dotted arc that climbs left-to-right —
    // reads as a "journey" / progression without needing a separate asset.
    // // TODO(art): swap for hand-drawn path illustration by Brand v2.

    private var pathArtwork: some View {
        ZStack {
            // Faint dotted arc
            Path { path in
                let w: CGFloat = 220, h: CGFloat = 90
                path.move(to: CGPoint(x: 0, y: h))
                path.addQuadCurve(
                    to: CGPoint(x: w, y: 0),
                    control: CGPoint(x: w / 2, y: -10)
                )
            }
            .stroke(
                Color.white.opacity(0.35),
                style: StrokeStyle(lineWidth: 2, dash: [3, 6], dashPhase: 0)
            )
            .frame(width: 220, height: 90)

            HStack(spacing: 24) {
                PetalMark(size: 36)
                    .opacity(0.45)
                PetalMark(size: 48)
                    .opacity(0.7)
                PetalMark(size: 60)
                    .opacity(1.0)
            }
            .offset(y: -20)
        }
        .frame(height: 120)
    }
}

#Preview {
    LetsFindThePathScreen(store: OnboardingStore(), onContinue: {}, onBack: {})
}

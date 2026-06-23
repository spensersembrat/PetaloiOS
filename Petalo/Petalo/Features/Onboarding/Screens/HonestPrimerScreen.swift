//
//  HonestPrimerScreen.swift
//  Petalo — Features / Onboarding (v2, screen 6 of 30)
//
//  Comes right after Name. Prayer Lock's "be honest" framing, adapted to
//  Petalo's voice and privacy posture. Single primary CTA; no quiz state.
//
//  Why it's its own screen: priming the user before a multi-step quiz
//  measurably improves answer honesty in cohort A/B tests. It also gives
//  us a single place to set expectations about privacy ("your answers
//  stay on your phone") without burying it in a small footer.
//

import SwiftUI

struct HonestPrimerScreen: View {

    let firstName: String?
    let onContinue: () -> Void
    let onBack: () -> Void

    var body: some View {
        // We build the screen manually instead of using InfoScreen so
        // the body copy can be a TypewriterText (a stateful child) and
        // the hero can drive its own pulse animation. The composition
        // mirrors InfoScreen exactly for visual continuity.
        OnboardingScaffold(
            mood: .cream,
            onBack: onBack,
            progress: nil,
            content: {
                VStack(spacing: PetaloSpacing.lg) {
                    Spacer(minLength: PetaloSpacing.lg)
                    hero
                        .padding(.vertical, PetaloSpacing.lg)
                    Text(EmphasizedText.attributed(title))
                        .font(PetaloTypography.Bloom.hero(30))
                        .foregroundStyle(BloomMood.cream.ink)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PetaloSpacing.sm)
                    // Typewriter only on this screen — the words ARE
                    // the moment. Settles the user into "we mean
                    // this." Reduce Motion respected inside the
                    // TypewriterText itself.
                    TypewriterText(
                        bodyText,
                        font: PetaloTypography.Bloom.body(17),
                        color: BloomMood.cream.inkSoft
                    )
                    .lineSpacing(4)
                    .padding(.horizontal, PetaloSpacing.sm)
                    Spacer(minLength: PetaloSpacing.lg)
                }
            },
            footer: {
                Button("Got it") {
                    HapticEngine.shared.fire(.petalTap)
                    AnalyticsService.shared.track(.onbHonestPrimerAcked)
                    onContinue()
                }
                .buttonStyle(.petaloPrimary)
            }
        )
    }

    /// Hero — single petal that breathes via a slow scale loop. Reads as
    /// alive without competing with the typewriter copy below.
    private var hero: some View {
        BreathingHero {
            PetalArrangement(layout: .single,
                             tint: PetaloColors.Bloom.gold,
                             size: 160)
        }
    }

    private var title: String {
        if let name = firstName {
            return "Just a few questions, \(name)."
        }
        return "Just a few questions."
    }

    /// Plain string body, named distinctly from the View's `body` to
    /// avoid the redeclaration clash.
    private var bodyText: String {
        // No em-dashes per brand voice pass; periods, commas, parentheses only.
        return "Be honest. Your answers shape your plan, and they stay on **this phone**. We never see them, share them, or train on them."
    }
}

/// Repeating slow scale loop. Subtle (~3% amplitude) so it reads as
/// "alive" without yanking attention. Cheap — runs entirely in SwiftUI's
/// animation runtime, no Combine timers.
private struct BreathingHero<Content: View>: View {
    @ViewBuilder var content: Content
    @State private var scale: CGFloat = 1.0

    var body: some View {
        content
            .scaleEffect(scale)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 2.8)
                    .repeatForever(autoreverses: true)
                ) {
                    scale = 1.03
                }
            }
    }
}

#Preview("With name") {
    HonestPrimerScreen(firstName: "Sam", onContinue: {}, onBack: {})
}

#Preview("Without name") {
    HonestPrimerScreen(firstName: nil, onContinue: {}, onBack: {})
}

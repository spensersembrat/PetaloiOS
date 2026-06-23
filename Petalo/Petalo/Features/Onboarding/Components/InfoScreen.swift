//
//  InfoScreen.swift
//  Petalo — Features / Onboarding / Components
//
//  QUITTR-style educational interstitial template:
//
//      mood.gradient (full bleed)
//      ────────────────────────────
//      [<]                                ← optional back
//
//             ✿  hero illustration
//
//        Bold title — Fraunces
//
//        Body copy with **emphasis** on
//        a few key words — SF Pro.
//
//                                          ← scrolls if Dynamic Type huge
//
//      ────────────────────────────
//                ●●●○○○                    ← progress dots
//      [   Continue                 ]     ← pinned CTA
//
//  Used by every "we want to teach you something" screen in onboarding:
//   • Welcome
//   • Reassurance
//   • Shed-science interstitial
//   • PPD check-in
//   • Why-weekly-photos
//   • Photo intro
//   • Photo confirmation
//

import SwiftUI

struct InfoScreen<Hero: View>: View {

    let mood: BloomMood
    let layout: ScaffoldLayout
    let title: String
    /// Markdown-with-**bold**. Renders via EmphasizedText.
    let bodyText: String?
    let hero: Hero

    let primaryTitle: String
    let primaryAction: () -> Void

    let secondaryTitle: String?
    let secondaryAction: (() -> Void)?

    let onBack: (() -> Void)?
    let progress: ProgressDots?

    /// Optional analytics hook. Fires once `onAppear`.
    let onAppearAnalytics: AnalyticsEvent?

    init(
        mood: BloomMood,
        layout: ScaffoldLayout = .centered,
        title: String,
        body: String? = nil,
        primaryTitle: String,
        primaryAction: @escaping () -> Void,
        secondaryTitle: String? = nil,
        secondaryAction: (() -> Void)? = nil,
        onBack: (() -> Void)? = nil,
        progress: ProgressDots? = nil,
        onAppearAnalytics: AnalyticsEvent? = nil,
        @ViewBuilder hero: () -> Hero
    ) {
        self.mood = mood
        self.layout = layout
        self.title = title
        self.bodyText = body
        self.hero = hero()
        self.primaryTitle = primaryTitle
        self.primaryAction = primaryAction
        self.secondaryTitle = secondaryTitle
        self.secondaryAction = secondaryAction
        self.onBack = onBack
        self.progress = progress
        self.onAppearAnalytics = onAppearAnalytics
    }

    var body: some View {
        OnboardingScaffold(
            mood: mood,
            layout: layout,
            onBack: onBack,
            progress: progress,
            content: {
                VStack(spacing: PetaloSpacing.lg) {
                    Spacer(minLength: PetaloSpacing.lg)
                    hero
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, PetaloSpacing.lg)
                    Text(EmphasizedText.attributed(title))
                        .font(PetaloTypography.Bloom.hero(30))
                        .foregroundStyle(mood.ink)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PetaloSpacing.sm)
                    if let bodyText {
                        EmphasizedBody(bodyText)
                            .font(PetaloTypography.Bloom.body(17))
                            .foregroundStyle(mood.inkSoft)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .padding(.horizontal, PetaloSpacing.sm)
                    }
                    Spacer(minLength: PetaloSpacing.lg)
                }
            },
            footer: {
                VStack(spacing: PetaloSpacing.xs) {
                    Button(primaryTitle, action: primaryAction)
                        .buttonStyle(.petaloPrimary)
                    if let secondaryTitle, let secondaryAction {
                        Button(secondaryTitle, action: secondaryAction)
                            .buttonStyle(.petaloSecondary)
                            .foregroundStyle(mood.inkSoft)
                    }
                }
            }
        )
        .onAppear {
            if let onAppearAnalytics {
                AnalyticsService.shared.track(onAppearAnalytics)
            }
        }
    }
}

// MARK: - Hero illustration placeholder
//
// Until brand ships hand-locked illustrations (Brand §6.2 — never AI),
// the InfoScreen hero is a deterministic "petal arrangement" of three
// PetalMarks at varied angles + sizes. Replaces QUITTR's cartoon mascots
// with our hand-drawn signature. // TODO(art): swap for real assets per
// `docs/PRE_ENGINEERING_CHECKLIST.md` P1-3.

struct PetalArrangement: View {
    /// Visual variant — different compositions for different beats.
    enum Layout {
        case single        // one large petal, hero centerpiece
        case triad         // three petals fanned out
        case bouquet       // five petals clustered
        case growing       // one petal "blooming" from a tinted disk
    }

    let layout: Layout
    var tint: Color = PetaloColors.Bloom.peach
    var size: CGFloat = 180

    var body: some View {
        ZStack {
            switch layout {
            case .single:
                PetalMark(size: size, rotation: .degrees(4))
            case .triad:
                ZStack {
                    PetalMark(size: size * 0.85, rotation: .degrees(-14))
                        .offset(x: -size * 0.18, y: size * 0.04)
                    PetalMark(size: size * 0.6, rotation: .degrees(18))
                        .offset(x: size * 0.22, y: -size * 0.10)
                    PetalMark(size: size * 0.5, rotation: .degrees(-30))
                        .offset(x: size * 0.10, y: size * 0.20)
                        .opacity(0.85)
                }
            case .bouquet:
                ZStack {
                    ForEach(0..<5, id: \.self) { i in
                        let angle = Double(i) * 72.0 - 90
                        PetalMark(size: size * 0.55, rotation: .degrees(angle))
                            .offset(
                                x: cos(angle * .pi / 180) * size * 0.18,
                                y: sin(angle * .pi / 180) * size * 0.18
                            )
                            .opacity(0.92)
                    }
                    PetalMark(size: size * 0.45, rotation: .degrees(0))
                }
            case .growing:
                ZStack {
                    Circle()
                        .fill(tint.opacity(0.25))
                        .frame(width: size * 0.9, height: size * 0.9)
                    Circle()
                        .stroke(tint.opacity(0.5), lineWidth: 1)
                        .frame(width: size * 0.9, height: size * 0.9)
                    PetalMark(size: size * 0.55, rotation: .degrees(-6))
                        .offset(y: -size * 0.05)
                }
            }
        }
        .frame(height: size)
        .accessibilityHidden(true)
    }
}

#Preview("Info") {
    InfoScreen(
        mood: .midnightWarm,
        title: "Shedding peaks, then stops.",
        body: "Most postpartum hair loss peaks between **months 3 and 6**, then steadily slows. Regrowth is almost always **complete by month 12**.",
        primaryTitle: "Show me my timeline",
        primaryAction: {},
        secondaryTitle: "Learn more",
        secondaryAction: {},
        onBack: {},
        progress: ProgressDots(current: 1, total: 9),
        hero: { PetalArrangement(layout: .triad) }
    )
}

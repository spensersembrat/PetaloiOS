//
//  PreMessageScreen.swift
//  Petalo — Features / Onboarding (v2, screens 2–4 of 30)
//
//  The three "pre-message" interstitials between AnimatedLogo and Name.
//  Models Prayer Lock's empathy → fact → mission ladder, but rewritten for
//  postpartum hair recovery.
//
//      1. Empathy        rose mood,         PetalArrangement(.bouquet)
//      2. Universal fact peach mood,        stat callout
//      3. What we do     midnightWarm mood, triad arrangement
//
//  Each is its own InfoScreen with a tracked-once advance event. We
//  vary the mood per beat so the user feels three distinct moments, not
//  a slide deck. Each tap fires `petalTap` (primary) with a `softInhale`
//  background fade on appear so the screens "breathe".
//
//  Copy is em-dash-free per brand pass; uses periods/commas only.
//

import SwiftUI

/// One of the three pre-messages. Single source of truth for the copy +
/// mood + index, so OnboardingFlow can render any of them with a single
/// `PreMessageScreen(beat: .empathy)` style call.
enum PreMessageBeat: Int, CaseIterable, Identifiable {
    case empathy        // 1
    case universalFact  // 2
    case whatWeDo       // 3

    var id: Int { rawValue }

    var mood: BloomMood {
        switch self {
        case .empathy:       return .rose
        case .universalFact: return .peach
        case .whatWeDo:      return .midnightWarm
        }
    }

    /// 1-based index for analytics + accessibility.
    var index: Int { rawValue + 1 }

    var title: String {
        switch self {
        case .empathy:
            return "Postpartum shedding can feel like you're **disappearing in clumps**."
        case .universalFact:
            // Shortened May 2026 — the previous two-sentence title was
            // overflowing the InfoScreen text region under the big
            // stat badge and truncating at "...the proof the…". The
            // moved second sentence now opens the body below, where
            // it has room to breathe.
            return "**9 in 10 new moms** experience it."
        case .whatWeDo:
            return "Petalo turns your recovery into something you can **actually see**."
        }
    }

    var body: String? {
        switch self {
        case .empathy:
            return "You are not losing your hair forever. You're moving through one of the most documented hormonal shifts in medicine."
        case .universalFact:
            return "Most never see the proof their hair is coming back. It peaks around month three or four, then steadily slows. Almost always over by month twelve. The moms who track it through are the ones who stop dreading the brush."
        case .whatWeDo:
            return "One weekly photo. A ten second daily log. A timeline that quietly shows you what's changing."
        }
    }

    var primary: String {
        switch self {
        case .empathy:       return "Tell me more"
        case .universalFact: return "Okay, that helps"
        case .whatWeDo:      return "Show me how"
        }
    }
}

struct PreMessageScreen: View {

    let beat: PreMessageBeat
    let onContinue: () -> Void
    let onBack: () -> Void

    var body: some View {
        InfoScreen(
            mood: beat.mood,
            title: beat.title,
            body: beat.body,
            primaryTitle: beat.primary,
            primaryAction: {
                // Snappy transient — the long `softInhale` on appear
                // PLUS a `petalTap` on tap felt overcooked on these
                // three back-to-back screens. `petalTapSecondary` is
                // a single 0.30-intensity / 0.25-sharpness transient,
                // about 1/3 the duration of the AHAP `petalTap`.
                HapticEngine.shared.fire(.petalTapSecondary)
                AnalyticsService.shared.track(.onbPreMessageAdvanced(index: beat.index))
                onContinue()
            },
            onBack: onBack,
            progress: nil,
            hero: { hero }
        )
        // softInhale removed on appear (May 2026 feedback): the 0.80s
        // continuous wash on every screen + the tap haptic on every
        // advance compounded into "this screen is always vibrating."
        // The page transition itself reads as exhaling.
    }

    @ViewBuilder
    private var hero: some View {
        switch beat {
        case .empathy:
            PetalArrangement(layout: .bouquet,
                             tint: PetaloColors.Bloom.dustyRose,
                             size: 200)
        case .universalFact:
            statBadge
        case .whatWeDo:
            PetalArrangement(layout: .triad,
                             tint: PetaloColors.Bloom.peach,
                             size: 200)
        }
    }

    /// "9 / 10" stacked stat for the universal-fact beat. Big number,
    /// small denominator, no other ornament — the chart is the headline.
    /// The big numeral counts 0 → 9 over ~900ms then lands with a
    /// `heartbeat` haptic. The cadence is two soft thumps spaced 380ms
    /// apart — subconscious motherhood connection without registering
    /// as a "feature."
    private var statBadge: some View {
        StatBadgeNineInTen()
            .padding(.vertical, PetaloSpacing.md)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Nine out of ten new moms")
    }
}

/// Extracted into its own view so `@State` for the ticker lives where
/// it belongs and `PreMessageScreen` stays a simple router.
private struct StatBadgeNineInTen: View {
    @State private var displayedValue: Int = 0

    var body: some View {
        VStack(spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(displayedValue)")
                    .font(.system(size: 120, weight: .heavy, design: .serif))
                    .foregroundStyle(BloomMood.peach.ink)
                    // `.numericText()` animates the swap between digits
                    // with Apple's roller-style transition instead of a
                    // crossfade. Reads as "a number that's counting."
                    .contentTransition(.numericText())
                Text("/ 10")
                    .font(.system(size: 38, weight: .semibold, design: .serif))
                    .foregroundStyle(BloomMood.peach.inkSoft)
            }
            Text("NEW MOMS")
                .font(.system(.caption, design: .default).weight(.semibold))
                .tracking(2.0)
                .foregroundStyle(BloomMood.peach.inkSoft)
        }
        .task {
            await runTicker()
        }
    }

    private func runTicker() async {
        // Hold zero briefly so the user catches "started at nothing."
        try? await Task.sleep(nanoseconds: 250_000_000)
        for target in 1...9 {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                displayedValue = target
            }
            // Per-digit tick so each number is felt as it rolls past.
            // `pillTick` (intensity 0.55, sharpness 0.90) replaced the
            // earlier `cascadeTick` (0.22) after feedback that the
            // count was barely felt against the heartbeat finale.
            // The dry/sharp profile suits a counter clicking past;
            // 9 of them at 90ms apart is still well below fatigue
            // territory because each is a clean transient (no wash).
            HapticEngine.shared.fire(.pillTick)
            try? await Task.sleep(nanoseconds: 90_000_000) // ~90ms per digit
        }
        // Land. Heartbeat fires AFTER the final number settles so the
        // two soft thumps register as the stat's "weight."
        try? await Task.sleep(nanoseconds: 120_000_000)
        HapticEngine.shared.fire(.heartbeat)
    }
}

#Preview("Empathy") {
    PreMessageScreen(beat: .empathy, onContinue: {}, onBack: {})
}

#Preview("Universal fact") {
    PreMessageScreen(beat: .universalFact, onContinue: {}, onBack: {})
}

#Preview("What we do") {
    PreMessageScreen(beat: .whatWeDo, onContinue: {}, onBack: {})
}

//
//  BuildingPlanScreen.swift
//  Petalo — Features / Onboarding (v2 flow, screen 21 of 30)
//
//  The "wait, we're building something just for you" beat. v2 leans
//  into Prayer-Lock-style theater:
//
//      ┌─────────────────────────────────────┐
//      │   ★ #1 POSTPARTUM RECOVERY TRACKER  │ ← top badge
//      │                                     │
//      │     ◯ rotating bloom hero           │
//      │                                     │
//      │   Building your plan, Sam.          │
//      │   Hang tight, this takes a moment.  │
//      │                                     │
//      │   [progress bar 0 → 100%]           │
//      │                                     │
//      │   ✓ Analyzing shed pattern          │
//      │   ✓ Matching to cohort              │
//      │   ✓ Estimating regrowth window      │
//      │   ◯ Cross-referencing 200+ recoveries│
//      │   ◯ Calibrating curve               │
//      │   ◯ Personalizing nudges            │
//      │   ◯ Finalizing plan                 │
//      │                                     │
//      └─────────────────────────────────────┘
//
//  Dwell: ~8 s with a non-linear progress bar (slow start, hesitations).
//  Seven checkpoints fill in across the window with their own pill-tick
//  haptic so each beat is felt distinctly.
//
//  The earlier right→left testimonial drift strip at the bottom was
//  removed (May 2026) — it competed with the breathing hero + checkpoint
//  list for attention and made the screen feel busy. The quieter
//  composition lets the loading itself be the moment.
//

import SwiftUI
import Pow

struct BuildingPlanScreen: View {

    let store: OnboardingStore
    let onComplete: () -> Void

    /// Total dwell. v1 was 4 s; v2 lengthened to 8 s to absorb the extra
    /// checkpoints + testimonial drift without feeling rushed. Still
    /// short enough to A/B test against 6 / 7 / 9 once analytics ship.
    private let kDuration: Double = 8.0

    @State private var elapsed: Double = 0
    @State private var hasFiredAdvance = false

    /// Seven checkpoints. Each fraction is a non-linear knot point so the
    /// progress feels like real work (clusters of activity, then quiet
    /// stretches) instead of a stopwatch.
    private let checkpoints: [(label: String, fraction: Double)] = [
        ("Analyzing your shed pattern",           0.08),
        ("Matching to recovery cohort",           0.20),
        ("Estimating your regrowth window",       0.34),
        ("Cross-referencing 200+ recoveries",     0.52),
        ("Calibrating your weekly curve",         0.68),
        ("Personalizing your nudges",             0.85),
        ("Finalizing your plan",                  0.96),
    ]

    var body: some View {
        OnboardingScaffold(
            mood: .midnightWarm,
            showBack: false,
            progress: nil,
            content: {
                VStack(spacing: PetaloSpacing.lg) {
                    topBadge
                    rotatingGradientHero
                        .padding(.vertical, PetaloSpacing.sm)
                    headline
                    progressBar
                    checkpointList
                        .padding(.horizontal, PetaloSpacing.md)
                }
            },
            footer: {
                // No footer chrome — the checkpoint list does the work.
                // Empty hairline keeps OnboardingScaffold from collapsing
                // its bottom safe-area padding asymmetrically.
                Color.clear.frame(height: 1)
            }
        )
        .task { await runDwell() }
    }

    // MARK: - Top badge — "#1 …"

    private var topBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: "star.fill")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(PetaloColors.Bloom.gold)
            Text("#1 POSTPARTUM RECOVERY TRACKER")
                .font(.system(.caption2, design: .default).weight(.bold))
                .tracking(1.6)
                .foregroundStyle(PetaloColors.Bloom.gold)
        }
        .padding(.horizontal, PetaloSpacing.md)
        .padding(.vertical, 6)
        .background(
            Capsule().fill(PetaloColors.Bloom.gold.opacity(0.08))
        )
        .overlay(
            Capsule().stroke(PetaloColors.Bloom.gold.opacity(0.35), lineWidth: 1)
        )
    }

    // MARK: - Rotating gradient hero

    private var rotatingGradientHero: some View {
        // Qualified — our app declares its own `TimelineView` in
        // Features/Timeline, which would shadow SwiftUI's here otherwise.
        SwiftUI.TimelineView(.animation(minimumInterval: 1.0 / 30)) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            let angle = Angle.degrees((t.truncatingRemainder(dividingBy: 12) / 12) * 360)
            let breathing = 1.0 + 0.06 * sin(t * 0.8)

            ZStack {
                AngularGradient(
                    colors: [
                        PetaloColors.Bloom.peach,
                        PetaloColors.Bloom.dustyRose,
                        PetaloColors.Bloom.roseDeep,
                        PetaloColors.Bloom.sage,
                        PetaloColors.Bloom.gold.opacity(0.85),
                        PetaloColors.Bloom.peach,
                    ],
                    center: .center,
                    angle: angle
                )
                .frame(width: 200, height: 200)
                .blur(radius: 22)
                .scaleEffect(breathing)
                .mask(
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .frame(width: 180, height: 220)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                        .frame(width: 180, height: 220)
                )

                Circle()
                    .stroke(Color.white.opacity(0.85), lineWidth: 1)
                    .background(Circle().fill(Color.white.opacity(0.10)))
                    .frame(width: 52, height: 52)
                Text("PTL")
                    .font(.system(.caption, design: .default).weight(.bold))
                    .foregroundStyle(Color.white)
                    .tracking(1.2)
            }
        }
        .frame(height: 230)
        .accessibilityLabel("Building your plan")
    }

    // MARK: - Headline

    private var headline: some View {
        VStack(spacing: PetaloSpacing.xs) {
            Text(EmphasizedText.attributed("**Building your plan…**"))
                .font(PetaloTypography.Bloom.title(28))
                .foregroundStyle(BloomMood.midnightWarm.ink)
                .multilineTextAlignment(.center)

            Text(personalSubline)
                .font(PetaloTypography.Bloom.body(15))
                .foregroundStyle(BloomMood.midnightWarm.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, PetaloSpacing.md)
        }
    }

    private var personalSubline: String {
        if let name = store.normalizedFirstName {
            return "Hang tight, \(name). This is the one we built just for you."
        }
        return "Hang tight. This is the one we built just for you."
    }

    // MARK: - Non-linear progress bar

    /// Maps elapsed time to a non-linear visual progress. Slow at the
    /// start, a small hesitation around 40%, then steady to the end.
    /// Reads as "real computation" instead of a clean stopwatch.
    private var visualProgress: Double {
        let raw = min(1.0, elapsed / kDuration)
        // Two-segment ease: ease-out then a brief plateau then linear.
        if raw < 0.4 {
            let t = raw / 0.4
            return 0.3 * (1 - pow(1 - t, 2))   // fast early rise
        } else if raw < 0.55 {
            return 0.30 + (raw - 0.4) * 0.05    // plateau-ish
        } else {
            return 0.32 + (raw - 0.55) * (0.68 / 0.45)
        }
    }

    private var progressBar: some View {
        let percent = Int(visualProgress * 100)
        let isComplete = percent >= 100

        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.08))
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [PetaloColors.Bloom.gold, PetaloColors.Bloom.peach],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * CGFloat(visualProgress))
                    .animation(.easeOut(duration: 0.25), value: visualProgress)
            }
        }
        .frame(height: 8)
        .padding(.horizontal, PetaloSpacing.md)
        .overlay(alignment: .trailing) {
            // Percent badge. At 100% it lifts up with Pow.rise + a
            // gold tint so the user feels the loading actually paid
            // off, rather than the number rolling past 100 into
            // nothing. Pairs with the `.loadingPayoff` haptic fired
            // in runDwell().
            Text("\(percent)%")
                .font(.system(.caption2, design: .rounded).weight(.bold).monospacedDigit())
                .foregroundStyle(
                    isComplete
                        ? PetaloColors.Bloom.gold
                        : BloomMood.midnightWarm.inkSoft
                )
                .contentTransition(.numericText())
                .padding(.trailing, PetaloSpacing.md)
                .offset(y: 18)
                .scaleEffect(isComplete ? 1.18 : 1.0)
                .animation(
                    .spring(response: 0.45, dampingFraction: 0.6),
                    value: isComplete
                )
        }
        .padding(.bottom, PetaloSpacing.md)
    }

    // MARK: - Checkpoints

    private var checkpointList: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.xs) {
            ForEach(Array(checkpoints.enumerated()), id: \.offset) { _, item in
                let done = (elapsed / kDuration) >= item.fraction
                CheckpointRow(label: item.label, isDone: done)
            }
        }
    }

    // MARK: - Dwell driver

    private func runDwell() async {
        let frames = 80
        let stepDuration = kDuration / Double(frames)
        for i in 1...frames {
            try? await Task.sleep(nanoseconds: UInt64(stepDuration * 1_000_000_000))
            withAnimation(.easeOut(duration: 0.2)) {
                elapsed = Double(i) * stepDuration
            }
            for cp in checkpoints {
                let prev = elapsed - stepDuration
                if elapsed / kDuration >= cp.fraction,
                   prev / kDuration < cp.fraction {
                    // pillTick is distinct from shedTick — sharper, more
                    // mechanical, so building-plan beats don't blend
                    // into the daily-log haptic memory.
                    HapticEngine.shared.fire(.pillTick)
                }
            }
        }
        guard !hasFiredAdvance else { return }
        hasFiredAdvance = true
        // Final continuous build → transient cap. Longer + warmer than
        // a single petalBloom; pairs with the 100% badge lift so the
        // payoff is both seen and felt.
        HapticEngine.shared.fire(.loadingPayoff)
        // loadingPayoff is ~1.2s, so we wait long enough for it to play
        // its full continuous build before transitioning.
        try? await Task.sleep(nanoseconds: 900_000_000)
        onComplete()
    }
}

// MARK: - Checkpoint row

private struct CheckpointRow: View {
    let label: String
    let isDone: Bool

    var body: some View {
        HStack(spacing: PetaloSpacing.sm) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    .frame(width: 20, height: 20)
                Circle()
                    .fill(PetaloColors.Bloom.sage.opacity(0.9))
                    .frame(width: 20, height: 20)
                    .opacity(isDone ? 1 : 0)
                    .scaleEffect(isDone ? 1 : 0.5)
                    .animation(
                        .spring(response: 0.4, dampingFraction: 0.7),
                        value: isDone
                    )
                if isDone {
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Color.white)
                        // Each checkpoint bounces on completion. Tiny
                        // detail that pairs with the `pillTick` haptic
                        // fired in runDwell() for the same moment.
                        .symbolEffect(.bounce, value: isDone)
                        .transition(.scale.combined(with: .opacity))
                }
                // For "in-progress" checkpoints, show a subtle
                // variable-color sparkle so the user sees the row is
                // queued, not skipped. Only the most recent unfinished
                // row gets it, but for simplicity we apply to all
                // unfinished — the effect is so subtle it doesn't
                // visually overload.
                if !isDone {
                    // iOS 17 uses `.repeating` for unbounded
                    // looping; `.repeat(.continuous)` is iOS 18+.
                    Image(systemName: "circle")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundStyle(Color.white.opacity(0.35))
                        .symbolEffect(
                            .variableColor.iterative.reversing,
                            options: .repeating
                        )
                }
            }
            Text(label)
                .font(.system(.subheadline, design: .default))
                .foregroundStyle(isDone ? Color.white : Color.white.opacity(0.55))
                .animation(.easeOut(duration: 0.25), value: isDone)
            Spacer()
        }
    }
}

#Preview {
    BuildingPlanScreen(store: OnboardingStore(), onComplete: {})
}

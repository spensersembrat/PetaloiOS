//
//  FirstLogScreen.swift
//  Petalo — Features / Onboarding (v2, screen 24 of 30)
//
//  The "immediate value" beat. Prayer Lock's equivalent of "say a
//  pre-written prayer" — the user does the core habit once, in onboarding,
//  so they have a real win they can be congratulated for on the very
//  next screen.
//
//  Composition
//  -----------
//  We embed the EXACT `ShedTileRow` component used on Today. Same UI, same
//  haptics, same anchors. The store's `firstLog*` fields receive the
//  taps. Once the user picks a shedding value, the row collapses to its
//  logged summary AND a "Day 1 done" celebration overlay slides in
//  beneath it. The primary CTA flips from disabled "Pick a shedding
//  level" to enabled "I logged today" and fires `streakIgnite` on tap.
//
//  Why this isn't a real ShedLog write yet
//  ---------------------------------------
//  We only persist the SwiftData row when OnboardingFlow commits the
//  full profile at completion. This screen lives BEFORE the paywall —
//  if the user bails here, we don't leave a stray ShedLog with no
//  UserProfile to anchor to. The OnboardingStore mirrors the values
//  until commit.
//

import SwiftUI

struct FirstLogScreen: View {

    @Bindable var store: OnboardingStore
    let onContinue: () -> Void
    let onBack: () -> Void

    /// True once a shedding value has been set. Drives the primary CTA
    /// label/enabled-state.
    @State private var hasLoggedShed = false
    /// True once the streak badge has been revealed. Distinct from the
    /// gate above because the badge only fires after BOTH a shedding
    /// value AND a "anything else going on" chip are picked (May 2026
    /// feedback: revealing the streak after only the shed pick made
    /// the binary chips feel optional, even though they're a core part
    /// of the daily log habit).
    @State private var streakRevealed = false

    /// Drives the Day 2 / Day 3 future chips' staggered entrance. We
    /// hold them out for ~450ms after Day 1 lands so the user reads
    /// "Day 1 done." first, *then* sees the streak they're building
    /// toward populate the row.
    @State private var futureDaysVisible = false

    /// True when at least one binary chip is set (itch, stress, sleep,
    /// or the explicit "none" answer). The "none" pill counts because
    /// it's an active acknowledgement — the user is saying "I have
    /// nothing else to note today," which is meaningfully different
    /// from "I haven't looked at the chips yet."
    private var hasAnsweredBinary: Bool {
        store.firstLogItchActive
            || store.firstLogStressActive
            || store.firstLogSleepIssuesActive
            || store.firstLogNoneActive
    }

    /// Both halves of the log answered. Single source of truth for the
    /// streak reveal — checked in every place a toggle could land us
    /// in the "complete" state.
    private var hasFullyLogged: Bool {
        hasLoggedShed && hasAnsweredBinary
    }

    var body: some View {
        OnboardingScaffold(
            mood: .cream,
            onBack: onBack,
            progress: nil,
            content: {
                VStack(spacing: PetaloSpacing.lg) {
                    header
                    inlineLogCard
                    if streakRevealed {
                        streakBadge
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            },
            footer: {
                Button(action: handleContinue) {
                    Text(continueLabel)
                }
                .buttonStyle(.petaloPrimary)
                .disabled(!hasFullyLogged)
                .opacity(hasFullyLogged ? 1 : 0.6)
            }
        )
    }

    /// Two-stage label: once the user has picked a shed level, prompt
    /// them toward the second half of the log instead of dead-ending on
    /// "Pick a shedding level" forever.
    private var continueLabel: String {
        if hasFullyLogged { return "I logged today" }
        if hasLoggedShed  { return "Tap any that apply" }
        return "Pick a shedding level"
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: PetaloSpacing.xs) {
            Text(EmphasizedText.attributed(title))
                .font(PetaloTypography.Bloom.hero(28))
                .foregroundStyle(BloomMood.cream.ink)
                .multilineTextAlignment(.center)

            Text("Takes ten seconds. We'll do this together every day, and take one progress photo every week.")
                .font(.system(.body, design: .default))
                .foregroundStyle(BloomMood.cream.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, PetaloSpacing.sm)
        }
    }

    private var title: String {
        if let name = store.normalizedFirstName {
            return "Let's log day 1 right now, \(name)."
        }
        return "Let's log day 1 right now."
    }

    // MARK: - Inline log card

    /// Wraps the actual ShedTileRow with the store's first-log state.
    /// We build a temporary ShedLog from the store so the row reads
    /// values it doesn't otherwise know exist.
    private var inlineLogCard: some View {
        ShedTileRow(
            log: ephemeralLog,
            onShedSelect: { value in
                store.firstLogShedValue = value
                if !hasLoggedShed {
                    hasLoggedShed = true
                }
                maybeRevealStreak()
            },
            onBinaryToggle: { metric in
                // Mirror ShedLog.toggle's mutual-exclusion invariant —
                // affirming any symptom clears "none", and affirming
                // "none" clears the three symptom flags.
                switch metric {
                case .itch:
                    store.firstLogItchActive.toggle()
                    if store.firstLogItchActive { store.firstLogNoneActive = false }
                case .stress:
                    store.firstLogStressActive.toggle()
                    if store.firstLogStressActive { store.firstLogNoneActive = false }
                case .sleepIssues:
                    store.firstLogSleepIssuesActive.toggle()
                    if store.firstLogSleepIssuesActive { store.firstLogNoneActive = false }
                case .none:
                    store.firstLogNoneActive.toggle()
                    if store.firstLogNoneActive {
                        store.firstLogItchActive = false
                        store.firstLogStressActive = false
                        store.firstLogSleepIssuesActive = false
                    }
                }
                maybeRevealStreak()
            }
        )
        .padding(.horizontal, 0)
    }

    /// Builds a transient ShedLog mirroring the store's first-log state.
    /// Never inserted into a ModelContext — purely a UI source of truth
    /// for the embedded `ShedTileRow`. The real SwiftData write happens
    /// at OnboardingFlow.commitAndFinish.
    private var ephemeralLog: ShedLog? {
        guard hasLoggedShed || store.firstLogShedValue != nil
            || store.firstLogItchActive
            || store.firstLogStressActive
            || store.firstLogSleepIssuesActive
            || store.firstLogNoneActive
        else { return nil }
        return ShedLog(
            date: .now,
            value: store.firstLogShedValue,
            itchActive: store.firstLogItchActive,
            stressActive: store.firstLogStressActive,
            sleepIssuesActive: store.firstLogSleepIssuesActive,
            noneActive: store.firstLogNoneActive
        )
    }

    // MARK: - Streak reveal

    /// Idempotent — called from BOTH the shed picker and binary chip
    /// callbacks. Fires the streak badge the first moment both halves
    /// of the daily log are answered. Subsequent toggles (e.g. picking
    /// a different shedding tile, or toggling an extra symptom) leave
    /// the badge in place so the celebration doesn't yo-yo.
    private func maybeRevealStreak() {
        guard !streakRevealed, hasFullyLogged else { return }
        Task { @MainActor in
            // Light delay so the ShedTileRow's collapse animation and
            // the chip's bounce land before the badge swoops in. Felt
            // more deliberate than a simultaneous reveal.
            try? await Task.sleep(for: .milliseconds(280))
            HapticEngine.shared.fire(.streakIgnite)
            AnalyticsService.shared.track(.onbStreakIgnited)
            withAnimation(.spring(response: 0.55, dampingFraction: 0.7)) {
                streakRevealed = true
            }
            // Hold ~450ms so the user reads "Day 1 done." first, then
            // let the upcoming Day 2 / Day 3 chips populate so the
            // visible streak runway becomes a felt sequence rather
            // than an all-at-once layout shift. The chips' own
            // `.staggeredAppear` fires a `cascadeTick` per chip, so
            // we don't fire one here.
            try? await Task.sleep(for: .milliseconds(450))
            futureDaysVisible = true
        }
    }

    private var streakBadge: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            // Top row — celebratory text. The original layout put the
            // chips beside the text, which forced the future chips to
            // crowd the headline. Stacking lets the runway breathe
            // across the full width and gives the eye a top-down
            // read: "you did it" → "here's the week you're building."
            VStack(alignment: .leading, spacing: 2) {
                Text("Day 1 done.")
                    .font(.system(.headline, design: .default).weight(.semibold))
                    .foregroundStyle(BloomMood.cream.ink)
                Text("Your streak begins now.")
                    .font(.system(.subheadline, design: .default))
                    .foregroundStyle(BloomMood.cream.inkSoft)
            }

            // Week runway — Day 1 active, Days 2–7 upcoming. The
            // habit-loop research lean is that a *visible* runway of
            // the slots you're committing to fills better than a
            // single won streak — seeing the empty Days 2–7 is the
            // small forward-pulling tension that improves return-rate
            // for habit apps (see Hooked, Eyal 2014, on variable
            // anticipation). One week was chosen because it matches
            // the photo cadence the user just learned about, so the
            // runway implicitly maps to "by the time you take your
            // next photo, all 7 of these will be filled."
            weekRunway
        }
        .padding(PetaloSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PetaloColors.Bloom.cream.opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(PetaloColors.Bloom.gold.opacity(0.3), lineWidth: 1)
                )
        )
    }

    /// Seven-chip horizontal week strip. Day 1 anchors at the gold
    /// active size; Days 2–7 cascade in via `.staggeredAppear` once
    /// `futureDaysVisible` flips, each firing its own `cascadeTick`
    /// so the runway is also *felt* populating left-to-right.
    private var weekRunway: some View {
        HStack(spacing: 6) {
            streakDayCircle(number: "1", state: .active)
            if futureDaysVisible {
                ForEach(2...7, id: \.self) { day in
                    streakDayCircle(number: "\(day)", state: .upcoming)
                        .staggeredAppear(index: day - 2)
                }
            }
            Spacer(minLength: 0)
        }
        .animation(
            .spring(response: 0.5, dampingFraction: 0.85),
            value: futureDaysVisible
        )
    }

    /// Active = Day 1 today, upcoming = Day 2…7 in the future. Active
    /// is slightly larger (40pt) to anchor the runway as "you are
    /// here"; upcoming chips are 32pt so a full week fits comfortably
    /// across the badge even on the narrowest iPhone widths.
    private enum StreakDayState { case active, upcoming }

    @ViewBuilder
    private func streakDayCircle(number: String, state: StreakDayState) -> some View {
        switch state {
        case .active:
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [PetaloColors.Bloom.gold, PetaloColors.Bloom.peach],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 40, height: 40)
                Text(number)
                    .font(.system(.headline, design: .serif).weight(.bold))
                    .foregroundStyle(Color.white)
            }
            .accessibilityLabel("Day \(number), logged.")
        case .upcoming:
            ZStack {
                Circle()
                    .fill(BloomMood.cream.ink.opacity(0.06))
                    .frame(width: 32, height: 32)
                Circle()
                    .stroke(BloomMood.cream.ink.opacity(0.18),
                            style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    .frame(width: 32, height: 32)
                Text(number)
                    .font(.system(.footnote, design: .serif).weight(.semibold))
                    .foregroundStyle(BloomMood.cream.ink.opacity(0.35))
            }
            .accessibilityLabel("Day \(number), upcoming.")
        }
    }

    // MARK: - Continue

    private func handleContinue() {
        guard hasFullyLogged, let value = store.firstLogShedValue else { return }
        HapticEngine.shared.fire(.petalBloom)
        AnalyticsService.shared.track(.onbFirstLogSaved(value: value))
        onContinue()
    }
}

#Preview {
    FirstLogScreen(store: OnboardingStore(), onContinue: {}, onBack: {})
}

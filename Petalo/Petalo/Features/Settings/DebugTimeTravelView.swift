//
//  DebugTimeTravelView.swift
//  Petalo — Features / Settings (DEBUG ONLY)
//
//  Fast-forward / rewind the user's recovery clock so we can verify every
//  time-anchored surface (Today phase label, recovery curve, milestone
//  unlocks, weekly photo cadence, FAB visibility, stat tiles, etc.) without
//  waiting weeks for real time to pass.
//
//  How it works
//  ------------
//  Everything time-anchored in the app reads "now" through `AppClock.now`,
//  which layers a DEBUG-only day offset on top of `Date.now`. The shift
//  buttons here mutate `Defaults[.debugDayOffsetDays]`, which:
//
//    • Moves the virtual `now` forward by N days everywhere it's read
//      (TodayView's date eyebrow + picker + curve, milestone unlocks,
//      TimelineShedHistoryCard's `today`-relative bucketing, etc.).
//    • Re-keys ShedLog inserts/lookups via `AppClock.startOfToday`, so
//      "advance +1 day" then logging produces a fresh row for the new
//      virtual day instead of overwriting yesterday's.
//
//  The user's actual `signupDate` stays put (it represents their real-world
//  signup moment); the curve calculator computes `(AppClock.now - signupDate)`
//  on every read, so the recovery week tracks the virtual clock automatically.
//
//  We also expose:
//   • Quick milestone seeders (m1…m6) so the MilestoneTodayCard / Today
//     unlock-banner code paths can be exercised on demand.
//   • A "Re-seed photos for current week" action that purges PhotoAssets and
//     re-runs DebugSeeder so the timeline grid reflects the new "now."
//   • Reset, which restores signupDate to "today minus weeksPostpartumAtSignup
//     weeks" so currentRecoveryWeek lands back at the original postpartum
//     week.
//
//  Strictly #if DEBUG — the entire file is gated below and never ships.
//

#if DEBUG

import SwiftUI
import SwiftData
import Defaults

struct DebugTimeTravelView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \UserProfile.signupDate, order: .reverse)
    private var profiles: [UserProfile]

    @Query private var photos: [PhotoAsset]
    @Query private var shedLogs: [ShedLog]
    @Query private var milestones: [Milestone]

    @State private var jumpToWeekText: String = ""
    @State private var lastAction: String?
    @State private var showRestartOnboardingConfirm = false

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        Form {
            stateSection
            shiftSection
            jumpSection
            milestonesSection
            dataSection
            resetSection
            if let lastAction {
                Section {
                    Text(lastAction)
                        .font(.system(.footnote, design: .monospaced))
                        .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                }
            }
        }
        .navigationTitle("Time travel")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
        .alert("Restart onboarding?", isPresented: $showRestartOnboardingConfirm) {
            Button("Cancel", role: .cancel) { }
            Button("Restart", role: .destructive) { restartOnboarding() }
        } message: {
            Text("Wipes your profile, photos, shed logs, milestones, and the iCloud-sync prompt state. You'll land back on the welcome screen.")
        }
    }

    // MARK: - Sections

    private var stateSection: some View {
        Section("Where we are") {
            LabeledContent("Current week", value: "\(currentWeek)")
            LabeledContent("Phase", value: curve?.phaseLabel ?? "—")
            LabeledContent("Signup date", value: profile.map { dateString($0.signupDate) } ?? "—")
            LabeledContent("Weeks PP at signup", value: profile.map { "\($0.weeksPostpartumAtSignup)" } ?? "—")
            LabeledContent("Virtual today", value: dateString(AppClock.now))
            LabeledContent("Day offset", value: offsetLabel)
            if let curve {
                LabeledContent("Stabilization @ week", value: "\(curve.stabilizationWeek)")
                LabeledContent("Regrowth @ week", value: "\(curve.regrowthWeek)")
            }
        }
    }

    /// Pretty-prints the persisted offset so it's obvious at a glance
    /// whether the clock is parked +14d into the future, etc.
    private var offsetLabel: String {
        let n = Defaults[.debugDayOffsetDays]
        if n == 0 { return "today" }
        return n > 0 ? "+\(n) day(s)" : "\(n) day(s)"
    }

    private var shiftSection: some View {
        Section("Shift clock") {
            HStack {
                button("-1 wk", systemImage: "chevron.left.2") { shift(days: -7) }
                button("-1 day", systemImage: "chevron.left") { shift(days: -1) }
                Spacer()
                button("+1 day", systemImage: "chevron.right") { shift(days: 1) }
                button("+1 wk", systemImage: "chevron.right.2") { shift(days: 7) }
            }
            .buttonStyle(.bordered)
            .tint(PetaloColors.Quiet.accent)

            HStack {
                button("+2 wk", systemImage: "forward") { shift(days: 14) }
                Spacer()
                button("+4 wk", systemImage: "forward.fill") { shift(days: 28) }
                Spacer()
                button("+8 wk", systemImage: "forward.end.fill") { shift(days: 56) }
            }
            .buttonStyle(.bordered)
            .tint(PetaloColors.Quiet.accent)
        }
    }

    private var jumpSection: some View {
        Section("Jump to specific week") {
            HStack {
                TextField("e.g. 24", text: $jumpToWeekText)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                Button("Jump") {
                    if let target = Int(jumpToWeekText.trimmingCharacters(in: .whitespaces)),
                       target >= 1, target <= 60 {
                        jump(toWeek: target)
                        jumpToWeekText = ""
                    } else {
                        lastAction = "Invalid week. Use 1…60."
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(PetaloColors.Quiet.accent)
            }
            Text("Range 1–60. Sets signupDate so currentRecoveryWeek == target.")
                .font(.footnote)
                .foregroundStyle(PetaloColors.Quiet.labelSecondary)
        }
    }

    private var milestonesSection: some View {
        Section("Unlock milestones") {
            Text("Seeds an unlocked-but-unviewed milestone so the Today milestone card surfaces. Tap a second time to clear.")
                .font(.footnote)
                .foregroundStyle(PetaloColors.Quiet.labelSecondary)
            ForEach(MilestoneID.allCases) { id in
                Button {
                    toggleMilestone(id)
                } label: {
                    HStack {
                        Image(systemName: milestoneIsUnlocked(id) ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(milestoneIsUnlocked(id) ? PetaloColors.Quiet.sage : PetaloColors.Quiet.labelSecondary)
                        Text(milestoneLabel(id))
                        Spacer()
                        Text(milestoneIsUnlocked(id) ? "unlocked" : "locked")
                            .font(.footnote)
                            .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                    }
                }
                .buttonStyle(.plain)
            }
            Button(role: .destructive) {
                clearAllMilestones()
            } label: {
                Label("Clear all milestones", systemImage: "trash")
            }
        }
    }

    private var dataSection: some View {
        Section("Synthetic data") {
            LabeledContent("Photos", value: "\(photos.count)")
            LabeledContent("Shed logs", value: "\(shedLogs.count)")
            LabeledContent("Today logged?", value: todayLog == nil ? "no" : "yes")
            Button {
                reseedAll()
            } label: {
                Label("Re-seed photos + shed logs", systemImage: "arrow.clockwise")
            }
            // Targeted unlock for the Timeline shed-history chart. The
            // chart gates on ≥7 distinct logged days (see
            // TimelineShedHistoryCard.unlockThreshold); without this
            // shortcut the only way to flip from "locked" → "unlocked"
            // is to manually tap seven daily picks, which is annoying
            // in QA.
            Button {
                fillSevenDaysOfLogs()
            } label: {
                Label("Fill 7+ days of logging", systemImage: "chart.line.uptrend.xyaxis")
            }
            // Day-level reset: blow away just today's row so the Today
            // picker re-expands from blank, without touching the rest
            // of the chart history. Use this to re-test the
            // unlogged→logged→collapsed transition repeatedly without
            // also resetting the chart's locked/unlocked state.
            Button(role: .destructive) {
                resetTodayLog()
            } label: {
                Label("Reset today's log", systemImage: "arrow.counterclockwise")
            }
            // Chart-level reset: every shed log goes. The Timeline +
            // Today shed-history chart falls back to the blurred
            // synthetic preview + "0 of 7 days" pip. Separate from
            // "Reset today's log" because clearing today alone
            // shouldn't relock the chart if the user wanted to keep
            // their week of history.
            Button(role: .destructive) {
                resetLogChart()
            } label: {
                Label("Reset log chart (clears all)", systemImage: "chart.line.downtrend.xyaxis")
            }
            Button(role: .destructive) {
                clearPhotos()
            } label: {
                Label("Delete all photos", systemImage: "photo.stack")
            }
        }
    }

    private var resetSection: some View {
        Section {
            Button(role: .destructive) {
                resetSignup()
            } label: {
                Label("Reset signup to baseline", systemImage: "arrow.uturn.backward")
            }
            Button {
                resetExampleCard()
            } label: {
                Label("Reset 'See an example' card", systemImage: "eye.arrow.up.right")
            }
            Button(role: .destructive) {
                showRestartOnboardingConfirm = true
            } label: {
                Label("Restart onboarding", systemImage: "arrow.counterclockwise.circle")
            }
        }
    }

    // MARK: - Computed

    private var currentWeek: Int {
        guard let profile else { return 0 }
        return RecoveryCurveCalculator.currentRecoveryWeek(for: profile)
    }

    private var curve: PersonalizedRecoveryCurve? {
        profile.map { RecoveryCurveCalculator.curve(for: $0) }
    }

    // MARK: - Actions

    /// Advance/rewind the virtual clock by `days`. Mutates only the
    /// `AppClock` offset — `signupDate` stays fixed because it
    /// represents the user's real-world signup moment. The curve
    /// calculator reads `AppClock.now - signupDate` so the recovery
    /// week tracks the offset automatically.
    private func shift(days: Int) {
        guard let profile else { return }
        Defaults[.debugDayOffsetDays] += days
        // Stamp the day offset into lastAction *after* the bump so the
        // displayed week reflects the new clock.
        let week = RecoveryCurveCalculator.currentRecoveryWeek(for: profile)
        lastAction = "Shifted \(days >= 0 ? "+" : "")\(days) day(s) → now at week \(week)"
    }

    /// Land exactly at `targetWeek` by computing the day offset
    /// required given the real signup anchor. Two paths:
    ///   • `target >= weeksPostpartumAtSignup`: bump offset forward
    ///     by `(target - currentRealWeek) * 7` days.
    ///   • `target < weeksPostpartumAtSignup`: we can't go backwards
    ///     past the clamp without mutating the user's real
    ///     weeksPostpartumAtSignup, so we lower that, reset the
    ///     offset, and reset signupDate to actual today.
    private func jump(toWeek targetWeek: Int) {
        guard let profile else { return }
        if targetWeek < profile.weeksPostpartumAtSignup {
            profile.weeksPostpartumAtSignup = targetWeek
            profile.signupDate = Date.now
            Defaults[.debugDayOffsetDays] = 0
        } else {
            // (target - weeksPP) weeks since the *real* signup date.
            // Compute the days from real today to where we need
            // AppClock.now to land, then store that as the offset.
            let realToday = Date.now
            let daysSinceRealSignup = Calendar.current.dateComponents(
                [.day], from: profile.signupDate, to: realToday
            ).day ?? 0
            let neededDaysSinceSignup = (targetWeek - profile.weeksPostpartumAtSignup) * 7
            Defaults[.debugDayOffsetDays] = neededDaysSinceSignup - daysSinceRealSignup
        }
        try? modelContext.save()
        lastAction = "Jumped → week \(RecoveryCurveCalculator.currentRecoveryWeek(for: profile))"
    }

    /// Restore the user's real-world clock anchor and clear any
    /// debug offset so AppClock.now == Date.now and the recovery week
    /// matches `weeksPostpartumAtSignup`.
    private func resetSignup() {
        guard let profile else { return }
        profile.signupDate = Calendar.current.startOfDay(for: .now)
        Defaults[.debugDayOffsetDays] = 0
        try? modelContext.save()
        lastAction = "Reset to baseline (week \(RecoveryCurveCalculator.currentRecoveryWeek(for: profile)))"
    }

    /// Flips the persisted dismissal back to `false` so the Timeline
    /// "See an example" card re-appears on next Timeline open. Only
    /// way to bring it back after a real-user dismiss.
    private func resetExampleCard() {
        Defaults[.timelineExampleDismissed] = false
        lastAction = "Timeline example card re-armed"
    }

    /// Full-app reset back to onboarding. Order matters:
    ///  1. Wipe SwiftData so the OnboardingFlow doesn't find a stale
    ///     UserProfile and short-circuit any of its quiz screens.
    ///  2. Clear every Defaults flag that gates a one-shot surface, so
    ///     the user genuinely sees the *new-install* experience and not
    ///     a half-flagged hybrid.
    ///  3. Dismiss this sheet so the AppRouter swap below isn't covered.
    ///  4. Post the notification AppRouter listens for — it resets
    ///     `route = .splash` and the bootRoute reducer re-runs with the
    ///     freshly-false `hasCompletedOnboarding` and lands on
    ///     `.onboarding`.
    ///
    /// Note we wipe BEFORE dismiss/post — if AppRouter re-routes first,
    /// OnboardingFlow could read an in-flight model state. Sync-write
    /// to SwiftData + Defaults completes before the notification fires.
    private func restartOnboarding() {
        // 1. SwiftData wipe — profiles, photos, shed logs, milestones.
        if let profile { modelContext.delete(profile) }
        for p in photos { modelContext.delete(p) }
        for s in shedLogs { modelContext.delete(s) }
        for m in milestones { modelContext.delete(m) }
        try? modelContext.save()

        // 2. Defaults reset — every one-shot flag in the codebase.
        Defaults[.hasCompletedOnboarding] = false
        Defaults[.timelineExampleDismissed] = false
        Defaults[.iCloudSyncPromptShown] = false
        Defaults[.iCloudSyncEnabled] = false
        Defaults[.coldLaunchCount] = 0
        Defaults[.photoReminderEnabled] = false
        Defaults[.photoReminderPromptShown] = false
        Defaults[.debugDayOffsetDays] = 0

        lastAction = "Restarting onboarding…"

        // 3 + 4. Dismiss, then post — dispatched on the next runloop
        // so SwiftUI commits the dismissal before AppRouter rebuilds.
        dismiss()
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .petaloRestartOnboarding, object: nil)
        }
    }

    private func reseedAll() {
        guard let profile else { return }
        clearPhotos(silent: true)
        clearShedLogs(silent: true)
        DebugSeeder.seed(in: modelContext, profile: profile)
        try? modelContext.save()
        lastAction = "Re-seeded synthetic data for week \(currentWeek)"
    }

    private func clearPhotos(silent: Bool = false) {
        for p in photos { modelContext.delete(p) }
        try? modelContext.save()
        if !silent { lastAction = "Deleted \(photos.count) photo(s)" }
    }

    private func clearShedLogs(silent: Bool = false) {
        for s in shedLogs { modelContext.delete(s) }
        try? modelContext.save()
        if !silent { lastAction = "Deleted \(shedLogs.count) shed log(s)" }
    }

    /// Today's ShedLog row, if it exists. Used by the status line in
    /// `dataSection` and by `resetTodayLog` so we don't have to
    /// re-derive `startOfDay(.now)` in two places. Keyed on
    /// `AppClock.startOfToday` so the row referenced here matches
    /// whatever virtual day the rest of the app is operating in.
    private var todayLog: ShedLog? {
        shedLogs.first(where: { $0.date == AppClock.startOfToday })
    }

    /// Clears just today's ShedLog row. The Today picker re-expands
    /// on the next render because `ShedTileRow.onChange(of: log?.value)`
    /// flips `isExpanded` back to true when the row disappears.
    /// No-op (with a helpful lastAction) when today wasn't logged.
    private func resetTodayLog() {
        guard let row = todayLog else {
            lastAction = "Today wasn't logged — nothing to reset"
            return
        }
        modelContext.delete(row)
        try? modelContext.save()
        lastAction = "Reset today's log · picker re-expands"
    }

    /// Wipes every ShedLog. Drops the Today + Timeline chart back to
    /// the locked synthetic-preview state and the unlock pip to
    /// "0 of 7 days". Photos, profile, milestones untouched.
    private func resetLogChart() {
        let count = shedLogs.count
        for s in shedLogs { modelContext.delete(s) }
        try? modelContext.save()
        lastAction = "Reset log chart · deleted \(count) row(s), chart relocked"
    }

    /// Seeds 9 distinct days of logs (today + last 8) so the Timeline
    /// chart immediately crosses its 7-day unlock threshold with margin.
    /// Idempotent — overwrites any existing log for those dates instead
    /// of inserting a duplicate (ShedLog.date is `@Attribute(.unique)`,
    /// so a naive insert would crash on save).
    ///
    /// Seeds shedding 1–5 + the three binary symptom flags so the
    /// collapsed Today summary chip shows a representative mix of
    /// active/inactive symptoms. Heavy-shed days roughly co-occur with
    /// stress/sleep flags so QA can see the intended correlation.
    private func fillSevenDaysOfLogs() {
        let calendar = Calendar.current
        let today = AppClock.startOfToday
        // (shed, itch, stress, sleep) per day, offset 0 → 8.
        // Booleans use 0/1 in the literal for compactness.
        let shapes: [(shed: Int, itch: Bool, stress: Bool, sleep: Bool)] = [
            (3, false, true,  true),   // today
            (4, true,  true,  true),
            (5, true,  true,  true),
            (5, true,  true,  false),
            (4, false, true,  false),
            (3, false, false, false),
            (3, true,  false, true),
            (2, false, false, false),
            (2, false, true,  false),
        ]
        var written = 0
        for (offset, shape) in shapes.enumerated() {
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            if let existing = shedLogs.first(where: { $0.date == date }) {
                existing.value             = shape.shed
                existing.itchActive        = shape.itch
                existing.stressActive      = shape.stress
                existing.sleepIssuesActive = shape.sleep
            } else {
                modelContext.insert(ShedLog(
                    date: date,
                    value: shape.shed,
                    itchActive: shape.itch,
                    stressActive: shape.stress,
                    sleepIssuesActive: shape.sleep
                ))
            }
            written += 1
        }
        try? modelContext.save()
        lastAction = "Filled \(written) days · chart unlocked"
    }

    private func toggleMilestone(_ id: MilestoneID) {
        if let existing = milestones.first(where: { $0.id == id }) {
            modelContext.delete(existing)
            lastAction = "Cleared \(id.rawValue)"
        } else {
            let m = Milestone(id: id, unlockedAt: .now, viewedAt: nil)
            modelContext.insert(m)
            lastAction = "Unlocked \(id.rawValue)"
        }
        try? modelContext.save()
    }

    private func clearAllMilestones() {
        for m in milestones { modelContext.delete(m) }
        try? modelContext.save()
        lastAction = "Cleared all milestones"
    }

    // MARK: - Helpers

    private func milestoneIsUnlocked(_ id: MilestoneID) -> Bool {
        milestones.contains(where: { $0.id == id && $0.unlockedAt != nil })
    }

    private func milestoneLabel(_ id: MilestoneID) -> String {
        switch id {
        case .m1FirstPhoto:   return "M1 · First photo"
        case .m2OneWeekDown:  return "M2 · One week down"
        case .m3MonthOfYou:   return "M3 · A month of you"
        case .m4PastThePeak:  return "M4 · Past the peak"
        case .m5SlowingDown:  return "M5 · Slowing down"
        case .m6ComingBack:   return "M6 · Coming back"
        }
    }

    private func dateString(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f.string(from: date)
    }

    @ViewBuilder
    private func button(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .labelStyle(.titleAndIcon)
                .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Preview

#Preview {
    let container = PersistenceController.makeInMemoryContainer()
    let ctx = container.mainContext
    let profile = UserProfile(
        firstName: "Spenser",
        signupDate: Calendar.current.date(byAdding: .weekOfYear, value: -10, to: .now)!,
        weeksPostpartumAtSignup: 6,
        factors: [.breastfeeding],
        hairTexture: .wavy,
        hairDensity: .medium,
        baselineShedScore: 3
    )
    ctx.insert(profile)
    try? ctx.save()
    return NavigationStack { DebugTimeTravelView() }
        .modelContainer(container)
}

#endif

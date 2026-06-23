//
//  TodayView.swift
//  Petalo — Features / Today (S-TD-01)
//
//  The calmest screen in the app. Premium, warm, no system list rows.
//
//  Layout (top to bottom):
//   1. NavigationStack large-title header "Today" + gear (Settings).
//   2. Personalized monogram / date eyebrow.
//   3. **TodayHeroPlanCard** — the dominant artifact. Tap → RecoveryDetailView.
//   4. Active milestone card (only if a milestone unlocked in past 7 days).
//   5. Daily shed log inline (ShedTileRow).
//   6. This week's photo card (WeekPhotoCardLarge).
//   7. Learn nudge (LearnNudgeCard).
//
//  No active subscription? `EntitlementEnvironment` upstream handles routing
//  to paywall before this view ever appears. We assume entitled here.
//
//  Source of truth: docs/FLOWS_AND_SCREENS.md §10. Cadence: weekly photo,
//  daily optional log (Flows §6 + §7).
//

import SwiftUI
import SwiftData
import Defaults

struct TodayView: View {

    @Environment(\.modelContext) private var modelContext

    /// Cross-tab nav, injected by TabRoot. Optional so previews that
    /// instantiate TodayView outside a TabRoot don't crash — the
    /// "View suggestions" button just no-ops in that case.
    @Environment(TabNavigator.self) private var tabNavigator: TabNavigator?

    @Query(sort: \UserProfile.signupDate, order: .reverse)
    private var profiles: [UserProfile]

    @Query private var shedLogs: [ShedLog]
    @Query private var photos: [PhotoAsset]
    @Query private var milestones: [Milestone]

    @State private var showSettings = false
    @State private var showPhotoCapture = false
    @State private var showPhotoReminderSheet = false
    /// Trend recommendation → Learn article, presented as a sheet so the
    /// user pops back to the same chart they were reading about.
    @State private var trendRecommendationArticle: LearnModule?
    /// Drives `.navigationDestination(item:)` for the milestone-tap →
    /// RecoveryDetailView push. Setting this from the MilestoneTodayCard
    /// callback is how we trigger nav without wrapping the whole card in
    /// a NavigationLink (which would over-broaden the tap target).
    @State private var milestoneDestination: MilestoneID?
    #if DEBUG
    @State private var showDebugTimeTravel = false
    #endif

    /// Local mirror of `Defaults[.photoReminderEnabled] || Defaults[.photoReminderPromptShown]`.
    /// We can't rely on @Default's cross-sheet observation to re-render the
    /// parent body when the sheet OR a sibling button flips a Defaults key,
    /// so we own the boolean here and resync from Defaults at every
    /// `onAppear` + after the sheet dismisses + after the inline "Not now"
    /// dismiss. Source of truth is still UserDefaults; this is just a
    /// reactive cache.
    @State private var reminderNudgeHidden: Bool = (
        Defaults[.photoReminderEnabled] || Defaults[.photoReminderPromptShown]
    )

    /// Subscribed to so the body recomputes whenever DebugTimeTravelView
    /// shifts the virtual clock. We don't read it directly anywhere
    /// (everything goes through `AppClock.now`) — it's a tripwire that
    /// re-evaluates `now`, `todaysLog`, the curve, etc. as a unit when
    /// the offset changes underneath us.
    @Default(.debugDayOffsetDays) private var debugDayOffsetDays

    /// Product-meaningful "now" routed through `AppClock` so DEBUG
    /// time-travel shifts the entire view in lockstep (picker, curve,
    /// chart, milestone window). In release this is always `Date.now`.
    /// Computed (not @State) so each body recomputation — including
    /// the one triggered by `debugDayOffsetDays` changing above —
    /// picks up the current value without us hand-resyncing.
    private var now: Date { AppClock.now }

    var body: some View {
        PetaloHeaderScrollView("Today") {
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 20, weight: .regular))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(PetaloColors.Bloom.inkSoft)
            }
            .accessibilityLabel("Settings")
        } content: {
            // Each top-level card cascades in via `.cardEntrance(index:)`
            // so opening the Today tab reads as the page settling into
            // place. Indexes are assigned in top-to-bottom visual
            // order — conditional cards (milestone, suggestions,
            // reminder nudge) reuse fixed slot indexes so the cascade
            // cadence stays consistent regardless of which optional
            // cards happen to be visible this session.
            VStack(spacing: PetaloSpacing.lg) {
                dateEyebrow
                    .cardEntrance(index: 0)
                heroCard
                    .cardEntrance(index: 1)
                if let unlock = activeMilestoneUnlock {
                    MilestoneTodayCard(milestone: unlock.id) {
                        handleMilestoneOpen(unlock)
                    }
                    .cardEntrance(index: 2)
                }
                ShedTileRow(
                    log: todaysLog,
                    onShedSelect: handleShedSelect,
                    onBinaryToggle: handleBinaryToggle
                )
                .cardEntrance(index: 3)
                // Streak celebration — appears once today's log is
                // *complete* (a shedding number AND a symptom pill, exactly
                // like the onboarding "Day 1 done." reveal), with the real
                // consecutive-day count.
                if isComplete(todaysLog) {
                    StreakBadgeCard(streak: loggedStreak)
                        .cardEntrance(index: 4)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
                // Trend follows the picker so the user's logging context
                // (today's tile + cumulative shape) lives as a single
                // block. Auto-blurs to a locked teaser until they've
                // crossed the 7-day threshold — see
                // TimelineShedHistoryCard for the unlock rules.
                TimelineShedHistoryCard(logs: shedLogs)
                    .cardEntrance(index: 4)

                // Trend recommendation lives directly below the chart on
                // the homepage (not on Timeline) — the user reads "here's
                // your trend" → "here's what we'd say about it" as one
                // beat. Only renders once the trendline has produced a
                // recommendation (≥ 7 logged shedding days + recent data).
                if let recommendation = currentRecommendation {
                    TrendRecommendationCard(
                        recommendation: recommendation,
                        onOpenArticle: { trendRecommendationArticle = $0 }
                    )
                    .cardEntrance(index: 5)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }

                if shouldShowReminderNudge {
                    PhotoReminderNudgeCard(
                        onSetUp:   handleReminderSetUp,
                        onDismiss: handleReminderDismiss
                    )
                    .cardEntrance(index: 5)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
                WeekPhotoCardLarge(
                    currentWeek: currentWeek,
                    latestPhotoThisWeek: latestPhotoThisWeek,
                    onTakePhoto: handleTakePhoto,
                    onOpenTimeline: handleOpenTimeline
                )
                .cardEntrance(index: 6)
                learnNudgeBlock
                    .cardEntrance(index: 6)
                footerSpacer
            }
            .padding(.horizontal, PetaloSpacing.screenHorizontal)
            .padding(.top, PetaloSpacing.xs)
            .padding(.bottom, PetaloSpacing.lg)
        }
        .background(pageBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showSettings) {
            SettingsRootView()
        }
        .fullScreenCover(isPresented: $showPhotoCapture) {
            PhotoCaptureCoordinator(week: currentWeek, angle: .front)
        }
        .sheet(isPresented: $showPhotoReminderSheet, onDismiss: syncReminderNudgeVisibility) {
            PhotoReminderSheet(source: .todayNudge)
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
        }
        .sheet(item: $trendRecommendationArticle) { module in
            NavigationStack {
                LearnArticleView(module: module)
            }
        }
        // Today's NavigationStack owns the article destination so the daily
        // Learn highlight pushes the SAME reader the Learn tab uses (no
        // parallel copy of the article body).
        .navigationDestination(for: LearnModule.self) { module in
            LearnArticleView(module: module)
        }
        // Milestone tap → recovery detail. Same destination the hero
        // card pushes, so the unlock has a concrete payoff (the curve
        // visibly confirms whatever the milestone just claimed).
        .navigationDestination(item: $milestoneDestination) { _ in
            RecoveryDetailView(
                curve: curve,
                firstName: profile?.firstName,
                signupDate: profile?.signupDate ?? now
            )
        }
        #if DEBUG
        .sheet(isPresented: $showDebugTimeTravel) {
            if PetaloDebugTools.showsInAppControls {
                NavigationStack { DebugTimeTravelView() }
            }
        }
        #endif
        .onAppear {
            AnalyticsService.shared.track(.todayViewed)
            syncReminderNudgeVisibility()
            Task { @MainActor in
                // Tech §9 — refresh the weekly photo reminder on every Today
                // open. The helper is a no-op if the user hasn't opted in
                // OR if the OS hasn't granted permission, so this is safe to
                // call unconditionally and won't accidentally bait the prompt.
                await NotificationScheduler.shared.syncWeeklyPhotoReminderFromDefaults()
            }
            #if DEBUG
            let args = CommandLine.arguments
            // -PetaloAutoOpenPhotoCapture → present the PhotoCaptureCoordinator
            //   on appear so we can verify the camera permission flow without
            //   needing to surface the "Take it" button (which is hidden once
            //   this week's photo exists).
            if args.contains("-PetaloAutoOpenPhotoCapture") {
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(400))
                    showPhotoCapture = true
                }
            }
            // -PetaloAutoOpenTimeTravel → present the DebugTimeTravelView
            //   directly so we can verify the time-travel debug tool.
            if PetaloDebugTools.showsInAppControls,
               args.contains("-PetaloAutoOpenTimeTravel") {
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(400))
                    showDebugTimeTravel = true
                }
            }
            #endif
        }
    }

    // MARK: - Page background

    private var pageBackground: some View {
        ZStack {
            PetaloColors.Quiet.background
            // Warm peach halo behind the hero card.
            RadialGradient(
                colors: [PetaloColors.Bloom.peach.opacity(0.55), .clear],
                center: .init(x: 0.5, y: 0.10),
                startRadius: 0,
                endRadius: 360
            )
            // Quiet sage anchor at the bottom.
            RadialGradient(
                colors: [PetaloColors.Bloom.sageMist.opacity(0.30), .clear],
                center: .init(x: 0.1, y: 1.0),
                startRadius: 0,
                endRadius: 360
            )
        }
    }

    // MARK: - Pieces

    private var dateEyebrow: some View {
        HStack(spacing: PetaloSpacing.xs) {
            Text(dateString.uppercased())
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(1.2)
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
            Spacer()
            PetalMark(size: 18, rotation: .degrees(-6))
                .opacity(0.6)
        }
        .padding(.top, PetaloSpacing.xs)
    }

    private var heroCard: some View {
        NavigationLink {
            RecoveryDetailView(
                curve: curve,
                firstName: profile?.firstName,
                signupDate: profile?.signupDate ?? now
            )
        } label: {
            TodayHeroPlanCard(
                greetingName: profile?.firstName,
                curve: curve,
                monogram: monogram
            )
        }
        .buttonStyle(.plain)
        .simultaneousGesture(TapGesture().onEnded {
            HapticEngine.shared.fire(.petalTap)
            AnalyticsService.shared.track(.todayCardTapped(cardID: "hero_plan"))
        })
    }

    /// "A short read" — daily-rotating highlight from `LearnLibrary.all`.
    /// Wraps the card in a value-based NavigationLink so the same
    /// `LearnArticleView` reader the Learn tab uses opens here.
    private var learnNudgeBlock: some View {
        NavigationLink(value: todaysLearnHighlight) {
            LearnNudgeCard(module: todaysLearnHighlight)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(TapGesture().onEnded {
            HapticEngine.shared.fire(.petalTapSecondary)
            AnalyticsService.shared.track(.todayCardTapped(cardID: "learn_\(todaysLearnHighlight.id)"))
            AnalyticsService.shared.track(.learnModuleOpened(moduleID: todaysLearnHighlight.id))
        })
    }

    private var footerSpacer: some View {
        Color.clear.frame(height: 24)
    }

    // MARK: - Derived state

    /// First profile if any. In production there's exactly one (singleton),
    /// per Tech §3.1; we tolerate zero (pre-onboarding shouldn't reach here).
    private var profile: UserProfile? { profiles.first }

    /// Computed curve for "now". Falls back to a neutral early-postpartum
    /// curve if no profile exists yet (preview / pre-onboarding safety).
    private var curve: PersonalizedRecoveryCurve {
        if let profile {
            return RecoveryCurveCalculator.curve(for: profile, at: now)
        }
        return PersonalizedRecoveryCurve(
            peakWeek: 20,
            stabilizationWeek: 26,
            regrowthWeek: 36,
            currentWeek: 1,
            phaseLabel: "Early postpartum",
            weeksUntilStabilization: 25,
            weeksUntilRegrowth: 35
        )
    }

    private var currentWeek: Int { curve.currentWeek }

    /// Build the monogram from the user's first name. Falls back to "PTL" for
    /// the unbranded / unnamed case.
    private var monogram: String {
        guard let name = profile?.firstName?.trimmingCharacters(in: .whitespaces),
              !name.isEmpty else { return "PTL" }
        let initials = name
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first.map(String.init) }
            .joined()
            .uppercased()
        return initials.isEmpty ? "PTL" : initials
    }

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d"
        return f.string(from: now)
    }

    /// Most-recent unviewed milestone unlocked in the past 7 days (Flows §9.2).
    private var activeMilestoneUnlock: Milestone? {
        let oneWeekAgo = Calendar.current.date(byAdding: .day, value: -7, to: now) ?? now
        return milestones
            .filter {
                guard let at = $0.unlockedAt else { return false }
                return at >= oneWeekAgo && $0.viewedAt == nil
            }
            .max(by: { ($0.unlockedAt ?? .distantPast) < ($1.unlockedAt ?? .distantPast) })
    }

    /// Authoritative ShedLog for today, if one exists. Returns the
    /// whole row so the picker can read all metric values (not just
    /// shedding) without a second lookup. Keyed on `AppClock.startOfToday`
    /// so DEBUG time-travel advances "today" everywhere together.
    private var todaysLog: ShedLog? {
        shedLogs.first(where: { $0.date == AppClock.startOfToday })
    }

    /// A day's log is "complete" only when both halves of the daily habit
    /// are answered — a shedding number AND a symptom pill (one of itch /
    /// stress / sleep, or the explicit "none"). Mirrors the onboarding
    /// `hasFullyLogged` rule so the streak means the same thing everywhere.
    private func isComplete(_ log: ShedLog) -> Bool {
        guard log.value != nil else { return false }
        return log.itchActive || log.stressActive || log.sleepIssuesActive || log.noneActive
    }

    private func isComplete(_ log: ShedLog?) -> Bool {
        log.map(isComplete) ?? false
    }

    /// Consecutive *complete* days (ending today). Zero until today itself
    /// is complete, so the streak badge only appears after the user
    /// finishes today's log. Stepped through `AppClock`-aligned midnights
    /// so DEBUG time-travel stays consistent.
    private var loggedStreak: Int {
        let completeDays = Set(shedLogs.filter(isComplete).map { $0.date })
        let cal = Calendar.current
        var count = 0
        var day = AppClock.startOfToday
        while completeDays.contains(day) {
            count += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: day) else { break }
            day = cal.startOfDay(for: prev)
        }
        return count
    }

    /// Most-recent photo captured for `currentWeek` (any angle).
    private var latestPhotoThisWeek: PhotoAsset? {
        photos
            .filter { $0.week == currentWeek }
            .max(by: { $0.captureDate < $1.captureDate })
    }

    /// Today's "A short read" pick. Deterministic by calendar day so the
    /// user sees the same article all day, then walks forward through the
    /// library one module at a time.
    private var todaysLearnHighlight: LearnModule {
        LearnLibrary.dailyHighlight(for: now)
    }

    /// One-shot Today nudge to set up the weekly photo reminder. Visible only
    /// before the user has either opted in OR explicitly dismissed it once.
    /// After that, Settings → Reminders is the only entry point — Brand §16.5
    /// "never re-prompt as a popup."
    private var shouldShowReminderNudge: Bool { !reminderNudgeHidden }

    /// Drives the "View suggestions" button's visibility. Same domain
    /// function the Timeline tab uses to render `TrendRecommendationCard`,
    /// so the button only appears when there's actually a recommendation
    /// waiting on the other end.
    private var currentRecommendation: TrendRecommendation? {
        TrendRecommendation.from(logs: shedLogs)
    }

    /// Reads the authoritative UserDefaults values and updates the local
    /// `reminderNudgeHidden` mirror with a spring animation. Cheap; safe to
    /// call from `onAppear`, sheet `onDismiss`, and inline button handlers.
    private func syncReminderNudgeVisibility() {
        let hide = Defaults[.photoReminderEnabled] || Defaults[.photoReminderPromptShown]
        if hide != reminderNudgeHidden {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                reminderNudgeHidden = hide
            }
        }
    }

    // MARK: - Actions

    /// Writes today's shedding pick (the chart-bearing 1–5 metric).
    /// Creates the ShedLog row on first tap of the day; otherwise
    /// updates the existing row's `value`.
    private func handleShedSelect(_ value: Int) {
        let startOfToday = AppClock.startOfToday
        let existing = shedLogs.first(where: { $0.date == startOfToday })
        let wasComplete = isComplete(existing)

        let log = existing ?? ShedLog(date: startOfToday)
        if existing == nil { modelContext.insert(log) }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
            log.value = value
        }
        try? modelContext.save()
        AnalyticsService.shared.track(.logValueSet(value: value))
        AnalyticsService.shared.track(.logSaved)
        fireLogHaptic(wasComplete: wasComplete, isNowComplete: isComplete(log))
    }

    /// Flips a binary symptom toggle (itch / stress / sleep issues).
    /// Creates the ShedLog row if the user toggles a chip before
    /// committing to a shedding score — toggling alone doesn't count
    /// as "logged today" for the chart, but the row needs to exist
    /// so the Bool can persist.
    private func handleBinaryToggle(_ metric: ShedBinaryMetric) {
        let startOfToday = AppClock.startOfToday
        let existing = shedLogs.first(where: { $0.date == startOfToday })
        let wasComplete = isComplete(existing)

        // First-touch row: apply the metric through toggle() so the
        // mutual-exclusion invariant between `.none` and the affirmative
        // chips is enforced even on the very first tap.
        let log = existing ?? ShedLog(date: startOfToday)
        if existing == nil { modelContext.insert(log) }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
            log.toggle(metric)
        }
        try? modelContext.save()
        fireLogHaptic(wasComplete: wasComplete, isNowComplete: isComplete(log))
    }

    /// The same completion feedback for both halves of the log: a
    /// celebratory `streakIgnite` the moment the day *becomes* complete
    /// (number + pill both present), otherwise a gentle confirm.
    private func fireLogHaptic(wasComplete: Bool, isNowComplete: Bool) {
        if !wasComplete && isNowComplete {
            HapticEngine.shared.fire(.streakIgnite)
        } else {
            HapticEngine.shared.fire(.gentleComplete)
        }
    }

    private func handleTakePhoto() {
        AnalyticsService.shared.track(.photoCaptureStarted(angle: .front))
        showPhotoCapture = true
    }

    private func handleOpenTimeline() {
        AnalyticsService.shared.track(.todayCardTapped(cardID: "week_photo_open_timeline"))
        tabNavigator?.openTimeline()
    }

    /// Tapped from MilestoneTodayCard's primary CTA. Marks the unlock as
    /// viewed (so the card disappears from Today on next render — the
    /// 7-day window plus `viewedAt == nil` filter in
    /// `activeMilestoneUnlock` hides it once we set the timestamp) AND
    /// pushes RecoveryDetailView so the user lands somewhere meaningful
    /// instead of having the CTA dead-end.
    private func handleMilestoneOpen(_ milestone: Milestone) {
        milestone.viewedAt = .now
        try? modelContext.save()
        milestoneDestination = milestone.id
    }

    private func handleReminderSetUp() {
        HapticEngine.shared.fire(.petalTapSecondary)
        showPhotoReminderSheet = true
        // promptShown flips inside the sheet's onAppear so dismissing via
        // grabber still counts; we don't need to flip it here too.
    }

    private func handleReminderDismiss() {
        HapticEngine.shared.fire(.petalTapSecondary)
        Defaults[.photoReminderPromptShown] = true
        syncReminderNudgeVisibility()
    }
}

// MARK: - Preview

#Preview("Empty data") {
    NavigationStack { TodayView() }
        .modelContainer(PersistenceController.makeInMemoryContainer())
}

#Preview("Seeded — wk 16 + logged + milestone") {
    let container = PersistenceController.makeInMemoryContainer()
    let ctx = container.mainContext

    let signup = Calendar.current.date(byAdding: .weekOfYear, value: -10, to: .now)!
    let profile = UserProfile(
        firstName: "Spenser",
        signupDate: signup,
        weeksPostpartumAtSignup: 6,
        factors: [.breastfeeding, .troubleSleeping],
        hairTexture: .wavy,
        hairDensity: .medium,
        baselineShedScore: 3
    )
    ctx.insert(profile)

    let today = Calendar.current.startOfDay(for: .now)
    ctx.insert(ShedLog(date: today, value: 3))

    let milestone = Milestone(id: .m4PastThePeak, unlockedAt: .now.addingTimeInterval(-3600))
    ctx.insert(milestone)

    try? ctx.save()

    return NavigationStack { TodayView() }
        .modelContainer(container)
}

//
//  OnboardingFlow.swift
//  Petalo — Features / Onboarding
//
//  v3 onboarding (Prayer-Lock-modeled pass). 30 sequential screens, plus
//  a conditional ExclusiveOfferScreen owned by AppRouter (not this flow).
//  Photo capture remains POST-paywall per product call; the "immediate
//  value" beat in this flow is FirstLogScreen (a real shed log instead
//  of a real photo).
//
//  Section map
//  -----------
//    A. Hook                          (4)   animatedLogo + 3 pre-messages
//    B. Soft personal                 (3)   name, honestPrimer, profilePreview
//    C. Behavioral quiz               (8)   weeks, howAffecting, factors,
//                                            hair, baseline, goals, struggles, ppd
//    D. Pain + hope                   (2)   whatWithoutTracking, petaloIntro
//    E. Social proof #1               (1)   socialProofPrimer
//    F. Informational                 (3)   trackingBenefits, whyItWorks,
//                                            recoveryCurveInfo
//    G. Loading theater               (1)   buildingPlan (transient)
//    H. Personalized payoff           (2)   planMade, recoveryDate
//    I. Immediate value               (1)   firstLog
//    J. Rate                          (1)   ratingPrompt
//    K. Commitment                    (2)   reminderSetup, commitmentLevel
//    L. Notifications                 (1)   notificationsPermission
//    M. Final social                  (1)   finalSocialProof
//    N. Handoff                       (1)   letsFindThePath → AppRouter
//
//  Quiz progress dots span Section C (8 screens, single shared bar).
//

import SwiftUI
import SwiftData
import Defaults

struct OnboardingFlow: View {

    let onComplete: () -> Void

    @Environment(\.modelContext) private var modelContext
    @State private var store = OnboardingStore()
    @State private var step: Step = .animatedLogo

    enum Step: Int, CaseIterable {
        // A. Hook
        case animatedLogo
        case preEmpathy
        case preUniversalFact
        case preWhatWeDo
        // B. Soft personal
        case name
        case honestPrimer
        case profilePreview
        // C. Quiz (8 screens — these own the shared progress bar)
        case weeks
        case howAffecting
        case factors
        case hair
        case baseline
        case goals
        case struggles
        case ppd
        // D. Pain + hope
        case whatWithoutTracking
        case petaloIntro
        // E. Social proof #1
        case socialProofPrimer
        // F. Informational
        case trackingBenefits
        case whyItWorks
        case recoveryCurveInfo
        // G. Loading
        case buildingPlan
        // H. Payoff
        case planMade
        case recoveryDate
        // I. Immediate value
        case firstLog
        // J. Rate
        case ratingPrompt
        // K. Commitment
        case reminderSetup
        case commitmentLevel
        // L. Notifications
        case notificationsPermission
        // M. Final social
        case finalSocialProof
        // N. Handoff
        case letsFindThePath

        /// 0-indexed position in the Section C quiz. Nil everywhere else.
        var quizDotIndex: Int? {
            switch self {
            case .weeks:         return 0
            case .howAffecting:  return 1
            case .factors:       return 2
            case .hair:          return 3
            case .baseline:      return 4
            case .goals:         return 5
            case .struggles:     return 6
            case .ppd:           return 7
            default:             return nil
            }
        }

        static let quizTotal = 8

        /// Screens that auto-advance and should NOT be a valid landing
        /// target when the user walks backwards.
        var isTransient: Bool {
            switch self {
            case .buildingPlan: return true
            default:            return false
            }
        }
    }

    var body: some View {
        ZStack {
            screen
                .transition(.opacity)
                .animation(PetaloMotion.standard, value: step)
        }
    }

    // MARK: - Screen switch

    @ViewBuilder
    private var screen: some View {
        let progress = step.quizDotIndex.map { ProgressDots(current: $0, total: Step.quizTotal) }

        switch step {

        // A. Hook ────────────────────────────────────────────────────────

        case .animatedLogo:
            AnimatedLogoScreen(
                onBegin: { advance(to: .preEmpathy) },
                onDebugSkip: {
                    #if DEBUG
                    guard PetaloDebugTools.showsInAppControls else { return }
                    // Fast-forward to the paywall: persist a minimal
                    // profile (so the main app has data) and finish
                    // onboarding, which routes AppRouter → primaryPaywall.
                    commitAndFinish()
                    #endif
                }
            )
        case .preEmpathy:
            PreMessageScreen(beat: .empathy,
                             onContinue: { advance(to: .preUniversalFact) },
                             onBack: back)
        case .preUniversalFact:
            PreMessageScreen(beat: .universalFact,
                             onContinue: { advance(to: .preWhatWeDo) },
                             onBack: back)
        case .preWhatWeDo:
            PreMessageScreen(beat: .whatWeDo,
                             onContinue: { advance(to: .name) },
                             onBack: back)

        // B. Soft personal ───────────────────────────────────────────────

        case .name:
            NameScreen(
                firstName: $store.firstName,
                onContinue: { advance(to: .honestPrimer) },
                onBack: back
            )
        case .honestPrimer:
            HonestPrimerScreen(
                firstName: store.normalizedFirstName,
                onContinue: { advance(to: .profilePreview) },
                onBack: back
            )
        case .profilePreview:
            ProfilePreviewScreen(
                store: store,
                onContinue: { advance(to: .weeks) },
                onBack: back
            )

        // C. Quiz (8 screens, shared progress bar) ───────────────────────

        case .weeks:
            WeeksPostpartumScreen(
                weeks: $store.weeksPostpartum,
                onContinue: {
                    advance(to: .howAffecting,
                            track: .onbWeeksSet(weeksBucket: store.weeksBucket))
                },
                onBack: back,
                progress: progress!
            )
        case .howAffecting:
            HowItsAffectingYouScreen(
                selection: $store.affectingFactors,
                firstName: store.normalizedFirstName,
                onContinue: { advance(to: .factors) },
                onBack: back,
                progress: progress!
            )
        case .factors:
            FactorsScreen(
                factors: $store.factors,
                onContinue: {
                    advance(to: .hair,
                            track: .onbFactorsSelected(count: store.factors.count))
                },
                onBack: back,
                progress: progress!
            )
        case .hair:
            HairTypeScreen(
                texture: $store.hairTexture,
                density: $store.hairDensity,
                onContinue: { advance(to: .baseline, track: .onbHairSet) },
                onBack: back,
                progress: progress!
            )
        case .baseline:
            BaselineScreen(
                value: $store.baselineShedScore,
                onContinue: {
                    advance(to: .goals,
                            track: .onbBaselineSet(value: store.baselineShedScore))
                },
                onBack: back,
                progress: progress!
            )
        case .goals:
            GoalsScreen(
                selection: $store.goals,
                onContinue: { advance(to: .struggles) },
                onBack: back,
                progress: progress!
            )
        case .struggles:
            StrugglesScreen(
                selection: $store.struggles,
                onContinue: { advance(to: .ppd) },
                onBack: back,
                progress: progress!
            )
        case .ppd:
            PPDScreeningScreen(
                onContinue: { advance(to: .whatWithoutTracking) },
                onShowResources: { AnalyticsService.shared.track(.onbPPDResourcesTapped) },
                onBack: back,
                progress: progress!
            )

        // D. Pain + hope ─────────────────────────────────────────────────

        case .whatWithoutTracking:
            WhatHappensWithoutTrackingScreen(
                firstName: store.normalizedFirstName,
                onContinue: { advance(to: .petaloIntro) },
                onBack: back
            )
        case .petaloIntro:
            PetaloIntroScreen(
                onContinue: { advance(to: .socialProofPrimer) },
                onBack: back
            )

        // E. Social proof #1 ─────────────────────────────────────────────

        case .socialProofPrimer:
            SocialProofPrimerScreen(
                onContinue: { advance(to: .trackingBenefits) },
                onBack: back
            )

        // F. Informational ───────────────────────────────────────────────

        case .trackingBenefits:
            TrackingBenefitsScreen(
                onContinue: { advance(to: .whyItWorks) },
                onBack: back
            )
        case .whyItWorks:
            WhyItWorksScreen(
                onContinue: { advance(to: .recoveryCurveInfo) },
                onBack: back
            )
        case .recoveryCurveInfo:
            RecoveryCurveInfoScreen(
                store: store,
                onContinue: { advance(to: .buildingPlan) },
                onBack: back
            )

        // G. Loading theater ─────────────────────────────────────────────

        case .buildingPlan:
            BuildingPlanScreen(
                store: store,
                onComplete: { advance(to: .planMade) }
            )

        // H. Payoff ──────────────────────────────────────────────────────

        case .planMade:
            PlanMadeScreen(
                store: store,
                onContinue: { advance(to: .recoveryDate, track: .onbTimelineAdvanced) },
                onBack: back
            )
        case .recoveryDate:
            ExpectedRecoveryDateScreen(
                store: store,
                onContinue: { advance(to: .firstLog) },
                onBack: back
            )

        // I. Immediate value ─────────────────────────────────────────────

        case .firstLog:
            FirstLogScreen(
                store: store,
                onContinue: { advance(to: .ratingPrompt) },
                onBack: back
            )

        // J. Rate ────────────────────────────────────────────────────────

        case .ratingPrompt:
            RatingPromptScreen(
                onContinue: { advance(to: .reminderSetup) },
                onBack: back
            )

        // K. Commitment ──────────────────────────────────────────────────

        case .reminderSetup:
            ReminderSetupScreen(
                store: store,
                onContinue: { advance(to: .commitmentLevel) },
                onBack: back
            )
        case .commitmentLevel:
            CommitmentLevelScreen(
                store: store,
                onContinue: { advance(to: .notificationsPermission) },
                onBack: back
            )

        // L. Notifications ───────────────────────────────────────────────

        case .notificationsPermission:
            NotificationsPermissionScreen(
                store: store,
                onContinue: { advance(to: .finalSocialProof) },
                onBack: back
            )

        // M. Final social proof ──────────────────────────────────────────

        case .finalSocialProof:
            FinalSocialProofScreen(
                onContinue: { advance(to: .letsFindThePath) },
                onBack: back
            )

        // N. Handoff ─────────────────────────────────────────────────────

        case .letsFindThePath:
            LetsFindThePathScreen(
                store: store,
                onContinue: { commitAndFinish() },
                onBack: back
            )
        }
    }

    // MARK: - Navigation

    private func advance(to next: Step, track: AnalyticsEvent? = nil) {
        if let track { AnalyticsService.shared.track(track) }
        HapticEngine.shared.fire(.petalTap)
        withAnimation(PetaloMotion.standard) { step = next }
    }

    private func back() {
        var prevRaw = step.rawValue - 1
        while let prev = Step(rawValue: prevRaw), prev.isTransient {
            prevRaw -= 1
        }
        guard let prev = Step(rawValue: prevRaw) else { return }
        HapticEngine.shared.fire(.petalTapSecondary)
        withAnimation(PetaloMotion.standard) { step = prev }
    }

    /// Save the quiz to SwiftData and mark onboarding complete.
    /// Photo capture is deferred POST-paywall (see AppRouter follow-up).
    /// The first-log score is persisted as a real ShedLog row so the
    /// chart starts unlocking from day 1.
    private func commitAndFinish() {
        let profile = UserProfile(
            firstName: store.normalizedFirstName,
            signupDate: .now,
            weeksPostpartumAtSignup: store.weeksPostpartum,
            factors: Array(store.factors),
            hairTexture: store.hairTexture,
            hairDensity: store.hairDensity,
            baselineShedScore: store.baselineShedScore,
            affectingFactors: Array(store.affectingFactors),
            goals: Array(store.goals),
            struggles: Array(store.struggles),
            commitmentLevel: store.commitmentLevel
        )
        modelContext.insert(profile)

        // First-log row, if the user actually answered FirstLogScreen.
        // Toggles can be on without a shed value if the user only tapped
        // chips; we still persist that row so the chip state isn't lost.
        if store.firstLogShedValue != nil
            || store.firstLogItchActive
            || store.firstLogStressActive
            || store.firstLogSleepIssuesActive
            || store.firstLogNoneActive {
            // Midnight-aligned so this row IS "today's log" on the Today
            // screen (which looks up by `AppClock.startOfToday`). Using a
            // raw timestamp here would (a) hide the onboarding log from the
            // home screen and (b) let a same-day re-log create a duplicate
            // row, since `date` is the unique key.
            let firstLog = ShedLog(
                date: AppClock.startOfToday,
                value: store.firstLogShedValue,
                itchActive: store.firstLogItchActive,
                stressActive: store.firstLogStressActive,
                sleepIssuesActive: store.firstLogSleepIssuesActive,
                noneActive: store.firstLogNoneActive
            )
            modelContext.insert(firstLog)
        }

        try? modelContext.save()

        // Persist reminder preferences. We don't request notification
        // permission here — that happened on NotificationsPermissionScreen
        // earlier. NotificationScheduler is no-op-safe when permission
        // wasn't granted; it just won't actually schedule anything.
        Defaults[.photoReminderEnabled] = store.reminderEnabled
        Defaults[.photoReminderWeekday] = store.reminderWeekday
        Defaults[.photoReminderHour] = store.reminderHour
        Defaults[.photoReminderPromptShown] = true
        if store.reminderEnabled {
            // No-op if the user denied the system permission earlier;
            // the scheduler internally checks authorization status.
            Task { await NotificationScheduler.shared.syncWeeklyPhotoReminderFromDefaults() }
        }

        Defaults[.hasCompletedOnboarding] = true
        AnalyticsService.shared.track(.onbCompleted)
        HapticEngine.shared.fire(.commitmentSeal)
        onComplete()
    }
}

#Preview {
    OnboardingFlow(onComplete: {})
        .modelContainer(PersistenceController.makeInMemoryContainer())
}

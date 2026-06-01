//
//  AnalyticsEvent.swift
//  Petalo — Core / Analytics
//
//  Source of truth: docs/TECHNICAL_ARCHITECTURE.md §8.2.
//  Names mirror the telemetry lines scattered through FLOWS_AND_SCREENS.md.
//
//  Auditable in ONE file (Tech §8.2 + §15) — adding a new event means adding
//  a case here AND filing it in the taxonomy.
//
//  Privacy rules (Tech §8.3 — what we explicitly do NOT collect):
//   • No photo content, dimensions, environment.
//   • No quiz answer values (only that quiz was completed).
//   • No email / Apple ID.
//   • No approximate location.
//

import Foundation

public enum AnalyticsEvent {

    // MARK: - Launch / routing

    case appLaunch(routedTo: String)

    // MARK: - Onboarding (F-ONB)

    case onbWelcomeViewed
    case onbWelcomeBeganTapped
    case onbWelcomeRestoreTapped
    case onbReassuranceViewed
    case onbReassuranceAdvanced
    case onbWeeksSet(weeksBucket: String)
    case onbFactorsSelected(count: Int)
    case onbHairSet
    case onbBaselineSet(value: Int)
    case onbPPDViewed
    case onbPPDResourcesTapped
    case onbInterstitialViewed
    case onbTimelineViewed
    case onbTimelineAdvanced
    case onbPhotoIntroViewed
    case onbPhotoIntroProceedTapped
    case onbPhotoIntroSkipTapped
    case onbFirstPhotoCaptured
    case onbFirstPhotoConfirmed
    /// Fired when the rating-prompt screen's 3 s dwell completes and we
    /// ask iOS to present the in-app review sheet. Whether the sheet is
    /// actually shown is up to StoreKit (3-per-365-day cap), so this is
    /// "asked", not "shown".
    case onbReviewSheetRequested
    case onbCompleted

    // MARK: - Onboarding v2 (Prayer-Lock-modeled flow additions)

    case onbAnimatedLogoViewed
    case onbPreMessageAdvanced(index: Int)
    case onbHonestPrimerAcked
    case onbAffectingFactorsSelected(count: Int)
    case onbGoalsSelected(count: Int)
    case onbStrugglesSelected(count: Int)
    case onbWithoutTrackingViewed
    case onbSocialProofPrimerViewed
    case onbWhyItWorksViewed
    case onbFirstLogSaved(value: Int)
    case onbStreakIgnited
    case onbReminderSetupCompleted(enabled: Bool, weekday: Int, hour: Int)
    case onbCommitmentLevelSelected(level: String)
    case onbNotificationsPrimerViewed
    case onbFinalSocialProofViewed

    // MARK: - Exclusive offer (paywall fallback, Prayer-Lock-style)

    case exclusiveOfferShown
    case exclusiveOfferAccepted
    case exclusiveOfferDismissed
    case exclusiveOfferExpired

    /// Celebratory welcome shown right after a successful subscription.
    case subscriptionWelcomeShown

    // MARK: - Permissions

    case permissionCameraRequested
    case permissionCameraResult(granted: Bool)
    case permissionNotificationsRequested
    case permissionNotificationsResult(granted: Bool)

    // MARK: - Reminders (F-NOT)

    /// Fired when the photo-reminder sheet appears (either from the one-shot
    /// Today nudge or from Settings → Photo reminder).
    case photoReminderSheetViewed(source: String)
    /// User toggled the weekly photo reminder on (after we got auth). Carries
    /// the weekday + hour so we can audit cadence preferences in aggregate
    /// without ever knowing *whose* preference it is.
    case photoReminderEnabledChanged(enabled: Bool, weekday: Int, hour: Int)

    // MARK: - Paywall (F-PAY)

    case paywallViewed(position: PaywallPosition, variant: String?)
    case paywallCtaTapped
    case paywallDismissed
    case paywallPlansViewed
    case paywallPlanSelected(planID: String)
    case trialStarted(planID: String)
    case softkillViewed
    case softkillRelaunched

    // MARK: - Daily log (F-LOG)

    case logOpened(entry: String)
    case logValueSet(value: Int)
    case logSaved
    case logContextSet(type: String, value: String)

    // MARK: - Photo capture (F-PHOTO)

    case photoCaptureStarted(angle: PhotoAngle)
    case photoCaptured(angle: PhotoAngle, cameraIsFront: Bool)
    case photoKept(angle: PhotoAngle)
    case photoRetaken(angle: PhotoAngle)
    case photoSessionCompleted(anglesCount: Int)
    case photoAngleChainContinued(from: PhotoAngle, to: PhotoAngle)
    case photoAngleChainStopped(at: PhotoAngle)

    // MARK: - Compare / milestone

    case compareOpened
    case compareWeeks(fromWeek: Int, toWeek: Int)
    /// S-TL-SCRUB — user opened the full-screen week-by-week scrubber for
    /// a given angle.
    case scrubberOpened(angle: PhotoAngle, weekCount: Int)
    /// User scrubbed and landed on a different week than the one they
    /// started on. Fires on gesture end, not on every intermediate week.
    case scrubberLandedOn(week: Int)
    case milestoneUnlocked(id: MilestoneID)
    case milestoneViewed(id: MilestoneID)
    case milestoneComparedFrom(id: MilestoneID)

    // MARK: - Today / timeline / learn

    case todayViewed
    case todayCardTapped(cardID: String)
    /// User tapped the Today hero card and we pushed `RecoveryDetailView`.
    case recoveryDetailViewed
    case timelineViewed
    case learnLibraryViewed
    case learnModuleOpened(moduleID: String)
    /// Fired when LearnArticleView appears for a given module — distinct
    /// from `learnModuleOpened` (which fires on the library card tap) so
    /// we can measure the gap between intent and actual reading time.
    case learnModuleViewed(moduleID: String)
    case learnSourceOpened(moduleID: String)

    // MARK: - Timeline example (one-shot "See an example" card)

    /// User tapped one of the example tiles. `tool` is "compare" or
    /// "scrubber" so we can see which preview hooks more new users.
    case timelineExampleOpened(tool: String)
    /// User tapped the dismiss × on the example card.
    case timelineExampleDismissed

    // MARK: - Trend recommendation (Timeline)

    /// `TrendRecommendationCard` appeared on screen. `direction` is one
    /// of "up" / "down" / "neutral" so we can see how often each beat
    /// fires and which one users actually act on.
    case trendRecommendationShown(direction: String)
    /// User tapped the recommendation card (or its CTA pill) and we
    /// opened the linked Learn article.
    case trendRecommendationActionTapped(direction: String)
    /// User tapped the "View suggestions" CTA on the Today tab below
    /// the trend chart. Tracked separately from `todayCardTapped` so
    /// we can A/B the button's exact copy + position without
    /// re-cutting the generic Today taxonomy.
    case viewSuggestionsTapped

    // MARK: - Encoded form

    var name: String {
        switch self {
        case .appLaunch:                   return "app_launch"
        case .onbWelcomeViewed:            return "onb_welcome_viewed"
        case .onbWelcomeBeganTapped:       return "onb_welcome_begin_tapped"
        case .onbWelcomeRestoreTapped:     return "onb_welcome_restore_tapped"
        case .onbReassuranceViewed:        return "onb_reassurance_viewed"
        case .onbReassuranceAdvanced:      return "onb_reassurance_advanced"
        case .onbWeeksSet:                 return "onb_weeks_set"
        case .onbFactorsSelected:          return "onb_factors_selected"
        case .onbHairSet:                  return "onb_hair_set"
        case .onbBaselineSet:              return "onb_baseline_set"
        case .onbPPDViewed:                return "onb_ppd_viewed"
        case .onbPPDResourcesTapped:       return "onb_ppd_resources_tapped"
        case .onbInterstitialViewed:       return "onb_interstitial_viewed"
        case .onbTimelineViewed:           return "onb_timeline_viewed"
        case .onbTimelineAdvanced:         return "onb_timeline_advanced"
        case .onbPhotoIntroViewed:         return "onb_photo_intro_viewed"
        case .onbPhotoIntroProceedTapped:  return "onb_photo_intro_proceed_tapped"
        case .onbPhotoIntroSkipTapped:     return "onb_photo_intro_skip_tapped"
        case .onbFirstPhotoCaptured:       return "onb_first_photo_captured"
        case .onbFirstPhotoConfirmed:      return "onb_first_photo_confirmed"
        case .onbReviewSheetRequested:     return "onb_review_sheet_requested"
        case .onbCompleted:                return "onb_completed"
        case .onbAnimatedLogoViewed:       return "onb_animated_logo_viewed"
        case .onbPreMessageAdvanced:       return "onb_pre_message_advanced"
        case .onbHonestPrimerAcked:        return "onb_honest_primer_acked"
        case .onbAffectingFactorsSelected: return "onb_affecting_factors_selected"
        case .onbGoalsSelected:            return "onb_goals_selected"
        case .onbStrugglesSelected:        return "onb_struggles_selected"
        case .onbWithoutTrackingViewed:    return "onb_without_tracking_viewed"
        case .onbSocialProofPrimerViewed:  return "onb_social_proof_primer_viewed"
        case .onbWhyItWorksViewed:         return "onb_why_it_works_viewed"
        case .onbFirstLogSaved:            return "onb_first_log_saved"
        case .onbStreakIgnited:            return "onb_streak_ignited"
        case .onbReminderSetupCompleted:   return "onb_reminder_setup_completed"
        case .onbCommitmentLevelSelected:  return "onb_commitment_level_selected"
        case .onbNotificationsPrimerViewed: return "onb_notifications_primer_viewed"
        case .onbFinalSocialProofViewed:   return "onb_final_social_proof_viewed"
        case .exclusiveOfferShown:         return "exclusive_offer_shown"
        case .exclusiveOfferAccepted:      return "exclusive_offer_accepted"
        case .exclusiveOfferDismissed:     return "exclusive_offer_dismissed"
        case .exclusiveOfferExpired:       return "exclusive_offer_expired"
        case .subscriptionWelcomeShown:    return "subscription_welcome_shown"
        case .permissionCameraRequested:   return "permission_camera_requested"
        case .permissionCameraResult:      return "permission_camera_result"
        case .permissionNotificationsRequested: return "permission_notifications_requested"
        case .permissionNotificationsResult:    return "permission_notifications_result"
        case .photoReminderSheetViewed:    return "photo_reminder_sheet_viewed"
        case .photoReminderEnabledChanged: return "photo_reminder_enabled_changed"
        case .paywallViewed:               return "paywall_viewed"
        case .paywallCtaTapped:            return "paywall_cta_tapped"
        case .paywallDismissed:            return "paywall_dismissed"
        case .paywallPlansViewed:          return "paywall_plans_viewed"
        case .paywallPlanSelected:         return "paywall_plan_selected"
        case .trialStarted:                return "trial_started"
        case .softkillViewed:              return "softkill_viewed"
        case .softkillRelaunched:          return "softkill_relaunched_paywall"
        case .logOpened:                   return "log_opened"
        case .logValueSet:                 return "log_value_set"
        case .logSaved:                    return "log_saved"
        case .logContextSet:               return "log_context_set"
        case .photoCaptureStarted:         return "photo_capture_started"
        case .photoCaptured:               return "photo_captured"
        case .photoKept:                   return "photo_kept"
        case .photoRetaken:                return "photo_retaken"
        case .photoSessionCompleted:       return "photo_session_completed"
        case .photoAngleChainContinued:    return "photo_angle_chain_continued"
        case .photoAngleChainStopped:      return "photo_angle_chain_stopped"
        case .compareOpened:               return "compare_opened"
        case .compareWeeks:                return "compare_weeks"
        case .scrubberOpened:              return "scrubber_opened"
        case .scrubberLandedOn:            return "scrubber_landed_on"
        case .milestoneUnlocked:           return "milestone_unlocked"
        case .milestoneViewed:             return "milestone_viewed"
        case .milestoneComparedFrom:       return "milestone_compared_from"
        case .todayViewed:                 return "today_viewed"
        case .todayCardTapped:             return "today_card_tapped"
        case .recoveryDetailViewed:        return "recovery_detail_viewed"
        case .timelineViewed:              return "timeline_viewed"
        case .learnLibraryViewed:          return "learn_library_viewed"
        case .learnModuleOpened:           return "learn_module_opened"
        case .learnModuleViewed:           return "learn_module_viewed"
        case .learnSourceOpened:           return "learn_source_opened"
        case .timelineExampleOpened:       return "timeline_example_opened"
        case .timelineExampleDismissed:    return "timeline_example_dismissed"
        case .trendRecommendationShown:        return "trend_recommendation_shown"
        case .trendRecommendationActionTapped: return "trend_recommendation_action_tapped"
        case .viewSuggestionsTapped:           return "view_suggestions_tapped"
        }
    }

    /// Parameter payload. Stringly-typed because TelemetryDeck signal payloads
    /// are `[String: String]`. Keep these short and never embed PII / photo
    /// metadata / answer values (Tech §8.3).
    var payload: [String: String] {
        switch self {
        case .appLaunch(let routed):
            return ["routed_to": routed]
        case .onbWeeksSet(let bucket):
            return ["weeks_bucket": bucket]
        case .onbFactorsSelected(let count):
            return ["count": String(count)]
        case .onbBaselineSet(let value):
            return ["value": String(value)]
        case .permissionCameraResult(let granted),
             .permissionNotificationsResult(let granted):
            return ["granted": String(granted)]
        case .photoReminderSheetViewed(let source):
            return ["source": source]
        case .photoReminderEnabledChanged(let enabled, let weekday, let hour):
            return [
                "enabled": String(enabled),
                "weekday": String(weekday),
                "hour":    String(hour)
            ]
        case .paywallViewed(let position, let variant):
            return ["position": position.rawValue, "variant": variant ?? "default"]
        case .paywallPlanSelected(let id), .trialStarted(let id):
            return ["plan_id": id]
        case .logOpened(let entry):
            return ["entry": entry]
        case .logValueSet(let value):
            return ["value": String(value)]
        case .logContextSet(let type, let value):
            return ["type": type, "value": value]
        case .photoCaptureStarted(let angle):
            return ["angle": angle.rawValue]
        case .photoCaptured(let angle, let isFront):
            return ["angle": angle.rawValue, "camera": isFront ? "front" : "back"]
        case .photoKept(let angle), .photoRetaken(let angle), .photoAngleChainStopped(let angle):
            return ["angle": angle.rawValue]
        case .photoSessionCompleted(let count):
            return ["angles_count": String(count)]
        case .photoAngleChainContinued(let from, let to):
            return ["from": from.rawValue, "to": to.rawValue]
        case .compareWeeks(let from, let to):
            return ["from_week": String(from), "to_week": String(to)]
        case .scrubberOpened(let angle, let weekCount):
            return ["angle": angle.rawValue, "weeks": String(weekCount)]
        case .scrubberLandedOn(let week):
            return ["week": String(week)]
        case .milestoneUnlocked(let id), .milestoneViewed(let id), .milestoneComparedFrom(let id):
            return ["id": id.rawValue]
        case .todayCardTapped(let cardID):
            return ["card_id": cardID]
        case .learnModuleOpened(let id),
             .learnModuleViewed(let id),
             .learnSourceOpened(let id):
            return ["module_id": id]
        case .timelineExampleOpened(let tool):
            return ["tool": tool]
        case .trendRecommendationShown(let direction),
             .trendRecommendationActionTapped(let direction):
            return ["direction": direction]
        case .onbPreMessageAdvanced(let index):
            return ["index": String(index)]
        case .onbAffectingFactorsSelected(let count),
             .onbGoalsSelected(let count),
             .onbStrugglesSelected(let count):
            return ["count": String(count)]
        case .onbFirstLogSaved(let value):
            return ["value": String(value)]
        case .onbReminderSetupCompleted(let enabled, let weekday, let hour):
            return [
                "enabled": String(enabled),
                "weekday": String(weekday),
                "hour": String(hour)
            ]
        case .onbCommitmentLevelSelected(let level):
            return ["level": level]
        default:
            return [:]
        }
    }
}

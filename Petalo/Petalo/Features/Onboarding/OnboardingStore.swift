//
//  OnboardingStore.swift
//  Petalo — Features / Onboarding
//
//  Source of truth: docs/FLOWS_AND_SCREENS.md §4.
//
//  Holds the quiz state during onboarding. Per Flows §4 principle 5,
//  answers are persisted *locally on each tap forward*, and back is allowed
//  and lossless. This store mirrors `UserProfile` so we can save it once at
//  the end of S-OB-13 without partial writes.
//
//  Architecture: SwiftUI MV with `@Observable` (Tech §2.2).
//

import Foundation
import Observation
import UIKit

@Observable
final class OnboardingStore {

    // MARK: - Quiz state

    /// User-entered first name, trimmed of leading/trailing whitespace.
    /// Empty string means the user skipped the name step. Downstream
    /// personalization should fall back to a neutral copy variant
    /// (e.g. "Your plan" instead of "Sam's plan") via `firstNameOrEmpty`
    /// and `firstNameSentenceCase` helpers below.
    var firstName: String = ""

    var weeksPostpartum: Int = 16
    var factors: Set<Factor> = []
    var hairTexture: HairTexture?
    var hairDensity: HairDensity?
    var baselineShedScore: Int = 3

    // MARK: - v2 quiz additions (Prayer-Lock-modeled flow)

    /// "How is shedding affecting you right now?" multi-select.
    var affectingFactors: Set<AffectingFactor> = []

    /// "What do you want from Petalo?" multi-select. Mirrored back in the
    /// PlanMade payoff.
    var goals: Set<Goal> = []

    /// "What's gotten in the way before?" multi-select.
    var struggles: Set<Struggle> = []

    /// Picked on S-OB-K2. Drives in-app commitment-aware copy.
    var commitmentLevel: CommitmentLevel?

    /// Picked on the reminder-setup screen. Default mirrors `SyncSettings`
    /// values (Sun + 9am) so the screen lands on a sensible preselection.
    var reminderWeekday: Int = 1
    var reminderHour: Int = 9
    /// True once the user has opted into the weekly reminder. Toggle stays
    /// in OnboardingStore until the profile commit; the final write hits
    /// `Defaults[.photoReminderEnabled]` + the NotificationScheduler.
    var reminderEnabled: Bool = false

    /// Captured in FirstLogScreen (S-OB-I1). Persisted as a real
    /// `ShedLog` row at profile commit (so the user's day-1 shedding
    /// score lands in the chart). Optional binary symptom flags too.
    var firstLogShedValue: Int?
    var firstLogItchActive: Bool = false
    var firstLogStressActive: Bool = false
    var firstLogSleepIssuesActive: Bool = false
    /// Affirmative "none of the above" for the onboarding day-1 log.
    /// Mutex with the three affirmative flags above — toggling logic
    /// lives in `FirstLogScreen.onBinaryToggle` so the in-onboarding
    /// picker mirrors the in-app ShedLog model invariant exactly.
    var firstLogNoneActive: Bool = false

    /// The captured first photo. UIImage stays in memory until S-OB-13
    /// commits it via `PhotoStore`. Now deferred post-paywall (see
    /// AppRouter follow-up), kept here for the eventual rewire.
    var firstPhoto: UIImage?

    // MARK: - Personalization helpers

    /// Trimmed first name, or `nil` if the user did not provide one. Lets
    /// view layer write `if let name = store.normalizedFirstName { … }`
    /// without re-trimming each time.
    var normalizedFirstName: String? {
        let trimmed = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    /// "Sam" → "Sam,", empty → "" (no comma). Use to prefix headlines:
    /// `Text("\(store.greetingPrefix) we built your plan.")` collapses to
    /// "We built your plan." when no name was given.
    var greetingPrefix: String {
        normalizedFirstName.map { "\($0)," } ?? ""
    }

    // MARK: - Bucketed analytics helpers (Tech §8.3 — never raw values)

    var weeksBucket: String {
        switch weeksPostpartum {
        case ..<4:   return "0-4"
        case 4..<12: return "4-12"
        case 12..<24: return "12-24"
        case 24..<52: return "24-52"
        default:     return "52+"
        }
    }
}

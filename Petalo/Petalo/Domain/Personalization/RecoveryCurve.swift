//
//  RecoveryCurve.swift
//  Petalo — Domain / Personalization
//
//  Source of truth: docs/PRE_ENGINEERING_CHECKLIST.md P0-1 (placeholder math)
//                  + docs/FLOWS_AND_SCREENS.md S-OB-09 (the "aha" moment).
//
//  This is the math that turns (weeksPostpartum, factors[]) into:
//   • the personalized peak / stabilization / regrowth weeks
//   • the three labeled marks rendered on S-OB-09
//   • the milestone-detection thresholds (M4 / M5 / M6) in Flows §9.1
//
//  These values are PLACEHOLDERS per Checklist P0-1. They are anchored to
//  Maeda et al. 2024 (Concept §17 ref 3): onset 2.9 mo, peak 4–5 mo, regrowth
//  by 8–12 mo. They are internally consistent and citation-defensible for the
//  first private TestFlight but require clinical sign-off before public release.
//

import Foundation

public struct PersonalizedRecoveryCurve: Equatable, Sendable {
    public let peakWeek: Int
    public let stabilizationWeek: Int
    public let regrowthWeek: Int

    /// The user's current week of recovery, 1-indexed from signup.
    /// Stays at 1 until at least 7 days have passed.
    public let currentWeek: Int

    /// A coarse human label for the current week. Used by S-OB-09 + Today
    /// "Where you are" card.
    public let phaseLabel: String

    /// Helpful for `S-OB-09`'s "Most stabilize" body line.
    public let weeksUntilStabilization: Int?
    public let weeksUntilRegrowth: Int?

    /// Calendar date the user is projected to hit the regrowth week, given a
    /// signup date. Powers the "Your hair will return to normal by …" pill in
    /// the new expected-recovery-date screen (S-OB-13 in the v2 flow).
    ///
    /// Returns `nil` if the user is already past `regrowthWeek` at signup,
    /// in which case the screen should fall back to a present-tense message
    /// like "You're already in the regrowth phase."
    public func expectedRecoveryDate(
        from signupDate: Date,
        weeksPostpartumAtSignup: Int,
        calendar: Calendar = .current
    ) -> Date? {
        let weeksRemaining = regrowthWeek - weeksPostpartumAtSignup
        guard weeksRemaining > 0 else { return nil }
        return calendar.date(byAdding: .day, value: weeksRemaining * 7, to: signupDate)
    }
}

public enum RecoveryCurveCalculator {

    // MARK: - Baseline anchors (Checklist P0-1)

    private static let baselinePeakWeek = 20
    private static let baselineStabilizationWeek = 24
    private static let baselineRegrowthWeek = 34

    // MARK: - Caps (Checklist P0-1)

    private static let stabilizationCap = 40
    private static let regrowthCap = 56

    // MARK: - Per-factor adjustments (in weeks, additive to stab + regrowth)

    /// Returns the additive weeks adjustment for a given factor.
    /// All values from Checklist P0-1. Treat as placeholders pending
    /// clinical sign-off.
    public static func adjustment(for factor: Factor) -> Int {
        switch factor {
        case .breastfeeding:       return 4
        case .troubleSleeping:     return 2
        case .highStress:          return 2
        case .ironOrVitaminDLow:   return 3
        case .thyroid:             return 6
        case .secondOrLaterBaby:   return -2
        }
    }

    // MARK: - Public API

    /// Builds a personalized curve at evaluation time.
    /// - Parameter profile: the user's persisted onboarding answers + signup date.
    /// - Parameter now: clock injection seam for tests.
    public static func curve(
        for profile: UserProfile,
        at now: Date = AppClock.now,
        calendar: Calendar = .current
    ) -> PersonalizedRecoveryCurve {
        let adjustmentTotal = profile.factors.map(adjustment(for:)).reduce(0, +)

        // Stabilization + regrowth shift; peak is treated as fixed-ish biology
        // (Maeda et al. 2024). This matches Checklist P0-1's "additive to both
        // stabilization and regrowth" instruction.
        let stabilization = min(stabilizationCap, baselineStabilizationWeek + adjustmentTotal)
        let regrowth     = min(regrowthCap,      baselineRegrowthWeek     + adjustmentTotal)

        let currentWeek = currentRecoveryWeek(for: profile, at: now, calendar: calendar)

        return PersonalizedRecoveryCurve(
            peakWeek: baselinePeakWeek,
            stabilizationWeek: stabilization,
            regrowthWeek: regrowth,
            currentWeek: currentWeek,
            phaseLabel: phaseLabel(
                currentWeek: currentWeek,
                peak: baselinePeakWeek,
                stabilization: stabilization,
                regrowth: regrowth
            ),
            weeksUntilStabilization: stabilization > currentWeek ? stabilization - currentWeek : nil,
            weeksUntilRegrowth:      regrowth > currentWeek ? regrowth - currentWeek : nil
        )
    }

    // MARK: - Helpers

    /// Current "week of recovery" from the user's perspective. We anchor on
    /// the signup date (Checklist P2-4 — never on birth date) PLUS the user's
    /// self-reported weeks postpartum at signup, so the curve still makes
    /// sense in absolute postpartum-weeks terms.
    public static func currentRecoveryWeek(
        for profile: UserProfile,
        at now: Date = AppClock.now,
        calendar: Calendar = .current
    ) -> Int {
        let days = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: profile.signupDate),
            to: calendar.startOfDay(for: now)
        ).day ?? 0
        let weeksSinceSignup = max(0, days / 7)
        return profile.weeksPostpartumAtSignup + weeksSinceSignup
    }

    private static func phaseLabel(
        currentWeek: Int,
        peak: Int,
        stabilization: Int,
        regrowth: Int
    ) -> String {
        // Voice: "expert-friend, never alarmist" (Brand §3.1).
        switch currentWeek {
        case ..<8:                       return "Early postpartum"
        case 8..<peak:                   return "Approaching peak shedding"
        case peak...(peak + 3):          return "Right at peak shedding"
        case (peak + 4)..<stabilization: return "Past the peak — slowing"
        case stabilization..<regrowth:   return "Stabilizing"
        default:                         return "Regrowth phase"
        }
    }
}

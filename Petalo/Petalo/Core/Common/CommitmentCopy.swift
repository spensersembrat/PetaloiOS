//
//  CommitmentCopy.swift
//  Petalo — Core / Common
//
//  The user picks a commitment level on `CommitmentLevelScreen` (S-OB-27)
//  near the end of onboarding. That choice doesn't gate anything, but it
//  shapes how the app talks to them after they're inside.
//
//      .seeChange    → change/transformation language ("see what's changed")
//      .fourWeeks    → trial language               ("week 2 of your trial")
//      .twelveWeeks  → plan language                ("week 2 of 12")
//
//  This file is the SINGLE place that maps commitment level to phrasing.
//  Any in-app surface that wants a commitment-aware string should ask
//  this adapter rather than switch on the enum itself, so adding a fourth
//  level (or tweaking copy globally) means one edit, not a grep-and-pray.
//
//  Empty-name and nil-commitment cases gracefully fall back to neutral
//  copy so the app never says "Ready to see what's changed, ,?".
//

import Foundation

@MainActor
enum CommitmentCopy {

    // MARK: - Today header greeting

    /// "Ready to see what's changed?" / "Week X of your trial." /
    /// "Week X of 12." Pass the user's current recovery week.
    static func todayGreeting(level: CommitmentLevel?, currentWeek: Int) -> String {
        switch level {
        case .seeChange:
            return "Ready to see what's changed?"
        case .fourWeeks:
            let week = max(1, currentWeek)
            return "Week \(week) of your 4-week trial."
        case .twelveWeeks:
            let week = max(1, min(12, currentWeek))
            return "Week \(week) of 12."
        case .none:
            return "Welcome back."
        }
    }

    // MARK: - Missed-day nudge subtitle

    /// Soft subtitle shown on the Today nudge card when a day slips.
    /// Brand §10 — never guilts; reframes as cost-of-skipping, not shame.
    static func missedDaySubtitle(level: CommitmentLevel?) -> String {
        switch level {
        case .seeChange:
            return "Don't lose the visibility you wanted."
        case .fourWeeks:
            return "Stay on for a clearer 4-week picture."
        case .twelveWeeks:
            return "Your 12-week plan is still on track."
        case .none:
            return "Take ten seconds to keep your trend honest."
        }
    }

    // MARK: - Recovery detail subtitle

    /// Sits under the headline on `RecoveryDetailView`.
    static func recoveryDetailSubtitle(level: CommitmentLevel?) -> String {
        switch level {
        case .seeChange:
            return "Your before, and what's coming."
        case .fourWeeks:
            return "Where you are in your 4-week trial."
        case .twelveWeeks:
            return "Where you are in your 12-week plan."
        case .none:
            return "Your recovery, at a glance."
        }
    }

    // MARK: - Milestone unlock cta

    /// Label on `MilestoneTodayCard`'s primary button. Mirrors the user's
    /// chosen level so the unlock feels personal.
    static func milestoneCtaLabel(level: CommitmentLevel?) -> String {
        switch level {
        case .seeChange:
            return "See what's changed"
        case .fourWeeks:
            return "See my trial progress"
        case .twelveWeeks:
            return "See my plan progress"
        case .none:
            return "See your recovery"
        }
    }

    // MARK: - Plan-made body line

    /// Inserted into `PlanMadeScreen`'s body. Echoes the user's chosen
    /// commitment so the plan summary mirrors their language back.
    static func planMadeCommitmentLine(level: CommitmentLevel?, firstName: String?) -> String? {
        guard let level else { return nil }
        let name = firstName ?? "you"
        switch level {
        case .seeChange:
            return "You told us you wanted to **see real change**. We'll make sure you do."
        case .fourWeeks:
            return "You're trying this for **4 weeks**, \(name). We'll meet you there."
        case .twelveWeeks:
            return "You're here for the **full 12 weeks**. We'll walk it with you."
        }
    }
}

//
//  ShedLog.swift
//  Petalo — Domain
//
//  One row per day. Concept §5: visual 1–5 scale only, never asks the user
//  to count individual hairs.
//
//  One scale metric + three binary toggles + "none"
//  ------------------------------------------------
//  The chart-bearing metric (shedding) keeps its 1–5 picker because we
//  want a real curve to plot. The three contextual symptoms are binary:
//  the user just taps a chip if it's happening today. We don't pretend
//  to grade them on a scale they can't actually self-report
//  meaningfully ("is my stress a 3 or a 4?" is noise; "did I notice
//  stress today" is signal).
//
//    • `value`              — shedding   1...5 (chart-bearing)
//    • `itchActive`         — scalp itch — happening today, yes/no
//    • `stressActive`       — perceived stress — happening today, yes/no
//    • `sleepIssuesActive`  — sleep issues — happening today, yes/no
//    • `noneActive`         — explicit "none of the above" today
//
//  "None" is its own persisted Bool (not derived from the other three
//  being false) so we can distinguish "the user actively said nothing
//  is happening" from "the user hasn't picked any chip yet". That
//  distinction drives the picker's auto-collapse: we only collapse
//  once the user has affirmatively logged either a symptom OR "none".
//
//  `noneActive` is mutually exclusive with the other three — tapping
//  `.none` clears them, and tapping any of them clears `.none`. The
//  invariant is enforced in `toggle(_:)` so callers don't need to
//  remember it.
//
//  Shedding is optional so a row can exist for binary-only days, but the
//  chart filters to rows with non-nil shedding (you can't plot what you
//  don't have). Binary fields are non-optional `Bool` defaulting to
//  `false` — the absence of a tap means "not happening today" for the
//  collapsed summary's purposes.
//
//  The legacy categorical fields (`sleepRaw` / `stressRaw` / `moodRaw`
//  from S-LOG-02) stay for SwiftData migration safety but are no longer
//  surfaced by the daily picker.
//

import Foundation
import SwiftData

@Model
public final class ShedLog {

    /// Local-day date (Checklist P2-4 — week numbering anchored on signup,
    /// "today" = device-local midnight).
    @Attribute(.unique)
    public var date: Date

    /// 1...5 — shedding. Optional so a user can log secondary symptoms
    /// without committing to a shedding score. The chart filters to
    /// rows with non-nil shedding.
    public var value: Int?

    // Property-level defaults are MANDATORY on these (not just on the
    // init). SwiftData migration of an existing store onto a schema
    // that gained new non-optional properties needs a default to
    // backfill rows that were saved before the property existed;
    // without it, the container fails to load with
    // `loadIssueModelContainer`. Same fix pattern as UserProfile's
    // v2 quiz fields.

    /// Scalp itch. True if user reported it as happening today.
    public var itchActive: Bool = false

    /// Perceived stress. True if user reported it as happening today.
    public var stressActive: Bool = false

    /// Sleep issues. True if user reported sleep was off today.
    public var sleepIssuesActive: Bool = false

    /// Affirmative "none of the above" today. Mutually exclusive with
    /// the other three binary chips (see `toggle(_:)`). Persisted as a
    /// dedicated flag rather than derived from `!itchActive && ...`
    /// so we can tell "user actively said nothing" from "user hasn't
    /// touched the chips yet".
    public var noneActive: Bool = false

    /// Legacy S-LOG-02 categorical context. Retained for SwiftData
    /// migration safety; no longer written by the daily picker.
    public var sleepRaw: String?
    public var stressRaw: String?
    public var moodRaw: String?

    public init(
        date: Date,
        value: Int? = nil,
        itchActive: Bool = false,
        stressActive: Bool = false,
        sleepIssuesActive: Bool = false,
        noneActive: Bool = false,
        sleep: SleepRating? = nil,
        stress: StressRating? = nil,
        mood: MoodRating? = nil
    ) {
        self.date = Calendar.current.startOfDay(for: date)
        self.value = value
        self.itchActive = itchActive
        self.stressActive = stressActive
        self.sleepIssuesActive = sleepIssuesActive
        self.noneActive = noneActive
        self.sleepRaw = sleep?.rawValue
        self.stressRaw = stress?.rawValue
        self.moodRaw = mood?.rawValue
    }

    public var sleep: SleepRating? {
        get { sleepRaw.flatMap(SleepRating.init(rawValue:)) }
        set { sleepRaw = newValue?.rawValue }
    }

    public var stress: StressRating? {
        get { stressRaw.flatMap(StressRating.init(rawValue:)) }
        set { stressRaw = newValue?.rawValue }
    }

    public var mood: MoodRating? {
        get { moodRaw.flatMap(MoodRating.init(rawValue:)) }
        set { moodRaw = newValue?.rawValue }
    }

    /// Read a binary symptom via key path so chip handlers can stay
    /// metric-agnostic.
    public func isActive(for metric: ShedBinaryMetric) -> Bool {
        switch metric {
        case .itch:        return itchActive
        case .stress:      return stressActive
        case .sleepIssues: return sleepIssuesActive
        case .none:        return noneActive
        }
    }

    public func setActive(_ active: Bool, for metric: ShedBinaryMetric) {
        switch metric {
        case .itch:        itchActive = active
        case .stress:      stressActive = active
        case .sleepIssues: sleepIssuesActive = active
        case .none:        noneActive = active
        }
    }

    /// Flip a chip, enforcing the `.none` ↔ affirmative mutual
    /// exclusion. Activating `.none` clears the three symptom flags;
    /// activating any symptom clears `.none`. Deactivating a chip
    /// (re-tapping an already-active one) leaves the others alone so
    /// the user can wind back to "nothing affirmed" without losing
    /// state on adjacent chips.
    public func toggle(_ metric: ShedBinaryMetric) {
        let willBeActive = !isActive(for: metric)
        if willBeActive {
            switch metric {
            case .none:
                itchActive = false
                stressActive = false
                sleepIssuesActive = false
            case .itch, .stress, .sleepIssues:
                noneActive = false
            }
        }
        setActive(willBeActive, for: metric)
    }

    /// True once the user has affirmatively touched the binary chip
    /// section — either reporting at least one symptom or explicitly
    /// saying nothing is happening. Drives the picker auto-collapse
    /// (we only collapse when shedding is set AND this is true).
    public var hasAnyBinarySignal: Bool {
        itchActive || stressActive || sleepIssuesActive || noneActive
    }
}

// MARK: - Binary metric enum

/// The non-scale symptoms the user toggles on/off per day. Excludes
/// shedding deliberately — shedding is a 1–5 scale and has its own
/// dedicated picker, not a yes/no chip.
///
/// Order matters for UI rendering — `allCases` is what the chip flow
/// iterates, so `.none` deliberately sits LAST so it visually anchors
/// the row as a "or, nothing today" escape hatch instead of leading
/// the user with a dismissal option before they've considered the
/// affirmative chips.
public enum ShedBinaryMetric: String, CaseIterable, Identifiable, Sendable {
    case itch
    case stress
    case sleepIssues
    case none

    public var id: String { rawValue }

    /// Short chip label.
    public var label: String {
        switch self {
        case .itch:        return "Itch"
        case .stress:      return "Stress"
        case .sleepIssues: return "Sleep issues"
        case .none:        return "None"
        }
    }

    /// Long-form label used in the collapsed summary so "None" reads
    /// as a complete thought rather than a chip orphan. The other
    /// chips just reuse their short label.
    public var summaryLabel: String {
        switch self {
        case .none: return "No symptoms"
        default:    return label
        }
    }

    /// SF Symbol shown next to the label in the chip. Picked to be
    /// quickly readable at chip scale — no thin line weights.
    public var symbolName: String {
        switch self {
        case .itch:        return "sparkle"
        case .stress:      return "bolt.fill"
        case .sleepIssues: return "moon.zzz.fill"
        case .none:        return "checkmark.circle.fill"
        }
    }

    /// The affirmative symptoms (everything except `.none`). Used by
    /// the chip flow when we want to render the "yes/no" symptoms
    /// separately from the explicit nothing-today chip.
    public static var affirmativeCases: [ShedBinaryMetric] {
        allCases.filter { $0 != .none }
    }
}

//
//  TrendRecommendation.swift
//  Petalo — Domain / Personalization
//
//  Pure value type that turns a user's daily shed logs into a
//  recommendation card on the Timeline tab. Stays in the domain layer
//  so the card view does zero math and so the same recommendation
//  could power a Today nudge or a notification body later without
//  reimplementing the trend logic.
//
//  Spec (May 2026):
//   • Recommendations only appear once the trendline itself is
//     unlocked — same threshold the chart uses (≥ 7 distinct logged
//     shedding days, see TimelineShedHistoryCard.unlockThreshold).
//   • Direction is decided by comparing the most recent 2 logged
//     days (the "signal" window the user actually feels) against the
//     5 days right before them (the "baseline" stretch from inside
//     the same 7-day window).
//   • A neutral band of ±`neutralThreshold` (default 0.4 on the 1–5
//     shedding scale) catches small day-to-day noise so the card
//     doesn't whipsaw between Up and Down on every single new log.
//     0.4 matches the threshold the existing TimelineShedHistoryCard
//     uses for its voice-line ("a heavier stretch" / "the pace is
//     easing") — keeping them in sync means the chart caption and
//     the card never contradict each other.
//
//  Why a 2-day signal vs 5-day baseline (and not just today-vs-yesterday)
//  ---------------------------------------------------------------------
//  Two-data-point slopes are catastrophically noisy on a 1–5 scale:
//  a single bad ponytail day would flip the recommendation. Averaging
//  two days against five gives the card enough signal to be honest
//  ("yes, the last two have been heavier than the prior stretch")
//  without being twitchy.
//
//  Why three messages, not many
//  ----------------------------
//  Brand §3.1: "one action per surface, expert-friend, never alarmist."
//  Three deterministic messages (one per direction) is a feature, not a
//  limitation — the user shouldn't feel like Petalo is generating fresh
//  copy from their data. They should feel like Petalo always says the
//  same calm three things, and which one fits today depends only on the
//  trend. Predictability IS the trust.
//

import Foundation

// MARK: - Direction

public enum TrendDirection: String, Sendable {
    /// Shedding is heavier in the recent window than in the baseline.
    case up
    /// Shedding is easing in the recent window vs the baseline.
    case down
    /// Recent window sits inside the neutral band around the baseline.
    case neutral

    /// Short analytics tag — kept ASCII / lowercase so it slots into
    /// TelemetryDeck payloads without escaping.
    public var analyticsTag: String { rawValue }
}

// MARK: - Recommendation

public struct TrendRecommendation: Equatable, Sendable {

    public let direction: TrendDirection

    /// Tracked uppercase eyebrow. Same for all three directions so the
    /// card feels like one recurring surface, not a different card per
    /// trend.
    public let eyebrow: String

    /// The bold headline. One line, period-terminated.
    public let headline: String

    /// Two-to-three sentence body in Bloom voice. Markdown-with-**bold**
    /// for the one phrase to emphasize per card.
    public let body: String

    /// CTA pill label. Verb-first, calm.
    public let actionLabel: String

    /// `LearnModule.id` to open when the CTA (or the card itself) is
    /// tapped. Routed via a sheet in TrendRecommendationCard so the
    /// user stays in the Timeline tab.
    public let actionModuleID: String

    // MARK: - Builder

    /// Build a recommendation from a user's daily shed logs, or `nil`
    /// when there isn't enough data to recommend honestly.
    ///
    /// - Parameters:
    ///   - logs: All `ShedLog` rows. Order doesn't matter — we sort.
    ///   - unlockThreshold: Minimum distinct shedding-bearing days
    ///     before we'll show ANY recommendation. Mirrors the chart's
    ///     own unlock gate (default 7).
    ///   - recentWindowDays: How many trailing days form the signal
    ///     (default 2).
    ///   - baselineWindowDays: How many days right before the signal
    ///     form the baseline (default 5 → completes the 7-day window).
    ///   - neutralThreshold: Absolute delta below which we declare
    ///     "neutral" (default 0.4 on the 1–5 scale).
    ///   - now: Injectable clock for tests + AppClock time travel.
    ///
    /// Returns `nil` when:
    ///   • Fewer than `unlockThreshold` shedding-bearing logs exist.
    ///   • The recent window can't be fully populated (e.g., user
    ///     logged 7 days but the last log is 5 days old — we don't
    ///     have "the past 2 days" to recommend from).
    ///   • The baseline window is empty (defensive — shouldn't happen
    ///     once unlockThreshold is met).
    public static func from(
        logs: [ShedLog],
        unlockThreshold: Int = 7,
        recentWindowDays: Int = 2,
        baselineWindowDays: Int = 5,
        neutralThreshold: Double = 0.4,
        now: Date = AppClock.now
    ) -> TrendRecommendation? {

        // Reduce to (day, value) for ROWS THAT HAVE SHEDDING — binary-
        // only days don't count toward the unlock gate or the trend
        // calculation (we can't plot what we don't have).
        let calendar = Calendar.current
        let shedded = logs.compactMap { log -> (day: Date, value: Int)? in
            guard let v = log.value else { return nil }
            return (calendar.startOfDay(for: log.date), v)
        }
        guard shedded.count >= unlockThreshold else { return nil }

        let sorted = shedded.sorted { $0.day < $1.day }

        // Recent window — must be fully populated. If the user's latest
        // log is older than `recentWindowDays - 1` days from `now`, we
        // bail out: the recommendation would be stale.
        guard sorted.count >= recentWindowDays else { return nil }
        let recent = Array(sorted.suffix(recentWindowDays))
        let latestDay = recent.last!.day
        let today = calendar.startOfDay(for: now)
        let daysSinceLatest = calendar.dateComponents([.day], from: latestDay, to: today).day ?? 0
        // Allow up to 1 day of latency (today might be unlogged yet at 9am).
        // Beyond that, the "past 2 days" framing is no longer truthful.
        guard daysSinceLatest <= 1 else { return nil }

        // Baseline = up to `baselineWindowDays` immediately before the
        // recent window. Clamped against the start of the data set so
        // a user with exactly 7 logs gets a 5-day baseline; a user
        // with more gets the most recent 5 from inside the 7-day box.
        let baselineEnd = sorted.count - recentWindowDays
        let baselineStart = max(0, baselineEnd - baselineWindowDays)
        guard baselineStart < baselineEnd else { return nil }
        let baseline = Array(sorted[baselineStart..<baselineEnd])

        let recentAvg = recent.map { Double($0.value) }.average ?? 0
        let baselineAvg = baseline.map { Double($0.value) }.average ?? 0
        let delta = recentAvg - baselineAvg

        let direction: TrendDirection
        if abs(delta) < neutralThreshold {
            direction = .neutral
        } else if delta > 0 {
            direction = .up
        } else {
            direction = .down
        }

        return content(for: direction)
    }

    // MARK: - Copy table
    //
    // Three deterministic messages keyed by direction. Reviewed
    // against Brand §3.1 ("expert-friend, never alarmist") and
    // Brand §10 (never use "panic"/"alarm" framing for shedding —
    // it's a process, not a problem). All three end on an action
    // the user can actually take TODAY.

    static func content(for direction: TrendDirection) -> TrendRecommendation {
        switch direction {
        case .up:
            return TrendRecommendation(
                direction: .up,
                eyebrow: "TRENDLINE",
                headline: "A heavier stretch this week.",
                body: "Postpartum shedding doesn't ease in a straight line. A two-day uptick sits well inside the **normal noise** of a recovering scalp. Worth noting what changed: sleep, stress, a tight ponytail day. Nothing to fix tonight.",
                actionLabel: "Why this is normal",
                actionModuleID: "wh_month4"
            )

        case .down:
            return TrendRecommendation(
                direction: .down,
                eyebrow: "TRENDLINE",
                headline: "The pace is easing.",
                body: "Your last two days are lighter than the stretch before. Keep the routine that got you here: same wash cadence, same gentle hair-up rest, same daily log. **Consistency is what makes the trend stick.**",
                actionLabel: "How long this takes",
                actionModuleID: "wh_how_long"
            )

        case .neutral:
            return TrendRecommendation(
                direction: .neutral,
                eyebrow: "TRENDLINE",
                headline: "Holding steady.",
                body: "No big swings either way over the past two days. **That's quietly good news.** Recovery shows up as predictability long before it shows up in the mirror. Keep logging — the trendline rewards the boring days.",
                actionLabel: "Why steady matters",
                actionModuleID: "wh_cycle"
            )
        }
    }
}

// MARK: - Local average

private extension Array where Element == Double {
    var average: Double? {
        isEmpty ? nil : reduce(0, +) / Double(count)
    }
}

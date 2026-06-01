//
//  TimelineShedHistoryCard.swift
//  Petalo — Features / Timeline / Components
//
//  The "Recovery curve card" sized for the Timeline tab — per Flows §11
//  S-TL-01 card 2: a 12–16 week rolling view, single rose line on a sage
//  area-fill, no gridlines, weekly averages, no Y-axis numerics.
//
//  This is the calmest chart in the app. If `calmMode` is on (Flows §11
//  S-TL-04), we render only a soft shape — no individual data points, no
//  caption numerics.
//
//      ┌───────────────────────────────────────────────────────┐
//      │ 12 WEEKS OF YOU                                    ✿  │  ← eyebrow
//      │ A gentle rise into the peak, then quiet.              │  ← voice line
//      │                                                        │
//      │              ╭╮                                        │
//      │         ╭───╯ ╰─╮              (rose line)             │
//      │     ╭──╯        ╰──╮                                   │
//      │ ───╯                ╰────╮      (sage area-fill)       │
//      │                          ╰──────                       │
//      │                                                        │
//      └───────────────────────────────────────────────────────┘
//
//  Brand §12 — no gridlines, no axis numerals, one bold line, one fill.
//
//  Precision: daily vs. weekly
//  ---------------------------
//  Early on (< `dailyToWeeklySwitchDays` logged days, default 28) the
//  chart shows one point per logged day. That's the only way the
//  user actually sees the trend their first week of data describes —
//  weekly averaging collapses 7 days into a single point on day 7,
//  which reads as "the app lost my data."
//
//  Once they cross 4 weeks of logs we switch to weekly averages, the
//  long-term calm-aesthetic shape the brand spec called out (Brand §12).
//  Both modes use the same chart chrome so the transition isn't a
//  layout shock — only the underlying sample density and the eyebrow
//  copy change.
//
//  Locked state
//  ------------
//  Trends are only meaningful with ≥ `unlockThreshold` days of logs
//  (default 7). Before that, we render a blurred *synthetic* preview
//  chart with a centered "Trends appear after 7 days of logging"
//  overlay + progress pip ("3 of 7 days"). Rationale (Brand §3 + §16 —
//  "expert-friend, never alarmist"):
//   • Don't show a real chart with one or two points — it reads as
//     "your data is too thin to matter" rather than "this is just the
//     beginning."
//   • The blurred synthetic preview sells the feature without lying
//     about the user's own data — it visibly differs from the real
//     unlocked state (heavy blur + lock chrome).
//   • Progress chip gives the user a concrete reason to come back
//     ("4 of 7 days") instead of a vague "log more."
//

import SwiftUI
import Charts

struct TimelineShedHistoryCard: View {

    /// Most-recent first or most-recent last — caller doesn't matter; we sort.
    let logs: [ShedLog]
    /// When `true`, hide all numerics + the trend caption (Flows §11 S-TL-04).
    var calmMode: Bool = false

    /// How many weeks back to render. Spec: 12–16. We default to 12.
    /// In daily-precision mode this becomes the lookback in `weeksBack * 7`
    /// days. In weekly-averages mode this is the number of weekly buckets.
    var weeksBack: Int = 12

    /// Minimum distinct logged days before we unlock the real chart. Tunable
    /// here so QA / future A/B can move it without spelunking the body.
    var unlockThreshold: Int = 7

    /// Distinct logged days at which we flip from daily points to
    /// weekly averages. 28 days = 4 weeks, which is dense enough that
    /// weekly bucketing actually has data per bucket. Below that we
    /// stay on daily points so the user can see every day they
    /// logged. Tunable for tests / future A/B.
    var dailyToWeeklySwitchDays: Int = 28

    var body: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.md) {
            header
            chartArea
                .frame(height: 110)
            if !calmMode { footer }
        }
        .padding(PetaloSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
    }

    /// Switchboard between the real chart and the blurred locked preview.
    /// Keeps the card's outer height stable across the unlock threshold so
    /// the page doesn't reflow the moment the user logs their seventh day.
    @ViewBuilder
    private var chartArea: some View {
        if isUnlocked {
            chart
        } else {
            lockedChart
        }
    }

    // MARK: - Header / footer

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(eyebrowLine)
                    .font(.system(size: 11, weight: .semibold, design: .default))
                    .tracking(0.8)
                    .foregroundStyle(PetaloColors.Quiet.accent)
                Text(headlineLine)
                    .font(PetaloTypography.Bloom.title(20))
                    .foregroundStyle(PetaloColors.Quiet.label)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
            }
            Spacer()
            PetalMark(size: 22, rotation: .degrees(-6))
                .opacity(0.65)
        }
    }

    @ViewBuilder
    private var footer: some View {
        if isUnlocked {
            unlockedFooter
        } else {
            lockedFooter
        }
    }

    @ViewBuilder
    private var unlockedFooter: some View {
        HStack {
            Text(footerScaleCaption)
                .font(.system(.caption, design: .default))
                .foregroundStyle(PetaloColors.Quiet.labelSecondary)
            Spacer()
            // Tiny anchors so the user can mentally place themselves on the
            // x-axis without us shouting numbers.
            Text(leftAnchorLabel)
                .font(.system(.caption2, design: .default).weight(.medium))
                .foregroundStyle(PetaloColors.Quiet.labelSecondary)
            Spacer().frame(width: 80)
            Text("now")
                .font(.system(.caption2, design: .default).weight(.medium))
                .foregroundStyle(PetaloColors.Quiet.labelSecondary)
        }
    }

    /// "Daily picks" while we're showing per-day points; switches to
    /// "Weekly averages" once we have enough data for the smoothed view.
    private var footerScaleCaption: String {
        isDailyMode
            ? "Daily picks · no numerics by design"
            : "Weekly averages · no numerics by design"
    }

    /// Left x-axis anchor — "7d ago" while sparse, "12w ago" once we're
    /// running on weekly buckets.
    private var leftAnchorLabel: String {
        if isDailyMode {
            // Match the visible lookback, not the literal weeksBack —
            // a user with 7 days of data sees "7d ago" instead of
            // "84d ago" which would be misleading.
            let days = max(1, dailyXDomainSpan)
            return "\(days)d ago"
        }
        return "\(weeksBack)w ago"
    }

    /// "3 of 7 days · keep going" — concrete next-step framing so the
    /// user knows exactly when the chart will land instead of feeling
    /// vaguely gated.
    @ViewBuilder
    private var lockedFooter: some View {
        HStack {
            Text("\(loggedDayCount) of \(unlockThreshold) days · keep going")
                .font(.system(.caption, design: .default))
                .foregroundStyle(PetaloColors.Quiet.labelSecondary)
            Spacer()
        }
    }

    /// Bloom voice line — describes the shape of the curve in calm prose
    /// rather than dropping a number. Brand §3.1. Switches to a forward-
    /// looking invitation while the chart is locked so the headline
    /// doesn't make a confident claim about a trend we don't have yet.
    private var headlineLine: String {
        guard isUnlocked else {
            return "Your trend will land here."
        }
        guard !samples.isEmpty else {
            return "Your story will land here."
        }
        // Compare the most recent third of samples against the prior
        // third — works at both daily and weekly resolution because we
        // shape the bucket size to the data we have.
        let n = samples.count
        let chunk = max(1, n / 3)
        let recentAvg = samples.suffix(chunk).map(\.value).average ?? 0
        let earlierAvg = samples.prefix(chunk).map(\.value).average ?? 0
        if recentAvg < earlierAvg - 0.4 { return "The pace is easing." }
        if recentAvg > earlierAvg + 0.4 { return "A heavier stretch — that's normal." }
        return isDailyMode
            ? "Holding steady so far."
            : "Holding steady — no surprises this week."
    }

    /// Eyebrow label adapts to the data we have. While locked it teases.
    /// While in daily-precision mode it counts logged days so the user
    /// sees their effort acknowledged. Once we're on weekly averages
    /// we land on the original "12 WEEKS OF YOU" framing.
    private var eyebrowLine: String {
        if !isUnlocked { return "YOUR TREND" }
        if isDailyMode { return "\(loggedDayCount) DAYS OF YOU" }
        return "\(weeksBack) WEEKS OF YOU"
    }

    // MARK: - Unlock status

    /// Counts only logs where shedding (the chart-bearing metric) is
    /// actually set. A user who only tapped Itch / Stress / Sleep on a
    /// given day shouldn't unlock the shedding chart — we'd have no
    /// data to plot. Row count is already distinct-day because
    /// `ShedLog.date` is `@Attribute(.unique)`.
    private var loggedDayCount: Int {
        logs.lazy.filter { $0.value != nil }.count
    }

    private var isUnlocked: Bool { loggedDayCount >= unlockThreshold }

    // MARK: - Locked chart (blurred synthetic preview + overlay)

    /// Blurred synthetic chart so the locked state visibly differs from
    /// the unlocked one (you can't mistake a thick rose smudge for a
    /// real trend). The overlay sits on top of the blur so the call to
    /// action stays crisp.
    private var lockedChart: some View {
        ZStack {
            syntheticPreviewChart
                .blur(radius: 14)
                .opacity(0.55)
                .allowsHitTesting(false)
                .accessibilityHidden(true)

            VStack(spacing: 6) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(PetaloColors.Quiet.accent)
                Text("Trends appear after \(unlockThreshold) days of logging")
                    .font(.system(size: 13, weight: .semibold, design: .default))
                    .foregroundStyle(PetaloColors.Quiet.label)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .padding(.horizontal, PetaloSpacing.sm)
        }
    }

    /// A deliberately generic bell curve — rises, peaks, eases. Same
    /// shape regardless of the user's data so the locked preview can't
    /// be misread as a real trend.
    private var syntheticPreviewChart: some View {
        let previewSamples: [ChartSample] = (0...weeksBack).map { i in
            let x = Double(i)
            let progress = x / Double(weeksBack)
            let bell = max(0.0, 1.0 - pow((progress - 0.55) * 2.2, 2))
            return ChartSample(xOffset: x, value: 1.5 + bell * 3.3)
        }
        return Chart {
            ForEach(previewSamples) { sample in
                AreaMark(
                    x: .value("X", sample.xOffset),
                    y: .value("Avg", sample.value)
                )
                .interpolationMethod(.monotone)
                .foregroundStyle(
                    LinearGradient(
                        colors: [PetaloColors.Quiet.sage.opacity(0.45),
                                 PetaloColors.Quiet.sage.opacity(0.05)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                LineMark(
                    x: .value("X", sample.xOffset),
                    y: .value("Avg", sample.value)
                )
                .interpolationMethod(.monotone)
                .foregroundStyle(PetaloColors.Bloom.roseDeep)
                .lineStyle(StrokeStyle(lineWidth: 2.4, lineCap: .round))
            }
        }
        .chartXScale(domain: 0...Double(weeksBack))
        .chartYScale(domain: 0...5.6)
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
    }

    // MARK: - Chart

    private var chart: some View {
        Chart {
            ForEach(samples) { sample in
                AreaMark(
                    x: .value("X", sample.xOffset),
                    y: .value("Avg", sample.value)
                )
                .interpolationMethod(.monotone)
                .foregroundStyle(
                    LinearGradient(
                        colors: [PetaloColors.Quiet.sage.opacity(0.45),
                                 PetaloColors.Quiet.sage.opacity(0.05)],
                        startPoint: .top, endPoint: .bottom
                    )
                )

                LineMark(
                    x: .value("X", sample.xOffset),
                    y: .value("Avg", sample.value)
                )
                .interpolationMethod(.monotone)
                .foregroundStyle(PetaloColors.Bloom.roseDeep)
                .lineStyle(StrokeStyle(lineWidth: 2.4, lineCap: .round))
            }

            // In daily-precision mode we also dot every logged day so
            // the user can visually count their picks. In weekly mode
            // we keep the original single emphasis dot on the latest
            // bucket — too many dots on a weekly chart reads as noise.
            if !calmMode {
                if isDailyMode {
                    ForEach(samples) { sample in
                        PointMark(
                            x: .value("X", sample.xOffset),
                            y: .value("Avg", sample.value)
                        )
                        .foregroundStyle(PetaloColors.Bloom.roseDeep)
                        .symbolSize(36)
                    }
                } else if let last = samples.last {
                    PointMark(
                        x: .value("X", last.xOffset),
                        y: .value("Avg", last.value)
                    )
                    .foregroundStyle(PetaloColors.Bloom.roseDeep)
                    .symbolSize(60)
                }
            }
        }
        // X: tight to actual data range so the curve hugs both edges
        // of the plot area. Falling back to the full lookback range
        // when we have nothing keeps the empty-state from collapsing.
        .chartXScale(domain: xDomain)
        // Y: extra headroom above the max observed value. With max=5
        // (the clamp ceiling on ShedLog.value) the rose line sits at
        // the very top edge and the round stroke cap gets sliced off
        // by the plot bounds. 0.6 of breathing room keeps the peak
        // intact without making the curve look small.
        .chartYScale(domain: 0...yDomainMax)
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
    }

    private var xDomain: ClosedRange<Double> {
        guard let first = samples.first?.xOffset,
              let last = samples.last?.xOffset,
              first < last else {
            // Single-point or empty fallback. Use a tight ±0.5 window
            // around the lone sample so it lands center-ish instead of
            // pinning to either edge.
            if let only = samples.first?.xOffset {
                return (only - 0.5)...(only + 0.5)
            }
            return 0...Double(weeksBack)
        }
        return first...last
    }

    private var yDomainMax: Double {
        let observed = samples.map(\.value).max() ?? 0
        return Swift.max(observed, 5) + 0.6
    }

    // MARK: - Card

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(PetaloColors.Quiet.backgroundSecondary)
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(PetaloColors.Bloom.peach.opacity(0.35), lineWidth: 0.5)
            )
            .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.05), radius: 12, x: 0, y: 4)
    }

    // MARK: - Samples (daily ↔ weekly precision)

    /// Plot point. `xOffset` grows left-to-right: smaller numbers are
    /// further in the past, larger numbers are nearer "now." The unit
    /// is days in daily-mode and weeks in weekly-mode — the chart
    /// doesn't care which because we hide the axis numerals (Brand §12).
    private struct ChartSample: Identifiable {
        let id = UUID()
        let xOffset: Double
        let value: Double
    }

    /// Below the daily→weekly threshold we render one point per logged
    /// day. The user with 7 days of data gets 7 points and an actual
    /// trendline instead of a single weekly-averaged dot.
    private var isDailyMode: Bool {
        loggedDayCount < dailyToWeeklySwitchDays
    }

    /// Visible lookback span in days, used by the daily-mode footer
    /// caption. We anchor it to "oldest logged day → today" so the
    /// label tracks what the user actually sees on the chart, not
    /// the maximum theoretical window.
    private var dailyXDomainSpan: Int {
        guard let oldest = dailySamples.first?.xOffset,
              let newest = dailySamples.last?.xOffset else { return 0 }
        return Int(newest - oldest)
    }

    /// Active sample set — daily points when sparse, weekly averages
    /// when dense. Both modes return points sorted oldest → newest so
    /// the line + area marks draw in the expected direction.
    private var samples: [ChartSample] {
        isDailyMode ? dailySamples : weeklySamples
    }

    /// One sample per logged day, in the lookback window. Bucketing
    /// every chart-bearing log keeps the rose line as a literal
    /// trendline through the user's actual picks — no averaging away
    /// the day-to-day variation that's the whole point of logging.
    private var dailySamples: [ChartSample] {
        guard !logs.isEmpty else { return [] }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: AppClock.now)
        let lookbackDays = weeksBack * 7
        return logs
            .compactMap { log -> ChartSample? in
                guard let shed = log.value else { return nil }
                let days = calendar.dateComponents([.day], from: log.date, to: today).day ?? 0
                guard days >= 0, days <= lookbackDays else { return nil }
                // Flip so oldest = small x, today = large x.
                return ChartSample(xOffset: Double(lookbackDays - days), value: Double(shed))
            }
            .sorted { $0.xOffset < $1.xOffset }
    }

    /// One sample per logged week, averaging shedding values across
    /// the days inside each week. Used once the user has crossed the
    /// daily→weekly switch threshold (Brand §12 — calm long-term shape).
    private var weeklySamples: [ChartSample] {
        guard !logs.isEmpty else { return [] }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: AppClock.now)
        guard let cutoff = calendar.date(byAdding: .weekOfYear, value: -weeksBack, to: today) else {
            return []
        }

        let filtered = logs.filter { $0.date >= cutoff && $0.value != nil }
        var buckets: [Int: [Int]] = [:]
        for log in filtered {
            guard let shed = log.value else { continue }
            let days = calendar.dateComponents([.day], from: log.date, to: today).day ?? 0
            let weeksAgo = days / 7
            let offset = max(0, weeksBack - weeksAgo)
            buckets[offset, default: []].append(shed)
        }

        return buckets
            .sorted(by: { $0.key < $1.key })
            .map { (key, values) in
                ChartSample(xOffset: Double(key), value: values.average ?? 0)
            }
    }
}

private extension Array where Element == Int {
    var average: Double? {
        guard !isEmpty else { return nil }
        return Double(reduce(0, +)) / Double(count)
    }
}

private extension Array where Element == Double {
    var average: Double? {
        guard !isEmpty else { return nil }
        return reduce(0, +) / Double(count)
    }
}

// MARK: - Preview

#Preview("With logs") {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: .now)
    let logs: [ShedLog] = (0..<70).compactMap { offset in
        guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
        let progress = 1.0 - Double(offset) / 70.0
        let bell = max(0.0, 1.0 - pow((progress - 0.55) * 2.2, 2))
        let value = max(1, min(5, Int(2 + bell * 3)))
        return ShedLog(date: date, value: value)
    }
    return ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        TimelineShedHistoryCard(logs: logs)
            .padding(PetaloSpacing.screenHorizontal)
    }
}

#Preview("Empty") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        TimelineShedHistoryCard(logs: [])
            .padding(PetaloSpacing.screenHorizontal)
    }
}

#Preview("Locked · 3 of 7") {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: .now)
    let logs: [ShedLog] = (0..<3).compactMap { offset in
        guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
        return ShedLog(date: date, value: 3)
    }
    return ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        TimelineShedHistoryCard(logs: logs)
            .padding(PetaloSpacing.screenHorizontal)
    }
}

#Preview("Calm mode") {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: .now)
    let logs: [ShedLog] = (0..<70).compactMap { offset in
        guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
        return ShedLog(date: date, value: Int.random(in: 1...4))
    }
    return ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        TimelineShedHistoryCard(logs: logs, calmMode: true)
            .padding(PetaloSpacing.screenHorizontal)
    }
}

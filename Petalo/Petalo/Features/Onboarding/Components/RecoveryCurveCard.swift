//
//  RecoveryCurveCard.swift
//  Petalo — Features / Onboarding / Components
//
//  QUITTR-style two-curve comparison chart, Petalo-themed:
//
//      ┌────────────────────────────────────────┐
//      │  Recovery curve                  ✿     │   ← title + petal mark
//      │  ● tracked  ● untracked                │   ← legend
//      │                                         │
//      │                       ● week 32         │
//      │                  ╭───╯                  │ ← sage "With Petalo"
//      │            ╭────╯                       │
//      │       ╭───╯       ⬇ peak shedding       │
//      │   ───╯           ╱╲       ╲             │ ← rose "Without"
//      │                 ╱  ╲       ╲___         │
//      │                                         │
//      │   wk 0      wk 12      wk 26     wk 52  │
//      └────────────────────────────────────────┘
//
//  Honors Brand §12 (no gridlines, soft axis labels, area fill only on the
//  sage curve, single annotation per curve max). Renders Apple Swift Charts
//  with two `LineMark` series. The Inferno watercolor shader pass lands in
//  a follow-up (Tech §4.3).
//

import SwiftUI
import Charts

struct RecoveryCurveCard: View {

    let curve: PersonalizedRecoveryCurve
    /// `.bright` for use on light backgrounds (TimelineReveal Bloom mode).
    /// `.dark` for use on the midnight Bloom mode (QUITTR-style).
    var palette: Palette = .dark

    enum Palette {
        case dark, bright

        var cardBackground: Color {
            switch self {
            case .dark:   return Color(hex: 0x1B1311)
            case .bright: return PetaloColors.Bloom.cream
            }
        }
        var titleColor: Color {
            switch self {
            case .dark:   return Color.white
            case .bright: return PetaloColors.Bloom.ink
            }
        }
        var subtitleColor: Color {
            switch self {
            case .dark:   return Color.white.opacity(0.65)
            case .bright: return PetaloColors.Bloom.inkSoft
            }
        }
        var axisColor: Color {
            switch self {
            case .dark:   return Color.white.opacity(0.45)
            case .bright: return PetaloColors.Bloom.inkSoft
            }
        }
        var trackedColor: Color { PetaloColors.Quiet.sage }
        var untrackedColor: Color { PetaloColors.Bloom.roseDeep }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.md) {
            header
            chart
                .frame(height: 200)
            legend
        }
        .padding(PetaloSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(palette.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(palette == .dark ? 0.08 : 0.0), lineWidth: 1)
        )
        .shadow(color: .black.opacity(palette == .dark ? 0.35 : 0.08),
                radius: 20, x: 0, y: 10)
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Your recovery curve")
                    .font(.system(.headline, design: .default).weight(.semibold))
                    .foregroundStyle(palette.titleColor)
                Text("Tracked vs. untracked, weeks 0–52")
                    .font(.system(.caption, design: .default))
                    .foregroundStyle(palette.subtitleColor)
            }
            Spacer()
            PetalMark(size: 24, rotation: .degrees(-6))
                .opacity(0.9)
        }
    }

    // MARK: - Chart

    private var chart: some View {
        Chart {
            ForEach(samples) { s in
                AreaMark(
                    x: .value("Week", s.week),
                    y: .value("Tracked", s.tracked)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [palette.trackedColor.opacity(0.45), palette.trackedColor.opacity(0.05)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .interpolationMethod(.monotone)

                LineMark(
                    x: .value("Week", s.week),
                    y: .value("Tracked", s.tracked),
                    series: .value("Series", "tracked")
                )
                .foregroundStyle(palette.trackedColor)
                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .interpolationMethod(.monotone)

                LineMark(
                    x: .value("Week", s.week),
                    y: .value("Untracked", s.untracked),
                    series: .value("Series", "untracked")
                )
                .foregroundStyle(palette.untrackedColor)
                .lineStyle(StrokeStyle(lineWidth: 2.0, dash: [4, 4], dashPhase: 0))
                .interpolationMethod(.monotone)
            }

            // You-are-here dot on the tracked curve.
            PointMark(
                x: .value("Week", curve.currentWeek),
                y: .value("Tracked", tracked(at: Double(curve.currentWeek)))
            )
            .foregroundStyle(palette.trackedColor)
            .symbolSize(120)
            .annotation(position: .top, alignment: .center, spacing: 6) {
                youAreHereTag
            }

            // Stabilization marker on the tracked curve.
            PointMark(
                x: .value("Week", curve.stabilizationWeek),
                y: .value("Tracked", tracked(at: Double(curve.stabilizationWeek)))
            )
            .foregroundStyle(palette.trackedColor.opacity(0.45))
            .symbolSize(60)

            // Regrowth marker (gold) at end of the tracked curve.
            PointMark(
                x: .value("Week", curve.regrowthWeek),
                y: .value("Tracked", tracked(at: Double(curve.regrowthWeek)))
            )
            .foregroundStyle(PetaloColors.Bloom.gold)
            .symbolSize(80)
        }
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks(values: [0, 12, 26, 39, 52]) { value in
                AxisGridLine().foregroundStyle(.clear)
                if let v = value.as(Int.self) {
                    AxisValueLabel("wk \(v)")
                        .font(.system(.caption2, design: .default))
                        .foregroundStyle(palette.axisColor)
                }
            }
        }
        .chartYScale(domain: 0...1.15)
    }

    private var youAreHereTag: some View {
        Text("You are here")
            .font(.system(.caption2, design: .default).weight(.semibold))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule().fill(PetaloColors.Quiet.sage)
            )
    }

    // MARK: - Legend

    private var legend: some View {
        HStack(spacing: PetaloSpacing.md) {
            legendDot(color: palette.trackedColor, label: "Tracked with Petalo")
            legendDot(color: palette.untrackedColor, label: "Untracked", dashed: true)
        }
        .font(.system(.caption, design: .default))
        .foregroundStyle(palette.subtitleColor)
    }

    private func legendDot(color: Color, label: String, dashed: Bool = false) -> some View {
        HStack(spacing: 6) {
            if dashed {
                DashedSwatch()
                    .stroke(color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [3, 3]))
                    .frame(width: 18, height: 3)
            } else {
                Capsule()
                    .fill(color)
                    .frame(width: 18, height: 3)
            }
            Text(label)
        }
    }

    /// Single horizontal line through the middle of the bounding rect.
    /// Used so the dashed legend swatch actually renders (a stroked
    /// `Rectangle()` at height 0 collapses and disappears, which is why
    /// the untracked key was missing).
    private struct DashedSwatch: Shape {
        func path(in rect: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: 0, y: rect.midY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            return p
        }
    }

    // MARK: - Curve sampling

    private struct Sample: Identifiable {
        let id = UUID()
        let week: Int
        let tracked: Double
        let untracked: Double
    }

    private var samples: [Sample] {
        (0...52).map { wk in
            Sample(week: wk,
                   tracked: tracked(at: Double(wk)),
                   untracked: untracked(at: Double(wk)))
        }
    }

    /// "With Petalo": gentle bell curve that decays into a low regrowth
    /// plateau by `regrowthWeek`. Y is unitless (Brand §12).
    private func tracked(at week: Double) -> Double {
        let peak = Double(curve.peakWeek)
        let stabilization = Double(curve.stabilizationWeek)
        let regrowth = Double(curve.regrowthWeek)

        let rise = pow(min(week / max(peak, 1), 1.0), 2.0)
        let fallStart = max(0, week - peak)
        let fall = pow(fallStart / max(stabilization - peak, 1), 1.5) * 0.7
        let plateau = max(0, week - stabilization) / max(regrowth - stabilization, 1) * 0.2
        let raw = max(0.0, 1.0 - fall - plateau) * min(rise, 1.0)
        return raw + 0.15 // baseline floor
    }

    /// "Without intervention": same shape but a higher plateau (less
    /// visible improvement) and a softer fall — purely illustrative.
    private func untracked(at week: Double) -> Double {
        let base = tracked(at: week)
        let week = week
        // Higher floor; slower fall.
        return min(1.05, base * 0.85 + 0.40 - 0.10 * sin(week / 6))
    }
}

private func previewCurve() -> PersonalizedRecoveryCurve {
    PersonalizedRecoveryCurve(
        peakWeek: 20,
        stabilizationWeek: 26,
        regrowthWeek: 36,
        currentWeek: 16,
        phaseLabel: "Peak shedding",
        weeksUntilStabilization: 10,
        weeksUntilRegrowth: 20
    )
}

#Preview("Dark / midnight bloom") {
    ZStack {
        BloomBackground(.midnightWarm)
        RecoveryCurveCard(curve: previewCurve(), palette: .dark)
            .padding()
    }
}

#Preview("Bright / cream bloom") {
    ZStack {
        BloomBackground(.cream)
        RecoveryCurveCard(curve: previewCurve(), palette: .bright)
            .padding()
    }
}

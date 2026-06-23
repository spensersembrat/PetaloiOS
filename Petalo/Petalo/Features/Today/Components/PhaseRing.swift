//
//  PhaseRing.swift
//  Petalo — Features / Today / Components
//
//  The hero artifact on the Recovery detail page (pushed from Today's hero
//  card). Petalo's answer to QUITTR's circular streak ring — warm, not
//  midnight, but rich enough to feel premium:
//
//      ╭─────────────────────────╮
//      │     ╭───────╮            │   ← gradient sweep arc (sage→roseDeep→gold)
//      │   ╱           ╲          │
//      │  │   WEEK      │         │
//      │  │   16        │         │   ← huge Fraunces numeric
//      │  │   Peak shed │         │   ← phase label
//      │   ╲           ╱          │
//      │     ╰───────╯            │
//      │   stable by wk 26        │   ← small caption under ring
//      ╰─────────────────────────╯
//
//  Brand §12 — no gridlines, calm motion only. The ring sweeps from 12 o'clock
//  and fills proportional to (currentWeek / regrowthWeek). The fill never
//  shakes, pulses, or counts — it just IS the progress, in one breath.
//
//  Sizing: caller picks `size`; defaults to 260pt so it dominates the screen.
//

import SwiftUI

struct PhaseRing: View {

    let curve: PersonalizedRecoveryCurve

    var size: CGFloat = 260
    var lineWidth: CGFloat = 16

    /// `true` shows a soft gold "you are here" dot at the leading edge of the
    /// sweep. Off when used in compact previews.
    var showsPosition: Bool = true

    var body: some View {
        ZStack {
            track
            sweep
            if showsPosition { positionDot }
            center
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Week \(curve.currentWeek) of recovery. Phase: \(curve.phaseLabel).")
    }

    // MARK: - Layers

    private var track: some View {
        Circle()
            .stroke(
                PetaloColors.Bloom.sageMist.opacity(0.55),
                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
            )
    }

    private var sweep: some View {
        Circle()
            .trim(from: 0, to: trimEnd)
            .stroke(
                AngularGradient(
                    gradient: Gradient(stops: [
                        .init(color: PetaloColors.Bloom.sage,      location: 0.00),
                        .init(color: PetaloColors.Bloom.dustyRose, location: 0.45),
                        .init(color: PetaloColors.Bloom.roseDeep,  location: 0.75),
                        .init(color: PetaloColors.Bloom.gold,      location: 1.00),
                    ]),
                    center: .center,
                    startAngle: .degrees(-90),
                    endAngle:   .degrees(270)
                ),
                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
            )
            .rotationEffect(.degrees(-90))
            .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.18), radius: 8, x: 0, y: 4)
            .animation(.easeInOut(duration: 0.9), value: trimEnd)
    }

    private var positionDot: some View {
        // A tiny gold seed sitting at the leading edge of the sweep, like a
        // bookmark on the ring. Lives in the same coordinate system as the
        // ring (radius = size/2 - lineWidth/2) using polar → cartesian.
        let radius = (size - lineWidth) / 2
        let angle  = Angle.degrees(-90 + Double(trimEnd) * 360)
        let x = cos(CGFloat(angle.radians)) * radius
        let y = sin(CGFloat(angle.radians)) * radius
        return Circle()
            .fill(Color.white)
            .frame(width: 14, height: 14)
            .overlay(
                Circle()
                    .stroke(PetaloColors.Bloom.gold.opacity(0.85), lineWidth: 2)
            )
            .shadow(color: PetaloColors.Bloom.gold.opacity(0.45), radius: 8, x: 0, y: 0)
            .offset(x: x, y: y)
    }

    private var center: some View {
        VStack(spacing: 4) {
            Text("WEEK")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(1.6)
                .foregroundStyle(PetaloColors.Bloom.inkSoft)

            Text("\(curve.currentWeek)")
                .font(PetaloTypography.Bloom.hero(72))
                .foregroundStyle(PetaloColors.Bloom.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            Text(curve.phaseLabel)
                .font(.system(.subheadline, design: .default).weight(.medium))
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .padding(.horizontal, 16)

            if let weeks = curve.weeksUntilStabilization, weeks > 0 {
                Text("stable by wk \(curve.stabilizationWeek)")
                    .font(.system(.caption2, design: .default).weight(.medium))
                    .tracking(0.4)
                    .foregroundStyle(PetaloColors.Bloom.inkSoft.opacity(0.75))
                    .padding(.top, 2)
            } else if let weeks = curve.weeksUntilRegrowth, weeks > 0 {
                Text("regrowth by wk \(curve.regrowthWeek)")
                    .font(.system(.caption2, design: .default).weight(.medium))
                    .tracking(0.4)
                    .foregroundStyle(PetaloColors.Bloom.inkSoft.opacity(0.75))
                    .padding(.top, 2)
            }
        }
        .padding(.horizontal, lineWidth + 12)
    }

    // MARK: - Math

    /// Where the ring fills up to, as a fraction of the full circle.
    /// We map currentWeek / regrowthWeek so the ring becomes "full" at the
    /// regrowth milestone, not at 52 weeks. Clamped to 0...1.
    private var trimEnd: CGFloat {
        let total = max(1, curve.regrowthWeek)
        let here = max(0, min(curve.currentWeek, curve.regrowthWeek))
        return CGFloat(here) / CGFloat(total)
    }
}

// MARK: - Preview

private func curve(week: Int, phase: String, regrowth: Int = 36) -> PersonalizedRecoveryCurve {
    PersonalizedRecoveryCurve(
        peakWeek: 20,
        stabilizationWeek: 26,
        regrowthWeek: regrowth,
        currentWeek: week,
        phaseLabel: phase,
        weeksUntilStabilization: max(0, 26 - week),
        weeksUntilRegrowth: max(0, regrowth - week)
    )
}

#Preview("Peak shedding · wk 16") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        PhaseRing(curve: curve(week: 16, phase: "Peak shedding"))
    }
}

#Preview("Stabilizing · wk 26") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        PhaseRing(curve: curve(week: 26, phase: "Stabilizing"))
    }
}

#Preview("Regrowth · wk 36") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        PhaseRing(curve: curve(week: 36, phase: "Regrowth phase"))
    }
}

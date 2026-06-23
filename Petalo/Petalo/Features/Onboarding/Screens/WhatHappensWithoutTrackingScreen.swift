//
//  WhatHappensWithoutTrackingScreen.swift
//  Petalo — Features / Onboarding (v2, screen 16 of 30)
//
//  Pain-quantification beat. Prayer Lock's "you'll spend 7 years on your
//  phone" equivalent for postpartum hair recovery: a soft visual showing
//  what untracked recovery looks like (jagged perception of progress)
//  vs tracked (smooth curve). Then a name-personalized stat callout.
//
//  Mood: midnightWarm. Deliberately the darkest screen so far so the
//  user feels the gravity of the "without us" frame before the bright
//  social-proof + info screens that follow.
//

import SwiftUI

struct WhatHappensWithoutTrackingScreen: View {

    let firstName: String?
    let onContinue: () -> Void
    let onBack: () -> Void

    var body: some View {
        OnboardingScaffold(
            mood: .midnightWarm,
            layout: .centered,
            showBack: false,
            progress: nil,
            content: {
                VStack(spacing: PetaloSpacing.lg) {
                    pseudoChart
                    headline
                    bodyCopy
                }
                .padding(.horizontal, PetaloSpacing.sm)
            },
            footer: {
                Button("Okay, I want the proof") {
                    HapticEngine.shared.fire(.petalTap)
                    AnalyticsService.shared.track(.onbWithoutTrackingViewed)
                    onContinue()
                }
                .buttonStyle(.petaloPrimary)
            }
        )
    }

    // MARK: - Hero — jagged vs smooth pseudo-chart

    /// Two overlaid line "charts" rendered as `Path`s. Untracked is
    /// jagged + grey, tracked is smooth + warm. No Swift Charts so this
    /// stays cheap and matches the brand's hand-drawn quality.
    private var pseudoChart: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            HStack(spacing: PetaloSpacing.md) {
                legendDot(color: PetaloColors.Bloom.dustyRose.opacity(0.5), label: "Without proof")
                legendDot(color: PetaloColors.Bloom.gold, label: "With Petalo")
            }
            .padding(.horizontal, PetaloSpacing.sm)

            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.10), lineWidth: 1)
                    )

                GeometryReader { geo in
                    // Plot area sits inside a left/bottom gutter so the
                    // Y-axis ticks + X-axis labels have room to render.
                    let gutterLeft: CGFloat = 36
                    let gutterBottom: CGFloat = 22
                    let plotRect = CGRect(
                        x: gutterLeft,
                        y: PetaloSpacing.md,
                        width: geo.size.width - gutterLeft - PetaloSpacing.md,
                        height: geo.size.height - gutterBottom - PetaloSpacing.md
                    )

                    ZStack(alignment: .topLeading) {
                        axes(plotRect: plotRect)
                        jaggedPath(in: plotRect.size)
                            .offset(x: plotRect.minX, y: plotRect.minY)
                            .stroke(PetaloColors.Bloom.dustyRose.opacity(0.55),
                                    style: StrokeStyle(lineWidth: 2, lineCap: .round))
                        smoothPath(in: plotRect.size)
                            .offset(x: plotRect.minX, y: plotRect.minY)
                            .stroke(PetaloColors.Bloom.gold,
                                    style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    }
                }
                .frame(height: 180)
            }
            .frame(height: 220)
        }
    }

    /// Axes overlay: a Y-axis line on the left of the plot rect with
    /// three intensity tick labels, an X-axis line along the bottom with
    /// three week tick labels, and faint gridlines between.
    private func axes(plotRect: CGRect) -> some View {
        ZStack(alignment: .topLeading) {
            // Y-axis vertical line.
            Path { p in
                p.move(to: CGPoint(x: plotRect.minX, y: plotRect.minY))
                p.addLine(to: CGPoint(x: plotRect.minX, y: plotRect.maxY))
            }
            .stroke(Color.white.opacity(0.25), lineWidth: 1)

            // X-axis horizontal line.
            Path { p in
                p.move(to: CGPoint(x: plotRect.minX, y: plotRect.maxY))
                p.addLine(to: CGPoint(x: plotRect.maxX, y: plotRect.maxY))
            }
            .stroke(Color.white.opacity(0.25), lineWidth: 1)

            // Y tick labels: high / mid / low intensity. Labels sit in
            // the left gutter so they don't overlap the plot.
            ForEach(Array(yTicks.enumerated()), id: \.offset) { idx, tick in
                let yFraction = CGFloat(idx) / CGFloat(yTicks.count - 1)
                let y = plotRect.minY + yFraction * plotRect.height
                Text(tick)
                    .font(.system(size: 9, design: .default).weight(.medium))
                    .foregroundStyle(Color.white.opacity(0.55))
                    .position(x: plotRect.minX - 18, y: y)
            }

            // X tick labels: Wk 1 / 12 / 24. Labels sit in the bottom
            // gutter under the axis.
            ForEach(Array(xTicks.enumerated()), id: \.offset) { idx, tick in
                let xFraction = CGFloat(idx) / CGFloat(xTicks.count - 1)
                let x = plotRect.minX + xFraction * plotRect.width
                Text(tick)
                    .font(.system(size: 9, design: .default).weight(.medium))
                    .foregroundStyle(Color.white.opacity(0.55))
                    .position(x: x, y: plotRect.maxY + 12)
            }
        }
    }

    private var yTicks: [String] { ["High", "Mid", "Low"] }
    private var xTicks: [String] { ["Wk 1", "Wk 12", "Wk 24"] }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label)
                .font(.system(.caption, design: .default).weight(.medium))
                .foregroundStyle(Color.white.opacity(0.75))
        }
    }

    /// 8 points across the width, oscillating Y in [0.2, 0.85]. Reads as
    /// "I think I'm getting worse, no wait better, no wait worse" which
    /// is what untracked perception of postpartum hair feels like.
    private func jaggedPath(in size: CGSize) -> Path {
        var p = Path()
        let xs = [0.05, 0.18, 0.30, 0.42, 0.55, 0.68, 0.82, 0.95]
        let ys: [CGFloat] = [0.65, 0.30, 0.78, 0.40, 0.85, 0.50, 0.70, 0.55]
        for (i, x) in xs.enumerated() {
            let point = CGPoint(x: CGFloat(x) * size.width,
                                y: ys[i] * size.height)
            if i == 0 { p.move(to: point) } else { p.addLine(to: point) }
        }
        return p
    }

    /// Smooth descent from 0.85 → 0.2 across the width. Reads as
    /// "actually recovering on a coherent curve".
    private func smoothPath(in size: CGSize) -> Path {
        var p = Path()
        let count = 40
        for i in 0...count {
            let x = CGFloat(i) / CGFloat(count) * size.width
            let t = CGFloat(i) / CGFloat(count)
            // Eased descent — ease-out cubic so the slope flattens, mimicking
            // a real shedding-decline curve.
            let eased = 1 - pow(1 - t, 3)
            let y = (0.85 - 0.65 * eased) * size.height
            if i == 0 { p.move(to: CGPoint(x: x, y: y)) }
            else      { p.addLine(to: CGPoint(x: x, y: y)) }
        }
        return p
    }

    // MARK: - Headline + body

    private var headline: some View {
        Text(EmphasizedText.attributed(headlineText))
            .font(PetaloTypography.Bloom.hero(28))
            .foregroundStyle(BloomMood.midnightWarm.ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, PetaloSpacing.sm)
    }

    private var headlineText: String {
        if let name = firstName {
            return "Without weekly photos, \(name), most moms underestimate their regrowth by **8 to 12 weeks**."
        }
        return "Without weekly photos, most moms underestimate their regrowth by **8 to 12 weeks**."
    }

    private var bodyCopy: some View {
        EmphasizedBody("You feel like nothing's changing. The photos prove otherwise.")
            .font(PetaloTypography.Bloom.body(16))
            .foregroundStyle(BloomMood.midnightWarm.inkSoft)
            .multilineTextAlignment(.center)
            .padding(.horizontal, PetaloSpacing.md)
    }
}

#Preview {
    WhatHappensWithoutTrackingScreen(firstName: "Sam", onContinue: {}, onBack: {})
}

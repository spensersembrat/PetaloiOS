//
//  TodayHeroPlanCard.swift
//  Petalo — Features / Today / Components
//
//  The hero artifact on the Today tab — same wallet-card family as the
//  onboarding PetaloPlanCard, redesigned for in-app daily use:
//
//      ┌──────────────────────────────────────────────────────┐
//      │  WEEK 16 · PEAK SHEDDING            ✿                │  ← small chip + petal
//      │                                                       │
//      │  Good morning,                                        │
//      │  Spenser.                                             │  ← Fraunces greeting
//      │                                                       │
//      │  ─────────●──────────────────                         │  ← progress to stable
//      │  6 weeks until stabilization                          │
//      ├──────────────────────────────────────────────────────┤
//      │  Open recovery detail        →                        │  ← affordance row
//      └──────────────────────────────────────────────────────┘
//
//  Full-width, ~220pt tall. Tappable as a whole — pushes RecoveryDetailView
//  inside the Today NavigationStack.
//
//  Visual language: Quiet-mode cream surroundings, but the card itself wears
//  the Bloom peach→dustyRose→roseDeep warm wash so it reads as a real
//  artifact, not a system list cell. (User picked "warm premium" in the
//  in-app vote.)
//
//  Source of truth: docs/FLOWS_AND_SCREENS.md §10 (Today layout — "Where you
//  are" card is the hero) + concept-level "the plan lives with you" through
//  recovery, not just a one-time onboarding decoration.
//

import SwiftUI

struct TodayHeroPlanCard: View {

    let greetingName: String?
    let curve: PersonalizedRecoveryCurve

    /// Set by the parent (TodayView) so the card can show the user's chosen
    /// monogram in the top chrome — same field as the onboarding card so
    /// the visual continuity from "plan made" → "today's plan" is intact.
    var monogram: String = "PTL"

    var body: some View {
        VStack(spacing: 0) {
            washTop
            footerRow
        }
        .frame(maxWidth: .infinity)
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
        .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.20), radius: 22, x: 0, y: 14)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint("Opens your recovery detail.")
    }

    // MARK: - Wash (top 75%)

    private var washTop: some View {
        ZStack(alignment: .topLeading) {
            // Flipped vs. the onboarding PlanCard: peach (lightest) sits at
            // top-right, roseDeep + sage anchor the bottom-left. That puts the
            // deepest hues under the greeting copy on the leading edge, which
            // is where the white text actually lives — readable on a phone in
            // daylight without going to a hard scrim. (User-flagged readability
            // fix; the chrome on the trailing side has its own opacity stop.)
            LinearGradient(
                stops: gradientStops,
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )

            // Soft highlight follows the gradient: top-right sheen, not
            // top-left. Otherwise we'd wash out the text we just darkened.
            RadialGradient(
                colors: [Color.white.opacity(0.38), .clear],
                center: .topTrailing,
                startRadius: 0,
                endRadius: 260
            )
            .blendMode(.softLight)

            VStack(alignment: .leading, spacing: 0) {
                topChrome
                Spacer(minLength: 12)
                greetingBlock
                Spacer(minLength: 14)
                progressBlock
            }
            .padding(20)
        }
    }

    private var topChrome: some View {
        HStack(spacing: PetaloSpacing.xs) {
            phaseChip
            Spacer()
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.75), lineWidth: 1)
                    .frame(width: 30, height: 30)
                Text(monogram)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white)
                    .tracking(0.4)
            }
            PetalMark(size: 22, rotation: .degrees(-6))
                .opacity(0.9)
                .padding(.leading, 4)
        }
    }

    private var phaseChip: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Color.white.opacity(0.9))
                .frame(width: 6, height: 6)
            Text("WEEK \(curve.currentWeek) · \(curve.phaseLabel.uppercased())")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(0.6)
                .foregroundStyle(Color.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule().fill(Color.black.opacity(0.18))
        )
        .overlay(
            Capsule().stroke(Color.white.opacity(0.3), lineWidth: 0.5)
        )
    }

    private var greetingBlock: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(timeOfDayGreeting)
                .font(.system(.subheadline, design: .default).weight(.medium))
                .foregroundStyle(Color.white.opacity(0.85))
            Text(greetingHeadline)
                .font(PetaloTypography.Bloom.title(28))
                .foregroundStyle(Color.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }

    private var progressBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            progressBar
            Text(progressCaption)
                .font(.system(.caption, design: .default))
                .foregroundStyle(Color.white.opacity(0.85))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
    }

    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.22))
                    .frame(height: 4)
                Capsule()
                    .fill(Color.white)
                    .frame(width: max(8, geo.size.width * progressFraction), height: 4)
                    .shadow(color: Color.white.opacity(0.6), radius: 6, x: 0, y: 0)
                // "you are here" dot
                Circle()
                    .fill(Color.white)
                    .frame(width: 10, height: 10)
                    .overlay(Circle().stroke(PetaloColors.Bloom.roseDeep.opacity(0.4), lineWidth: 1))
                    .offset(x: max(0, geo.size.width * progressFraction - 5), y: 0)
                    .shadow(color: Color.white.opacity(0.7), radius: 8, x: 0, y: 0)
            }
        }
        .frame(height: 10)
    }

    // MARK: - Footer (bottom 25%)

    private var footerRow: some View {
        HStack {
            Text("Open recovery detail")
                .font(.system(.subheadline, design: .default).weight(.medium))
                .foregroundStyle(Color.white)
            Spacer()
            Image(systemName: "arrow.right")
                .font(.system(size: 13, weight: .semibold, design: .default))
                .foregroundStyle(Color.white.opacity(0.85))
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: 0x1B1311))
    }

    // MARK: - Derived strings / numbers

    private var timeOfDayGreeting: String {
        let h = Calendar.current.component(.hour, from: .now)
        switch h {
        case 5..<12:  return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default:      return "Welcome back"
        }
    }

    private var greetingHeadline: String {
        if let name = greetingName?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty {
            return "\(name)."
        }
        // Voice: never "Hey, you" or "Mama" — calm, neutral fallback.
        return "Welcome back."
    }

    /// Progress through the recovery arc — from week 0 to regrowth week.
    /// Clamped 0...1 so the bar always reads honestly even past regrowth.
    private var progressFraction: CGFloat {
        let total = max(1, curve.regrowthWeek)
        let here = max(0, min(curve.currentWeek, curve.regrowthWeek))
        return CGFloat(here) / CGFloat(total)
    }

    private var progressCaption: String {
        if let weeks = curve.weeksUntilStabilization, weeks > 0 {
            return "\(weeks) week\(weeks == 1 ? "" : "s") until stabilization"
        }
        if let weeks = curve.weeksUntilRegrowth, weeks > 0 {
            return "\(weeks) week\(weeks == 1 ? "" : "s") until regrowth"
        }
        return "You're in the regrowth phase."
    }

    /// Warm three-stop rose family — sage was previously anchored at 1.0 but
    /// founder-flagged it as fighting the warm palette of the rest of Today.
    /// Now: peach (light, top-right) → dustyRose (mid) → roseDeep (anchor,
    /// bottom-left under the greeting). All warm, no cool counterpoint.
    private var gradientStops: [Gradient.Stop] {
        [
            .init(color: PetaloColors.Bloom.peach,     location: 0.00),
            .init(color: PetaloColors.Bloom.dustyRose, location: 0.50),
            .init(color: PetaloColors.Bloom.roseDeep,  location: 1.00),
        ]
    }

    private var accessibilityLabel: String {
        let name = (greetingName?.isEmpty == false) ? "\(greetingName!), " : ""
        let until = curve.weeksUntilStabilization.map { "\($0) weeks until stabilization" } ?? "in the regrowth phase"
        return "\(name)Week \(curve.currentWeek), \(curve.phaseLabel). \(until)."
    }
}

// MARK: - Preview

private func previewCurve(week: Int = 16, phase: String = "Peak shedding") -> PersonalizedRecoveryCurve {
    PersonalizedRecoveryCurve(
        peakWeek: 20,
        stabilizationWeek: 26,
        regrowthWeek: 36,
        currentWeek: week,
        phaseLabel: phase,
        weeksUntilStabilization: 10,
        weeksUntilRegrowth: 20
    )
}

#Preview("Today hero — with name") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        TodayHeroPlanCard(greetingName: "Spenser", curve: previewCurve())
            .padding(PetaloSpacing.screenHorizontal)
    }
}

#Preview("Today hero — no name") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        TodayHeroPlanCard(greetingName: nil, curve: previewCurve(week: 8, phase: "Approaching peak shedding"))
            .padding(PetaloSpacing.screenHorizontal)
    }
}

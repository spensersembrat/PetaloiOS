//
//  RecoveryDetailView.swift
//  Petalo — Features / Today
//
//  Pushed from Today's hero card. The "Apple Health Pro for postpartum hair"
//  surface:
//
//    Recovery
//    ──────────────────────────────────────
//      ╭───── PhaseRing ─────╮
//      │   WEEK 16          │
//      │   Peak shedding    │
//      │   stable by wk 26  │
//      ╰────────────────────╯
//
//    [stat] [stat] [stat]               ← phase stats
//
//    [RecoveryCurveCard, bright palette]  ← chart card
//
//    Upcoming milestones                  ← list
//      ✿  You're past the peak — week 22
//      ✿  Stabilization — week 26
//      ✿  Regrowth — week 36
//    ──────────────────────────────────────
//
//  Warm cream BG, no system list rows — every block is a premium custom card.
//

import SwiftUI

struct RecoveryDetailView: View {

    let curve: PersonalizedRecoveryCurve
    let firstName: String?
    let signupDate: Date

    var body: some View {
        ScrollView {
            // The ring is the hero — it lands first, then stats /
            // curve / milestones settle in beneath it so the eye
            // can read the page top-down as it composes.
            VStack(spacing: PetaloSpacing.xl) {
                ringBlock
                    .cardEntrance(index: 0)
                statsBlock
                    .cardEntrance(index: 1)
                RecoveryCurveCard(curve: curve, palette: .bright)
                    .cardEntrance(index: 2)
                milestonesBlock
                    .cardEntrance(index: 3)
                Color.clear.frame(height: 40)
            }
            .padding(.horizontal, PetaloSpacing.screenHorizontal)
            .padding(.top, PetaloSpacing.md)
        }
        .background(pageBackground.ignoresSafeArea())
        .navigationTitle("Recovery")
        .navigationBarTitleDisplayMode(.large)
        // Detail mode — the ring + curve want the full height, and the
        // tab bar would otherwise clip the bottom of the chart card.
        // SwiftUI restores the bar automatically on pop.
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            AnalyticsService.shared.track(.recoveryDetailViewed)
        }
    }

    // MARK: - Background

    private var pageBackground: some View {
        ZStack {
            PetaloColors.Quiet.background
            // Soft warm halo at the top so the ring breathes against the cream.
            RadialGradient(
                colors: [PetaloColors.Bloom.peach.opacity(0.45), .clear],
                center: .init(x: 0.5, y: 0.05),
                startRadius: 0,
                endRadius: 380
            )
            // Quiet sage seep at the bottom — feels grounded.
            RadialGradient(
                colors: [PetaloColors.Bloom.sageMist.opacity(0.35), .clear],
                center: .init(x: 0.5, y: 1.0),
                startRadius: 0,
                endRadius: 420
            )
        }
    }

    // MARK: - Hero ring

    private var ringBlock: some View {
        // The ring itself carries the personalization (week + phase + name
        // is implied by being *your* recovery surface). The previous quote
        // line under it felt repetitive after the screen title and the
        // ring's own copy block.
        PhaseRing(curve: curve)
            .padding(.top, PetaloSpacing.md)
    }

    // MARK: - Stats

    private var statsBlock: some View {
        HStack(spacing: PetaloSpacing.md) {
            statTile(
                eyebrow: "WEEK",
                value: "\(curve.currentWeek)",
                caption: "of recovery",
                accent: PetaloColors.Bloom.dustyRose
            )
            statTile(
                eyebrow: "STABLE",
                value: stabilizationValue,
                caption: stabilizationCaption,
                accent: PetaloColors.Quiet.sage
            )
            statTile(
                eyebrow: "REGROWTH",
                value: regrowthValue,
                caption: regrowthCaption,
                accent: PetaloColors.Bloom.gold
            )
        }
    }

    private var stabilizationValue: String {
        if let weeks = curve.weeksUntilStabilization, weeks > 0 { return "\(weeks)w" }
        return "now"
    }

    private var stabilizationCaption: String {
        if let weeks = curve.weeksUntilStabilization, weeks > 0 { return "until stable" }
        return "stable phase"
    }

    private var regrowthValue: String {
        if let weeks = curve.weeksUntilRegrowth, weeks > 0 { return "\(weeks)w" }
        return "now"
    }

    private var regrowthCaption: String {
        if let weeks = curve.weeksUntilRegrowth, weeks > 0 { return "until regrowth" }
        return "regrowth phase"
    }

    @ViewBuilder
    private func statTile(eyebrow: String, value: String, caption: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Circle().fill(accent).frame(width: 6, height: 6)
                Text(eyebrow)
                    .font(.system(size: 10, weight: .semibold, design: .default))
                    .tracking(0.8)
                    .foregroundStyle(accent)
                    // Three tiles on a 390pt iPhone 14 leaves ~74pt of text
                    // width per tile after padding + the 6pt dot + 6pt
                    // spacing. "REGROWTH" with 0.8pt tracking lands right
                    // at that ceiling and wraps to "REGROW\nH" without
                    // these. Allow a tiny scale-down before the wrap.
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .allowsTightening(true)
            }
            Text(value)
                .font(.system(.title2, design: .rounded).weight(.semibold))
                .foregroundStyle(PetaloColors.Quiet.label)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(caption)
                .font(.system(.caption, design: .default))
                .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(PetaloSpacing.md)
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PetaloColors.Quiet.backgroundSecondary)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(accent.opacity(0.18), lineWidth: 0.5)
                )
                .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.04), radius: 8, x: 0, y: 4)
        )
    }

    // MARK: - Milestones list

    private var milestonesBlock: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.md) {
            HStack {
                Text("Upcoming")
                    .font(.system(.title3, design: .default).weight(.semibold))
                    .foregroundStyle(PetaloColors.Quiet.label)
                Spacer()
                Text("by week")
                    .font(.system(.caption, design: .default))
                    .foregroundStyle(PetaloColors.Quiet.labelSecondary)
            }

            VStack(spacing: PetaloSpacing.sm) {
                ForEach(upcomingMilestones, id: \.0) { item in
                    milestoneRow(milestone: item.0, week: item.1, isPast: item.2)
                }
            }
        }
    }

    /// Hard-coded upcoming-milestone schedule mapped onto the user's curve.
    /// (Real detection runs against shed log + photo count per Flows §9.1 —
    /// this is the user-facing forecast.)
    private var upcomingMilestones: [(MilestoneID, Int, Bool)] {
        let here = curve.currentWeek
        return [
            (.m4PastThePeak, curve.peakWeek + 2,     here >= curve.peakWeek + 2),
            (.m5SlowingDown, curve.stabilizationWeek, here >= curve.stabilizationWeek),
            (.m6ComingBack,  curve.regrowthWeek,     here >= curve.regrowthWeek),
        ]
    }

    @ViewBuilder
    private func milestoneRow(milestone: MilestoneID, week: Int, isPast: Bool) -> some View {
        HStack(spacing: PetaloSpacing.md) {
            ZStack {
                Circle()
                    .fill(isPast ? PetaloColors.Bloom.gold.opacity(0.85) : PetaloColors.Bloom.sageMist)
                    .frame(width: 36, height: 36)
                if isPast {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.white)
                } else {
                    PetalMark(size: 22, rotation: .degrees(-4))
                        .opacity(0.85)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(milestone.title)
                    .font(.system(.headline, design: .default))
                    .foregroundStyle(PetaloColors.Quiet.label)
                Text(MilestoneTodayCard.body(for: milestone))
                    .font(.system(.caption, design: .default))
                    .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                    .lineLimit(1)
            }
            Spacer()
            Text("wk \(week)")
                .font(.system(.subheadline, design: .default).weight(.medium))
                .monospacedDigit()
                .foregroundStyle(isPast ? PetaloColors.Quiet.sage : PetaloColors.Quiet.labelSecondary)
        }
        .padding(PetaloSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(PetaloColors.Quiet.backgroundSecondary)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(PetaloColors.Bloom.peach.opacity(0.22), lineWidth: 0.5)
                )
        )
    }
}

// MARK: - Preview

#Preview("Peak shedding") {
    NavigationStack {
        RecoveryDetailView(
            curve: PersonalizedRecoveryCurve(
                peakWeek: 20,
                stabilizationWeek: 26,
                regrowthWeek: 36,
                currentWeek: 16,
                phaseLabel: "Peak shedding",
                weeksUntilStabilization: 10,
                weeksUntilRegrowth: 20
            ),
            firstName: "Spenser",
            signupDate: .now
        )
    }
}

#Preview("Stabilizing") {
    NavigationStack {
        RecoveryDetailView(
            curve: PersonalizedRecoveryCurve(
                peakWeek: 20,
                stabilizationWeek: 26,
                regrowthWeek: 36,
                currentWeek: 26,
                phaseLabel: "Stabilizing",
                weeksUntilStabilization: 0,
                weeksUntilRegrowth: 10
            ),
            firstName: nil,
            signupDate: .now
        )
    }
}

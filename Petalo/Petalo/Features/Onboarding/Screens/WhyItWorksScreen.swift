//
//  WhyItWorksScreen.swift
//  Petalo — Features / Onboarding (Section F — Informational)
//
//  Sits between `TrackingBenefitsScreen` (the clinical evidence deck)
//  and `RecoveryCurveInfoScreen` (the personalized curve preview).
//  Reads as the "here's the system we built around those facts" beat
//  — the missing middle that turns "the research says shed counts
//  fall by week 26" into "and here is how we'll help you see that
//  in *your* hair."
//
//  Flow position rationale
//  -----------------------
//  Section F sequence:
//    socialProofPrimer  → trackingBenefits → THIS → recoveryCurveInfo
//      (cream, social)    (dark, research)   (cream)  (dark, personal)
//  Putting this screen here breaks the dark-on-dark streak between
//  trackingBenefits and recoveryCurveInfo (same alternation logic
//  as why socialProofPrimer is cream) AND completes the rhetorical
//  arc social → clinical → mechanism → personal.
//
//  Composition
//  -----------
//  Three "pillar rows" (matches what the user is about to live in:
//  weekly photo, daily log, personalized curve). Each row is a
//  large serif numeral + section-tinted icon tile + bold one-line
//  claim + 1–2 line body. The rows cascade in via
//  `.staggeredAppear` so the eye walks down the method as it
//  reveals — same cadence the EvidenceCard stack uses on the
//  preceding screen, so the two info pages feel like a single
//  reading rhythm.
//

import SwiftUI

struct WhyItWorksScreen: View {

    let onContinue: () -> Void
    let onBack: () -> Void

    var body: some View {
        OnboardingScaffold(
            mood: .cream,
            onBack: onBack,
            progress: nil,
            content: {
                VStack(alignment: .leading, spacing: PetaloSpacing.lg) {
                    header
                    pillarStack
                }
            },
            footer: {
                Button("Continue") {
                    HapticEngine.shared.fire(.petalTap)
                    onContinue()
                }
                .buttonStyle(.petaloPrimary)
            }
        )
        .task {
            AnalyticsService.shared.track(.onbWhyItWorksViewed)
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.xs) {
            Text("Why Petalo works.")
                .font(PetaloTypography.Bloom.title(28))
                .foregroundStyle(BloomMood.cream.ink)

            Text("Three small habits, one honest picture.")
                .font(PetaloTypography.Bloom.body(16))
                .foregroundStyle(BloomMood.cream.inkSoft)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, PetaloSpacing.md)
    }

    // MARK: - Pillars

    private var pillarStack: some View {
        VStack(spacing: PetaloSpacing.md) {
            ForEach(Array(pillars.enumerated()), id: \.element.id) { idx, pillar in
                PillarRow(pillar: pillar)
                    // Same staggered cadence the TrackingBenefitsScreen
                    // EvidenceCard stack uses, so the two info pages
                    // read as one continuous reveal rhythm.
                    .staggeredAppear(index: idx)
            }
        }
    }

    // MARK: - Content
    //
    // Three pillars deliberately map 1:1 to the user's actual daily
    // surface area in the app — Today's WeekPhotoCard, Today's
    // ShedTileRow, and the Recovery curve. We avoid a fourth
    // "Learn" pillar here because Learn is supporting infrastructure,
    // not a daily habit; folding it in would dilute the "three
    // habits" claim in the subheadline.
    private var pillars: [Pillar] {
        [
            Pillar(
                ordinal: "01",
                symbol: "camera.fill",
                tint: PetaloColors.Bloom.dustyRose,
                headline: "Photos that prove it.",
                body: "One photo a week becomes the receipt your mirror can't give you."
            ),
            Pillar(
                ordinal: "02",
                symbol: "checkmark.circle.fill",
                tint: PetaloColors.Bloom.gold,
                headline: "A log so small you'll do it.",
                body: "Ten seconds, once a day. The data carries everything else."
            ),
            Pillar(
                ordinal: "03",
                symbol: "chart.xyaxis.line",
                tint: PetaloColors.Bloom.sage,
                headline: "A curve that's actually yours.",
                body: "Your weeks, your hair, your factors — not a generic projection."
            ),
        ]
    }
}

// MARK: - Pillar model

private struct Pillar: Identifiable {
    let id = UUID()
    let ordinal: String
    let symbol: String
    let tint: Color
    let headline: String
    let body: String
}

// MARK: - Pillar row

/// Light-mood pillar card. Distinct from `EvidenceCard` (dark,
/// research-citation framing) — this is a method/mechanism card with
/// a big serif ordinal, a tinted icon tile, and short body copy that
/// reads as "here's how we work" rather than "here's a clinician
/// quote." Living inline here because the row is single-use and the
/// content is tightly coupled to this screen's framing.
private struct PillarRow: View {

    let pillar: Pillar

    var body: some View {
        HStack(alignment: .top, spacing: PetaloSpacing.md) {
            ordinalBadge
            VStack(alignment: .leading, spacing: 6) {
                iconAndHeadline
                Text(pillar.body)
                    .font(.system(.callout, design: .default))
                    .foregroundStyle(BloomMood.cream.inkSoft)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(PetaloSpacing.md)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(cardBackground)
    }

    /// Big serif ordinal in a soft cream-on-cream chip. Reads as a
    /// table-of-contents number — visually different from the
    /// per-pillar icon tile beside it so they don't compete.
    private var ordinalBadge: some View {
        Text(pillar.ordinal)
            .font(.system(.title3, design: .serif).weight(.semibold))
            .foregroundStyle(pillar.tint.opacity(0.85))
            .frame(width: 36, height: 36)
            .background(
                Circle()
                    .fill(pillar.tint.opacity(0.12))
                    .overlay(
                        Circle()
                            .stroke(pillar.tint.opacity(0.30), lineWidth: 1)
                    )
            )
    }

    private var iconAndHeadline: some View {
        HStack(spacing: 8) {
            Image(systemName: pillar.symbol)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(pillar.tint)
                .frame(width: 22, height: 22)
            Text(pillar.headline)
                .font(.system(.body, design: .default).weight(.semibold))
                .foregroundStyle(BloomMood.cream.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Card surface. The previous translucent cream-on-cream fill nearly
    /// vanished against the cream gradient, so the rows read as floating
    /// text. We now sit the card on a near-opaque white-cream fill with a
    /// firmer peach hairline and a slightly deeper shadow so each pillar
    /// reads as a distinct, lifted card.
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(Color.white.opacity(0.85))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(PetaloColors.Bloom.peach.opacity(0.7), lineWidth: 1)
            )
            .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.10), radius: 12, x: 0, y: 4)
    }
}

#Preview {
    WhyItWorksScreen(onContinue: {}, onBack: {})
}

//
//  MilestoneTodayCard.swift
//  Petalo — Features / Today / Components
//
//  Surfaced on Today for 7 days after a milestone unlock (Flows §9.2). One
//  card per Today session — the most-recent unviewed unlock wins.
//
//      ┌──────────────────────────────────────────────────┐
//      │ A MOMENT                                     ✿    │  ← gold eyebrow
//      │                                                    │
//      │ You're past the peak.                              │  ← Fraunces line
//      │ See your before to feel the shift.                 │  ← supporting copy
//      │                                                    │
//      │   [ See your recovery     ]                        │  ← primary CTA
//      └──────────────────────────────────────────────────┘
//
//  Visual: gold-warm radial wash over the standard Quiet card. Brand §3.2 +
//  §9.2 — never confetti, never a badge, never an exclamation point.
//
//  CTA copy
//  --------
//  Earlier wording was "See your moment" — too abstract; nothing else in
//  the card defines what a "moment" is, so the user can't predict what
//  the tap does. We point at the destination instead: tapping pushes
//  `RecoveryDetailView` (curve + phase ring + milestones list), so the
//  language is "See your recovery." Concrete verb, concrete noun, same
//  destination the hero card opens — which means the milestone unlock
//  has a real payoff (the curve visibly confirms the unlock claim)
//  instead of dead-ending at a TODO.
//

import SwiftUI

struct MilestoneTodayCard: View {

    let milestone: MilestoneID
    let onOpen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.md) {
            header
            VStack(alignment: .leading, spacing: 4) {
                Text(milestone.title)
                    .font(PetaloTypography.Bloom.title(24))
                    .foregroundStyle(PetaloColors.Bloom.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                Text(Self.body(for: milestone))
                    .font(.system(.subheadline, design: .default))
                    .foregroundStyle(PetaloColors.Bloom.inkSoft)
                    .lineLimit(2)
            }

            Button(action: {
                HapticEngine.shared.fire(.petalTap)
                AnalyticsService.shared.track(.milestoneViewed(id: milestone))
                AnalyticsService.shared.track(.todayCardTapped(cardID: "milestone_\(milestone.rawValue)"))
                onOpen()
            }) {
                Text("See your recovery")
            }
            .buttonStyle(.petaloPrimary)
        }
        .padding(PetaloSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
    }

    // MARK: - Parts

    private var header: some View {
        HStack {
            HStack(spacing: 6) {
                Circle()
                    .fill(PetaloColors.Bloom.gold)
                    .frame(width: 6, height: 6)
                Text("A MOMENT")
                    .font(.system(size: 11, weight: .semibold, design: .default))
                    .tracking(0.8)
                    .foregroundStyle(PetaloColors.Bloom.gold)
            }
            Spacer()
            PetalMark(size: 22, rotation: .degrees(-8))
                .opacity(0.85)
        }
    }

    private var cardBackground: some View {
        ZStack {
            // Warm gold wash, soft cream base — sits *above* the page BG so the
            // ring of the unlock feels golden without being garish.
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(PetaloColors.Bloom.cream)
            RadialGradient(
                colors: [PetaloColors.Bloom.gold.opacity(0.28), .clear],
                center: .topTrailing,
                startRadius: 0,
                endRadius: 280
            )
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PetaloColors.Bloom.gold.opacity(0.35), lineWidth: 0.75)
        )
        .shadow(color: PetaloColors.Bloom.gold.opacity(0.16), radius: 14, x: 0, y: 8)
    }

    // MARK: - Copy

    static func body(for milestone: MilestoneID) -> String {
        switch milestone {
        case .m1FirstPhoto:    return "Step one is on your timeline."
        case .m2OneWeekDown:   return "Same time next week — you'll feel the difference build."
        case .m3MonthOfYou:    return "Four photos in. The first patterns will start to show."
        case .m4PastThePeak:   return "Stabilizing from here. See your before to feel the shift."
        case .m5SlowingDown:   return "The pace is easing. Your timeline shows it."
        case .m6ComingBack:    return "New growth is appearing. Look at the hairline."
        }
    }
}

// MARK: - Preview

#Preview("Past the peak") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        MilestoneTodayCard(milestone: .m4PastThePeak, onOpen: {})
            .padding(PetaloSpacing.screenHorizontal)
    }
}

#Preview("Coming back") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        MilestoneTodayCard(milestone: .m6ComingBack, onOpen: {})
            .padding(PetaloSpacing.screenHorizontal)
    }
}

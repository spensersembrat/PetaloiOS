//
//  TrendRecommendationCard.swift
//  Petalo — Features / Timeline / Components
//
//  The recommendation that sits RIGHT BELOW TimelineShedHistoryCard.
//  Once the trendline unlocks (≥ 7 logged shedding days), this card
//  reads the most recent 2 days against the prior 5 and lands one of
//  three deterministic messages — heavier, easing, or steady.
//
//  Visual anatomy (matches the existing Timeline card family — same
//  cornerRadius / fill / stroke / shadow as TimelineShedHistoryCard
//  + PhotoToolsCard so the three cards read as one stack):
//
//      ┌─[2px tint stripe on leading edge]──────────┐
//      │ TRENDLINE                          ↗       │  ← eyebrow + dir glyph
//      │ A heavier stretch this week.               │  ← headline
//      │                                            │
//      │ Postpartum shedding doesn't ease in a      │  ← body (markdown bold)
//      │ straight line. A two-day uptick sits well  │
//      │ inside the normal noise of a recovering    │
//      │ scalp...                                   │
//      │                                            │
//      │ [Why this is normal →]                     │  ← pill CTA
//      └────────────────────────────────────────────┘
//
//  Tint stripe + direction glyph carry the trend signal visually so
//  the card is parseable at a glance even before the user reads:
//
//      • .up      → dustyRose stripe + arrow.up.right
//      • .down    → sage stripe + arrow.down.right
//      • .neutral → peach stripe + arrow.forward
//
//  Tap behavior:
//   • Entire card is a Button — the surface IS the CTA (same pattern
//     as PhotoToolsCard's CompareTile / ScrubTile).
//   • On tap → present LearnArticleView for `actionModuleID` as a
//     sheet. Sheets (not navigation push) so the user stays anchored
//     in the Timeline tab — the trendline they were just looking at
//     stays right below the sheet's edge on dismiss.
//

import SwiftUI

struct TrendRecommendationCard: View {

    let recommendation: TrendRecommendation
    let onOpenArticle: (LearnModule) -> Void

    var body: some View {
        Button {
            HapticEngine.shared.fire(.petalTapSecondary)
            AnalyticsService.shared.track(
                .trendRecommendationActionTapped(
                    direction: recommendation.direction.analyticsTag
                )
            )
            if let module = matchingModule {
                onOpenArticle(module)
            }
        } label: {
            content
                .padding(PetaloSpacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(cardBackground)
                .overlay(alignment: .leading) {
                    // Tint stripe on the leading edge — same visual
                    // weight as a credit-card stripe, just 2px wide.
                    // Reads as "this is the trend direction" without
                    // needing the user to read the headline first.
                    RoundedRectangle(cornerRadius: 1, style: .continuous)
                        .fill(tintColor)
                        .frame(width: 3)
                        .padding(.vertical, PetaloSpacing.md)
                        .padding(.leading, 1)
                }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(recommendation.headline). \(recommendation.actionLabel)"
        )
        .accessibilityAddTraits(.isButton)
        .onAppear {
            AnalyticsService.shared.track(
                .trendRecommendationShown(
                    direction: recommendation.direction.analyticsTag
                )
            )
        }
    }

    // MARK: - Body parts

    private var content: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            header
            Text(EmphasizedText.attributed(recommendation.body))
                .font(.system(.subheadline, design: .default))
                .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                .multilineTextAlignment(.leading)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
            actionPill
                .padding(.top, PetaloSpacing.xs)
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(recommendation.eyebrow)
                    .font(.system(size: 11, weight: .semibold, design: .default))
                    .tracking(0.8)
                    .foregroundStyle(tintColor)
                Text(recommendation.headline)
                    .font(PetaloTypography.Bloom.title(20))
                    .foregroundStyle(PetaloColors.Quiet.label)
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)
            }
            Spacer()
            directionGlyph
        }
    }

    /// Small circular tint badge with the directional arrow. Same
    /// visual size as the PetalMark on TimelineShedHistoryCard so the
    /// two cards' headers feel like the same family.
    private var directionGlyph: some View {
        ZStack {
            Circle()
                .fill(tintColor.opacity(0.14))
                .frame(width: 28, height: 28)
            Image(systemName: directionSymbol)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(tintColor)
                // Bounce when the direction changes between renders
                // (e.g., the user opens Timeline the day after a
                // shift). Subtle — re-renders on appear are silent.
                .symbolEffect(.bounce, value: recommendation.direction)
        }
        .accessibilityHidden(true)
    }

    /// Pill CTA — matches the tap target the user expects (button-
    /// shaped, with a chevron) even though the entire card is also
    /// tappable. Two affordances, one action — same pattern as
    /// PhotoToolsCard's tiles.
    private var actionPill: some View {
        HStack(spacing: 4) {
            Text(recommendation.actionLabel)
                .font(.system(.footnote, design: .default).weight(.semibold))
            Image(systemName: "arrow.forward")
                .font(.system(size: 11, weight: .semibold))
        }
        .foregroundStyle(tintColor.darker(by: 0.12))
        .padding(.horizontal, PetaloSpacing.sm)
        .padding(.vertical, 6)
        .background(
            Capsule().fill(tintColor.opacity(0.12))
        )
        .overlay(
            Capsule().stroke(tintColor.opacity(0.25), lineWidth: 0.5)
        )
    }

    // MARK: - Direction → visual mapping

    private var tintColor: Color {
        switch recommendation.direction {
        case .up:      return PetaloColors.Bloom.dustyRose
        case .down:    return PetaloColors.Bloom.sage
        case .neutral: return PetaloColors.Bloom.gold
        }
    }

    private var directionSymbol: String {
        switch recommendation.direction {
        case .up:      return "arrow.up.right"
        case .down:    return "arrow.down.right"
        case .neutral: return "arrow.forward"
        }
    }

    private var matchingModule: LearnModule? {
        LearnLibrary.all.first(where: { $0.id == recommendation.actionModuleID })
    }

    // MARK: - Card chrome

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(PetaloColors.Quiet.backgroundSecondary)
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(tintColor.opacity(0.30), lineWidth: 0.5)
            )
            .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.05),
                    radius: 12, x: 0, y: 4)
    }
}

// MARK: - Color helper

private extension Color {
    /// Slightly darker version of the color for the CTA text — keeps
    /// AA contrast on the tinted pill background.
    func darker(by fraction: Double) -> Color {
        let ui = UIColor(self)
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard ui.getHue(&h, saturation: &s, brightness: &b, alpha: &a) else {
            return self
        }
        let newB = max(0, b - CGFloat(fraction))
        return Color(hue: Double(h), saturation: Double(s), brightness: Double(newB), opacity: Double(a))
    }
}

// MARK: - Preview

#Preview("Up — heavier") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        TrendRecommendationCard(
            recommendation: TrendRecommendation.content(for: .up),
            onOpenArticle: { _ in }
        )
        .padding(PetaloSpacing.screenHorizontal)
    }
}

#Preview("Down — easing") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        TrendRecommendationCard(
            recommendation: TrendRecommendation.content(for: .down),
            onOpenArticle: { _ in }
        )
        .padding(PetaloSpacing.screenHorizontal)
    }
}

#Preview("Neutral — steady") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        TrendRecommendationCard(
            recommendation: TrendRecommendation.content(for: .neutral),
            onOpenArticle: { _ in }
        )
        .padding(PetaloSpacing.screenHorizontal)
    }
}

//
//  ViewSuggestionsButton.swift
//  Petalo — Features / Today / Components
//
//  The "View suggestions →" CTA that sits immediately below the shed
//  history chart on the Today screen. Tap routes the user to the
//  Timeline tab where `TrendRecommendationCard` lives.
//
//  Visibility: should only render when there's actually a suggestion
//  to see — otherwise the button leads to a locked chart with no
//  recommendation, which is a dead-end. The parent (`TodayView`) gates
//  this on `TrendRecommendation.from(logs:) != nil` so the button
//  appears the moment the trendline unlocks (≥ 7 logged shedding days)
//  and disappears if the user's data goes stale.
//
//  Visual register
//  ---------------
//  Subtler than the onboarding `.petaloPrimary` button (which is
//  pure-rose and full-bleed) — this is a between-cards CTA, not the
//  primary action on the screen. Capsule, warm cream fill, peach
//  hairline stroke. Matches the visual weight of the recommendation
//  card's CTA pill so the language reads consistently across the
//  Today → Timeline transition.
//

import SwiftUI

struct ViewSuggestionsButton: View {

    /// Fires when the user taps. Parent owns the actual tab-switch via
    /// TabNavigator so this view stays presentational + testable.
    let onTap: () -> Void

    var body: some View {
        Button(action: {
            HapticEngine.shared.fire(.petalTapSecondary)
            onTap()
        }) {
            HStack(spacing: PetaloSpacing.xs) {
                Image(systemName: "sparkles")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(PetaloColors.Bloom.gold)
                Text("View suggestions")
                    .font(.system(.subheadline, design: .default).weight(.semibold))
                    .foregroundStyle(PetaloColors.Bloom.ink)
                Spacer(minLength: PetaloSpacing.sm)
                Image(systemName: "arrow.forward")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(PetaloColors.Bloom.inkSoft)
            }
            .padding(.horizontal, PetaloSpacing.md)
            .padding(.vertical, PetaloSpacing.sm + 2)
            .frame(maxWidth: .infinity)
            .background(background)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("View suggestions on Timeline tab")
        .accessibilityAddTraits(.isButton)
    }

    private var background: some View {
        Capsule(style: .continuous)
            .fill(PetaloColors.Quiet.backgroundSecondary)
            .overlay(
                Capsule(style: .continuous)
                    .stroke(PetaloColors.Bloom.peach.opacity(0.55), lineWidth: 0.75)
            )
            .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.04),
                    radius: 6, x: 0, y: 2)
    }
}

#Preview {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        ViewSuggestionsButton(onTap: {})
            .padding(.horizontal, PetaloSpacing.screenHorizontal)
    }
}

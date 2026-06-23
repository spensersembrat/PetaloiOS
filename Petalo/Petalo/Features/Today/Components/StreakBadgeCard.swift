//
//  StreakBadgeCard.swift
//  Petalo — Features / Today
//
//  The home-screen sibling of the onboarding "Day 1 done." reveal
//  (FirstLogScreen). Shown once the user has completed today's log, it
//  celebrates the *real* streak — "Day 2 done." on day two, "Day 3 done."
//  on day three, and so on — and renders the same seven-day runway so the
//  visual language matches the onboarding moment exactly.
//
//  The headline number is the true consecutive-day streak; the runway
//  shows the user's position within the current 7-day cycle (past days
//  filled, today active/gold, upcoming days dashed).
//

import SwiftUI

struct StreakBadgeCard: View {

    /// Consecutive days logged, ending today (always ≥ 1 when shown).
    let streak: Int

    @State private var futureDaysVisible = false

    /// Position within the current 7-day cycle (1...7). Wraps weekly so a
    /// long streak still reads as a clean week runway while the headline
    /// carries the true total.
    private var weekDayIndex: Int { ((max(streak, 1) - 1) % 7) + 1 }

    private var subtitle: String {
        streak <= 1
            ? "Your streak begins now."
            : "\(streak)-day streak. Keep showing up."
    }

    var body: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Day \(streak) done.")
                    .font(.system(.headline, design: .default).weight(.semibold))
                    .foregroundStyle(PetaloColors.Bloom.ink)
                Text(subtitle)
                    .font(.system(.subheadline, design: .default))
                    .foregroundStyle(PetaloColors.Bloom.inkSoft)
            }
            weekRunway
        }
        .padding(PetaloSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PetaloColors.Bloom.cream.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(PetaloColors.Bloom.gold.opacity(0.3), lineWidth: 1)
                )
        )
        .task {
            try? await Task.sleep(for: .milliseconds(280))
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                futureDaysVisible = true
            }
        }
    }

    private var weekRunway: some View {
        HStack(spacing: 6) {
            ForEach(1...7, id: \.self) { day in
                streakDayCircle(day: day, state: state(for: day))
                    .opacity(showImmediately(day) || futureDaysVisible ? 1 : 0)
                    .scaleEffect(showImmediately(day) || futureDaysVisible ? 1 : 0.6)
            }
            Spacer(minLength: 0)
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: futureDaysVisible)
    }

    private enum DayState { case done, active, upcoming }

    private func state(for day: Int) -> DayState {
        if day < weekDayIndex { return .done }
        if day == weekDayIndex { return .active }
        return .upcoming
    }

    /// Past + active days are present from the first frame; upcoming days
    /// cascade in once `futureDaysVisible` flips (mirrors onboarding).
    private func showImmediately(_ day: Int) -> Bool { day <= weekDayIndex }

    @ViewBuilder
    private func streakDayCircle(day: Int, state: DayState) -> some View {
        switch state {
        case .active:
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [PetaloColors.Bloom.gold, PetaloColors.Bloom.peach],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 40, height: 40)
                Text("\(day)")
                    .font(.system(.headline, design: .serif).weight(.bold))
                    .foregroundStyle(Color.white)
            }
            .accessibilityLabel("Day \(day), logged today.")
        case .done:
            ZStack {
                Circle()
                    .fill(PetaloColors.Bloom.gold.opacity(0.28))
                    .frame(width: 32, height: 32)
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(PetaloColors.Bloom.gold)
            }
            .accessibilityLabel("Day \(day), complete.")
        case .upcoming:
            ZStack {
                Circle()
                    .fill(PetaloColors.Bloom.ink.opacity(0.06))
                    .frame(width: 32, height: 32)
                Circle()
                    .stroke(PetaloColors.Bloom.ink.opacity(0.18),
                            style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    .frame(width: 32, height: 32)
                Text("\(day)")
                    .font(.system(.footnote, design: .serif).weight(.semibold))
                    .foregroundStyle(PetaloColors.Bloom.ink.opacity(0.35))
            }
            .accessibilityLabel("Day \(day), upcoming.")
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        StreakBadgeCard(streak: 1)
        StreakBadgeCard(streak: 3)
        StreakBadgeCard(streak: 9)
    }
    .padding()
    .background(PetaloColors.Quiet.background)
}

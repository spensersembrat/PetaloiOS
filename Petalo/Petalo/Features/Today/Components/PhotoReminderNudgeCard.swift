//
//  PhotoReminderNudgeCard.swift
//  Petalo — Features / Today / Components
//
//  One-shot opt-in card for the weekly photo reminder. Sits in Today's stack
//  between the shed log and the week-photo card the first time a user lands
//  on Today after onboarding, and ONLY when:
//
//   • `Defaults[.photoReminderEnabled]`   == false
//   • `Defaults[.photoReminderPromptShown]` == false
//
//  After the user taps "Set it up" (which opens PhotoReminderSheet) or "Not
//  now" (which dismisses), `photoReminderPromptShown` flips to true and the
//  card never re-appears here. Settings → Reminders is the permanent home.
//
//  Brand §16 — we never bait the OS permission dialog. This card itself
//  doesn't request anything; it's purely an in-app affordance.
//

import SwiftUI

struct PhotoReminderNudgeCard: View {

    let onSetUp: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: PetaloSpacing.md) {
            iconBubble
            VStack(alignment: .leading, spacing: 6) {
                Text("Want a gentle weekly nudge?")
                    .font(PetaloTypography.Bloom.title(18))
                    .foregroundStyle(PetaloColors.Quiet.label)
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)
                Text("Pick a day and we'll quietly remind you when your weekly photo is ready.")
                    .font(.system(.footnote, design: .default))
                    .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 10) {
                    Button("Set it up", action: onSetUp)
                        .font(.system(.footnote, design: .default).weight(.semibold))
                        .foregroundStyle(PetaloColors.Bloom.cream)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            Capsule().fill(PetaloColors.Bloom.roseDeep)
                        )

                    Button("Not now", action: onDismiss)
                        .font(.system(.footnote, design: .default).weight(.medium))
                        .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
        }
        .padding(PetaloSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
        .accessibilityElement(children: .contain)
    }

    private var iconBubble: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [PetaloColors.Bloom.peach, PetaloColors.Bloom.dustyRose.opacity(0.85)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
                .frame(width: 44, height: 44)
            Image(systemName: "bell.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.white)
        }
        .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.25), radius: 8, x: 0, y: 4)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(PetaloColors.Quiet.backgroundSecondary)
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(PetaloColors.Bloom.peach.opacity(0.30), lineWidth: 0.5)
            )
            .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.06), radius: 14, x: 0, y: 5)
    }
}

#Preview {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        PhotoReminderNudgeCard(onSetUp: {}, onDismiss: {})
            .padding(PetaloSpacing.screenHorizontal)
    }
}

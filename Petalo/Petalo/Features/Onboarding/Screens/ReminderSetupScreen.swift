//
//  ReminderSetupScreen.swift
//  Petalo — Features / Onboarding (v2, screen 26 of 30)
//
//  Day + time picker for the weekly photo reminder. Visually mirrors
//  the in-app `PhotoReminderSheet` (cream canvas, day chips with the
//  first-letter-on-top label, single-row hour picker, quiet-hours
//  footnote) so the user sees the same control twice and recognizes it
//  later in Settings.
//
//  Permission flow
//  ---------------
//  This screen captures PREFERENCE only (day/hour and the opt-in
//  toggle). The actual OS notification permission is requested on the
//  next screen, `NotificationsPermissionScreen`, so the user gets the
//  ask having already committed to the value. If they enable the
//  reminder here and then deny permission on the next screen, the
//  scheduler is permission-aware and will no-op gracefully (no broken
//  state, just no notification fires).
//

import SwiftUI

struct ReminderSetupScreen: View {

    @Bindable var store: OnboardingStore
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
                    dayPicker
                    hourPicker
                    enableToggle
                }
                .padding(.top, PetaloSpacing.md)
            },
            footer: {
                Button(action: handleContinue) {
                    Text(store.reminderEnabled ? "Set my reminder" : "Continue without")
                }
                .buttonStyle(.petaloPrimary)
            }
        )
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            Text("A gentle weekly reminder?")
                .font(PetaloTypography.Bloom.title(28))
                .foregroundStyle(BloomMood.cream.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.85)

            Text("Weekly photos are the heartbeat of your timeline. We'll nudge you once on the day that works for you. Never more.")
                .font(.system(.body, design: .default))
                .foregroundStyle(BloomMood.cream.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Day picker

    private var dayPicker: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            sectionLabel("Day of the week")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Self.weekdays, id: \.calendarValue) { day in
                        dayChip(day)
                    }
                }
                .padding(.horizontal, 2)
                .padding(.vertical, 4)
            }
        }
    }

    @ViewBuilder
    private func dayChip(_ day: Weekday) -> some View {
        let isPicked = store.reminderWeekday == day.calendarValue
        Button {
            HapticEngine.shared.fire(.petalTapSecondary)
            store.reminderWeekday = day.calendarValue
        } label: {
            VStack(spacing: 2) {
                Text(day.shortLabel.uppercased())
                    .font(.system(size: 11, weight: .semibold, design: .default))
                    .tracking(0.6)
                    .foregroundStyle(isPicked
                                     ? PetaloColors.Bloom.cream
                                     : PetaloColors.Bloom.inkSoft)
                Text(day.firstLetter)
                    .font(PetaloTypography.Bloom.title(20))
                    .foregroundStyle(isPicked
                                     ? PetaloColors.Bloom.cream
                                     : PetaloColors.Bloom.ink)
            }
            .frame(width: 56, height: 64)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isPicked
                          ? PetaloColors.Bloom.roseDeep
                          : Color.white.opacity(0.6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isPicked
                            ? Color.white.opacity(0.5)
                            : PetaloColors.Bloom.inkSoft.opacity(0.15),
                            lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(day.fullLabel)
        .accessibilityAddTraits(isPicked ? [.isSelected] : [])
    }

    // MARK: - Hour picker

    private var hourPicker: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            sectionLabel("Time")
            HStack {
                Image(systemName: "clock")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(PetaloColors.Bloom.inkSoft)
                Text(Self.formattedHour(store.reminderHour))
                    .font(PetaloTypography.Bloom.title(20))
                    .foregroundStyle(PetaloColors.Bloom.ink)
                Spacer()
                Picker("", selection: $store.reminderHour) {
                    ForEach(7...21, id: \.self) { h in
                        Text(Self.formattedHour(h)).tag(h)
                    }
                }
                .pickerStyle(.menu)
                .tint(PetaloColors.Bloom.roseDeep)
                .onChange(of: store.reminderHour) { _, _ in
                    HapticEngine.shared.fire(.petalTapSecondary)
                }
            }
            .padding(.horizontal, PetaloSpacing.md)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(PetaloColors.Bloom.inkSoft.opacity(0.15), lineWidth: 0.5)
                    )
            )

            Text("Quiet hours 10 pm to 7 am are enforced. We'll slide a late pick into the next morning.")
                .font(.system(.caption, design: .default))
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
                .padding(.horizontal, 4)
        }
    }

    // MARK: - Enable toggle

    private var enableToggle: some View {
        Toggle(isOn: $store.reminderEnabled) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Remind me weekly")
                    .font(.system(.headline, design: .default).weight(.semibold))
                    .foregroundStyle(PetaloColors.Bloom.ink)
                Text(toggleSubline)
                    .font(.system(.caption, design: .default))
                    .foregroundStyle(PetaloColors.Bloom.inkSoft)
            }
        }
        .tint(PetaloColors.Bloom.roseDeep)
        .padding(PetaloSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(PetaloColors.Bloom.inkSoft.opacity(0.15), lineWidth: 0.5)
                )
        )
        .onChange(of: store.reminderEnabled) { _, _ in
            HapticEngine.shared.fire(.petalTapSecondary)
        }
    }

    private var toggleSubline: String {
        guard store.reminderEnabled else { return "We won't ping you." }
        return "We'll ask permission on the next screen."
    }

    // MARK: - Section label

    @ViewBuilder
    private func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.system(size: 11, weight: .semibold, design: .default))
            .tracking(0.8)
            .foregroundStyle(PetaloColors.Quiet.accent)
    }

    // MARK: - Continue

    private func handleContinue() {
        HapticEngine.shared.fire(.petalTap)
        AnalyticsService.shared.track(.onbReminderSetupCompleted(
            enabled: store.reminderEnabled,
            weekday: store.reminderWeekday,
            hour: store.reminderHour
        ))
        onContinue()
    }

    // MARK: - Weekday model (mirrors PhotoReminderSheet.Weekday)

    private struct Weekday {
        let calendarValue: Int
        let shortLabel: String   // "Sun"
        let firstLetter: String  // "S"
        let fullLabel: String    // "Sunday"
    }

    private static let weekdays: [Weekday] = {
        let symbols = Calendar.current.weekdaySymbols
        let shortSymbols = Calendar.current.shortWeekdaySymbols
        return (0..<7).map { idx in
            Weekday(
                calendarValue: idx + 1,
                shortLabel:    shortSymbols[idx],
                firstLetter:   String(shortSymbols[idx].prefix(1)),
                fullLabel:     symbols[idx]
            )
        }
    }()

    // MARK: - Hour formatter

    static func formattedHour(_ h: Int) -> String {
        var comps = DateComponents()
        comps.hour = h
        comps.minute = 0
        let date = Calendar.current.date(from: comps) ?? .now
        let f = DateFormatter()
        f.locale = .current
        f.setLocalizedDateFormatFromTemplate("j")
        return f.string(from: date)
    }
}

#Preview {
    ReminderSetupScreen(store: OnboardingStore(), onContinue: {}, onBack: {})
}

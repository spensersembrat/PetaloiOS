//
//  PhotoReminderSheet.swift
//  Petalo — Features / Notifications (F-NOT — n_photo_weekly opt-in)
//
//  Single sheet that owns the user-facing side of the weekly photo reminder:
//   1. Explains the cadence (once a week, calm copy).
//   2. Lets the user pick a day of week + hour.
//   3. On "Turn it on", asks the OS for notification permission, persists
//      the choice, schedules `n_photo_weekly`, dismisses.
//
//  Two entry points:
//   • Source = "today_nudge" — soft one-shot card on Today.
//   • Source = "settings"    — from Settings → Photo reminder.
//
//  Brand §16 hard rules respected:
//   • Permission requested ONLY in response to a user tap on "Turn it on".
//     We never pre-prompt or back-prompt on cold launch.
//   • No streak language. Copy is "gentle nudge", not "don't break it".
//   • Quiet hours (22:00–07:00) are enforced inside the scheduler.
//
//  Layout:
//      ┌──────────────────────────────────────────┐
//      │            ✿                              │
//      │  A gentle weekly reminder?                │
//      │  Photos take 60 seconds. We'll nudge      │
//      │  you on the day that works for you.       │
//      │                                           │
//      │  Day        [Sun · Mon · Tue · ...]       │  ← scrollable day chips
//      │  Time       [ 9 : 00 ]                    │  ← hour wheel
//      │                                           │
//      │  ┌─────────────────────────────────────┐  │
//      │  │      Turn it on                     │  │
//      │  └─────────────────────────────────────┘  │
//      │              Maybe later                  │
//      └──────────────────────────────────────────┘
//

import SwiftUI
import Defaults

struct PhotoReminderSheet: View {

    enum Source: String { case todayNudge = "today_nudge", settings = "settings" }

    let source: Source

    /// Optional dismissal callback so callers can react (e.g. dismiss the
    /// inline Today nudge card with an animation).
    var onDismiss: (() -> Void)? = nil

    @Environment(\.dismiss) private var dismiss

    @Default(.photoReminderEnabled) private var isEnabled
    @Default(.photoReminderWeekday) private var weekday
    @Default(.photoReminderHour)    private var hour
    @Default(.photoReminderPromptShown) private var promptShown

    @State private var pickedWeekday: Int
    @State private var pickedHour: Int
    @State private var isWorking: Bool = false
    /// Surfaced inline if the OS reports `.denied` so the user can deep-link
    /// to Settings.app instead of being stuck on a non-functional toggle.
    @State private var permissionDenied: Bool = false

    init(source: Source, onDismiss: (() -> Void)? = nil) {
        self.source = source
        self.onDismiss = onDismiss
        // Read directly off Defaults at init time so the picker reflects the
        // last saved choice even on first appear (the @Default property
        // wrappers above do the same thing once the body renders, but State
        // needs an initial value).
        self._pickedWeekday = State(initialValue: Defaults[.photoReminderWeekday])
        self._pickedHour    = State(initialValue: Defaults[.photoReminderHour])
    }

    var body: some View {
        ZStack {
            BloomMood.cream.gradient.ignoresSafeArea()

            VStack(spacing: 0) {
                grabber
                ScrollView {
                    VStack(alignment: .leading, spacing: PetaloSpacing.lg) {
                        headerArt
                        copy
                        if permissionDenied { deniedNotice }
                        dayPicker
                        hourPicker
                        if isEnabled { offSwitch }
                    }
                    .padding(.horizontal, PetaloSpacing.screenHorizontal)
                    .padding(.top, PetaloSpacing.md)
                    .padding(.bottom, 140)
                }
                .scrollIndicators(.hidden)
            }

            VStack {
                Spacer()
                ctaBlock
                    .padding(.horizontal, PetaloSpacing.screenHorizontal)
                    .padding(.bottom, PetaloSpacing.lg)
                    .background(
                        LinearGradient(
                            colors: [PetaloColors.Bloom.cream.opacity(0), PetaloColors.Bloom.cream],
                            startPoint: .top, endPoint: .bottom
                        )
                        .allowsHitTesting(false)
                    )
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .environment(\.bloomMood, .cream)
        .preferredColorScheme(.light)
        .onAppear {
            AnalyticsService.shared.track(.photoReminderSheetViewed(source: source.rawValue))
            Task { @MainActor in
                let status = await NotificationScheduler.shared.authorizationStatus()
                permissionDenied = (status == .denied)
            }
            if source == .todayNudge {
                promptShown = true
            }
        }
        .interactiveDismissDisabled(isWorking)
    }

    // MARK: - Header chrome

    private var grabber: some View {
        Capsule()
            .fill(PetaloColors.Bloom.inkSoft.opacity(0.25))
            .frame(width: 40, height: 4)
            .padding(.top, 8)
    }

    private var headerArt: some View {
        HStack {
            PetalMark(size: 38, rotation: .degrees(-8))
                .opacity(0.85)
            Spacer()
        }
        .padding(.top, PetaloSpacing.lg)
    }

    private var copy: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            Text("A gentle weekly reminder?")
                .font(PetaloTypography.Bloom.title(28))
                .foregroundStyle(PetaloColors.Bloom.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
            Text("Weekly photos are the heartbeat of your timeline. We'll nudge you once on the day that works for you — never more.")
                .font(.system(.body, design: .default))
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var deniedNotice: some View {
        HStack(alignment: .top, spacing: PetaloSpacing.sm) {
            Image(systemName: "bell.slash.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(PetaloColors.Bloom.roseDeep)
            VStack(alignment: .leading, spacing: 4) {
                Text("Notifications are off for Petalo")
                    .font(.system(.subheadline, design: .default).weight(.semibold))
                    .foregroundStyle(PetaloColors.Bloom.ink)
                Text("Turn them on in Settings and we can pencil in your weekly nudge.")
                    .font(.system(.footnote, design: .default))
                    .foregroundStyle(PetaloColors.Bloom.inkSoft)
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                .font(.system(.footnote, design: .default).weight(.semibold))
                .foregroundStyle(PetaloColors.Bloom.roseDeep)
                .padding(.top, 2)
            }
            Spacer(minLength: 0)
        }
        .padding(PetaloSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.7))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(PetaloColors.Bloom.roseDeep.opacity(0.2), lineWidth: 0.5)
                )
        )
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
        let isPicked = pickedWeekday == day.calendarValue
        Button {
            HapticEngine.shared.fire(.petalTapSecondary)
            pickedWeekday = day.calendarValue
        } label: {
            VStack(spacing: 2) {
                Text(day.shortLabel.uppercased())
                    .font(.system(size: 11, weight: .semibold, design: .default))
                    .tracking(0.6)
                    .foregroundStyle(isPicked ? PetaloColors.Bloom.cream : PetaloColors.Bloom.inkSoft)
                Text(day.firstLetter)
                    .font(PetaloTypography.Bloom.title(20))
                    .foregroundStyle(isPicked ? PetaloColors.Bloom.cream : PetaloColors.Bloom.ink)
            }
            .frame(width: 56, height: 64)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isPicked ? PetaloColors.Bloom.roseDeep : Color.white.opacity(0.6))
                    .shadow(color: isPicked ? PetaloColors.Bloom.roseDeep.opacity(0.35) : .clear,
                            radius: 10, x: 0, y: 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isPicked ? Color.white.opacity(0.5) : PetaloColors.Bloom.inkSoft.opacity(0.15),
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
                Text(Self.formattedHour(pickedHour))
                    .font(PetaloTypography.Bloom.title(20))
                    .foregroundStyle(PetaloColors.Bloom.ink)
                Spacer()
                Picker("", selection: $pickedHour) {
                    ForEach(7...21, id: \.self) { h in
                        Text(Self.formattedHour(h)).tag(h)
                    }
                }
                .pickerStyle(.menu)
                .tint(PetaloColors.Bloom.roseDeep)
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

            Text("Quiet hours 10 pm – 7 am are enforced; we'll slide a late pick into the next morning.")
                .font(.system(.caption, design: .default))
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
                .padding(.horizontal, 4)
        }
    }

    // MARK: - Off switch (only shown when already enabled)

    private var offSwitch: some View {
        Button {
            HapticEngine.shared.fire(.petalTapSecondary)
            Task { @MainActor in
                isEnabled = false
                NotificationScheduler.shared.cancelWeeklyPhotoReminder()
                AnalyticsService.shared.track(.photoReminderEnabledChanged(
                    enabled: false,
                    weekday: pickedWeekday,
                    hour:    pickedHour
                ))
                onDismiss?()
                dismiss()
            }
        } label: {
            Text("Turn off reminder")
                .font(.system(.body, design: .default).weight(.medium))
                .foregroundStyle(PetaloColors.Bloom.roseDeep)
                .frame(maxWidth: .infinity, minHeight: PetaloSpacing.minTouchTarget)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(PetaloColors.Bloom.roseDeep.opacity(0.3), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - CTA block

    private var ctaBlock: some View {
        VStack(spacing: PetaloSpacing.xs) {
            Button(action: handlePrimary) {
                if isWorking {
                    ProgressView()
                        .tint(PetaloColors.Bloom.cream)
                } else {
                    Text(primaryCTALabel)
                }
            }
            .buttonStyle(.petaloPrimary)
            .disabled(isWorking || permissionDenied)
            .opacity(permissionDenied ? 0.4 : 1.0)

            Button("Maybe later") {
                HapticEngine.shared.fire(.petalTapSecondary)
                onDismiss?()
                dismiss()
            }
            .buttonStyle(.petaloSecondary)
        }
    }

    private var primaryCTALabel: String {
        if isEnabled { return "Save changes" }
        return "Turn it on"
    }

    // MARK: - Sections helpers

    @ViewBuilder
    private func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.system(size: 11, weight: .semibold, design: .default))
            .tracking(0.8)
            .foregroundStyle(PetaloColors.Quiet.accent)
    }

    // MARK: - Actions

    private func handlePrimary() {
        guard !isWorking else { return }
        isWorking = true
        Task { @MainActor in
            defer { isWorking = false }

            // 1. Ask the OS for permission. If we already have it, this is a
            //    no-op that returns true. If `.denied` we surface the deep
            //    link instead of pretending to schedule.
            AnalyticsService.shared.track(.permissionNotificationsRequested)
            let granted = await NotificationScheduler.shared.requestAuthorization()
            AnalyticsService.shared.track(.permissionNotificationsResult(granted: granted))

            if !granted {
                permissionDenied = true
                return
            }

            // 2. Persist the picker choices. Done BEFORE scheduling so that
            //    `syncWeeklyPhotoReminderFromDefaults` (which Today calls on
            //    appear) is now correctly aligned.
            weekday   = pickedWeekday
            hour      = pickedHour
            isEnabled = true

            // 3. Schedule the actual local notification.
            await NotificationScheduler.shared.scheduleWeeklyPhotoReminder(
                weekday: pickedWeekday,
                hour:    pickedHour
            )

            AnalyticsService.shared.track(.photoReminderEnabledChanged(
                enabled: true,
                weekday: pickedWeekday,
                hour:    pickedHour
            ))
            HapticEngine.shared.fire(.gentleComplete)
            onDismiss?()
            dismiss()
        }
    }

    // MARK: - Static helpers

    static func formattedHour(_ h: Int) -> String {
        var comps = DateComponents()
        comps.hour = h
        comps.minute = 0
        let date = Calendar.current.date(from: comps) ?? .now
        let f = DateFormatter()
        f.locale = .current
        f.setLocalizedDateFormatFromTemplate("j") // user-locale hour-only format (e.g. "9 AM" or "09")
        return f.string(from: date)
    }

    // MARK: - Weekday model

    /// Calendar.current numbering: 1 = Sunday … 7 = Saturday. Same set we
    /// persist into Defaults.
    private struct Weekday {
        let calendarValue: Int
        let shortLabel:    String   // "Sun"
        let firstLetter:   String   // "S"
        let fullLabel:     String   // "Sunday"
    }

    private static let weekdays: [Weekday] = {
        let symbols = Calendar.current.weekdaySymbols          // ["Sunday", ..., "Saturday"]
        let shortSymbols = Calendar.current.shortWeekdaySymbols // ["Sun", ..., "Sat"]
        return (0..<7).map { idx in
            Weekday(
                calendarValue: idx + 1,
                shortLabel:    shortSymbols[idx],
                firstLetter:   String(shortSymbols[idx].prefix(1)),
                fullLabel:     symbols[idx]
            )
        }
    }()
}

// MARK: - Preview

#Preview("Fresh") {
    PhotoReminderSheet(source: .todayNudge)
}

#Preview("Already enabled") {
    let _ = { () -> Void in
        Defaults[.photoReminderEnabled] = true
        Defaults[.photoReminderWeekday] = 4
        Defaults[.photoReminderHour]    = 18
    }()
    return PhotoReminderSheet(source: .settings)
}

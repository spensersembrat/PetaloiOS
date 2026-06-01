//
//  NotificationsPermissionScreen.swift
//  Petalo — Features / Onboarding (v2, screen 28 of 30)
//
//  Pre-permission primer + the actual UNUserNotificationCenter authorization
//  prompt. Always shown, even if the user opted out of the reminder on
//  ReminderSetupScreen, because we also use notifications for the weekly
//  milestone reveals + paywall expiry warnings.
//
//  Mood: cream. Light, low-pressure. Big single "Allow" CTA + small "Not
//  now" link. Whatever the user picks, we advance — this is never a
//  blocker.
//
//  Why we don't roll this into ReminderSetup
//  -----------------------------------------
//  iOS only lets us request notification permission once. If we ask
//  during ReminderSetup and the user denies, we can never re-ask
//  in-app. By splitting setup (preference) from permission (OS prompt),
//  we let the user think about their weekly schedule first, then make
//  the permission decision having already committed to the value.
//

import SwiftUI
import UserNotifications

struct NotificationsPermissionScreen: View {

    /// We bind to the OnboardingStore so we can read the reminder-enabled
    /// preference set on the previous screen, and unset it if the user
    /// chooses "Not now" here (so we don't leave the app in a state where
    /// the user opted into a reminder but we have no permission to fire
    /// it).
    @Bindable var store: OnboardingStore
    let onContinue: () -> Void
    let onBack: () -> Void

    @State private var hasRequested = false
    @State private var lastResult: Bool?

    var body: some View {
        OnboardingScaffold(
            mood: .cream,
            onBack: onBack,
            progress: nil,
            content: {
                VStack(spacing: PetaloSpacing.lg) {
                    Spacer(minLength: PetaloSpacing.md)
                    hero
                    headline
                    valueBullets
                    Spacer(minLength: PetaloSpacing.md)
                }
            },
            footer: {
                VStack(spacing: PetaloSpacing.xs) {
                    Button("Allow notifications") {
                        Task { await requestPermissionAsync(autoTriggered: false) }
                    }
                    .buttonStyle(.petaloPrimary)
                    .disabled(hasRequested)
                    .opacity(hasRequested ? 0.6 : 1)

                    Button("Not now") {
                        HapticEngine.shared.fire(.petalTapSecondary)
                        // Keep state coherent: if the user declines the
                        // permission primer, also unset the reminder
                        // preference so we don't silently schedule a
                        // notification that will never fire.
                        store.reminderEnabled = false
                        onContinue()
                    }
                    .buttonStyle(.petaloSecondary)
                    .foregroundStyle(BloomMood.cream.inkSoft)
                }
            }
        )
        .task {
            AnalyticsService.shared.track(.onbNotificationsPrimerViewed)
            // If the user toggled the weekly reminder ON on the previous
            // screen, we auto-request notification permission as soon as
            // this screen lands. Without this, opting into a reminder
            // would silently produce a non-functional reminder if the
            // user then tapped "Not now" on the primer. Auto-firing is
            // OK here because the user has already shown explicit
            // intent (the toggle on ReminderSetupScreen).
            if store.reminderEnabled, !hasRequested {
                // Small delay so the screen has a beat to render and the
                // user reads context before the OS sheet pops; otherwise
                // it feels like the alert ambushed them.
                try? await Task.sleep(for: .milliseconds(450))
                await requestPermissionAsync(autoTriggered: true)
            }
        }
    }

    // MARK: - Hero

    private var hero: some View {
        ZStack {
            Circle()
                .fill(PetaloColors.Bloom.peach.opacity(0.25))
                .frame(width: 140, height: 140)
            Image(systemName: "bell.badge.fill")
                .font(.system(size: 56, weight: .semibold))
                .foregroundStyle(BloomMood.cream.ink)
                .symbolEffect(.bounce, options: .nonRepeating)
        }
    }

    // MARK: - Headline

    private var headline: some View {
        VStack(spacing: PetaloSpacing.xs) {
            Text(EmphasizedText.attributed("One **gentle nudge** on photo day."))
                .font(PetaloTypography.Bloom.hero(28))
                .foregroundStyle(BloomMood.cream.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, PetaloSpacing.sm)

            Text("That's all we send. No streak guilt. No marketing.")
                .font(.system(.body, design: .default))
                .foregroundStyle(BloomMood.cream.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, PetaloSpacing.md)
        }
    }

    // MARK: - Value bullets

    private var valueBullets: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            bullet(symbol: "calendar", text: "Photo day reminder.")
            bullet(symbol: "sparkles", text: "When you unlock a milestone.")
            bullet(symbol: "checkmark.shield.fill", text: "Never about marketing.")
        }
        .padding(.horizontal, PetaloSpacing.md)
    }

    private func bullet(symbol: String, text: String) -> some View {
        HStack(spacing: PetaloSpacing.sm) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(PetaloColors.Bloom.gold)
                .frame(width: 24)
            Text(text)
                .font(.system(.subheadline, design: .default))
                .foregroundStyle(BloomMood.cream.ink)
            Spacer()
        }
    }

    // MARK: - Permission request

    /// Single async entry point used by both the manual "Allow" button
    /// and the auto-fire path triggered when the user opted into the
    /// weekly reminder on the previous screen. `autoTriggered: true`
    /// suppresses the tap haptic (no tap happened) but otherwise the
    /// flow is identical.
    @MainActor
    private func requestPermissionAsync(autoTriggered: Bool) async {
        guard !hasRequested else { return }
        hasRequested = true
        if !autoTriggered { HapticEngine.shared.fire(.petalTap) }
        AnalyticsService.shared.track(.permissionNotificationsRequested)

        let granted = (try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        lastResult = granted
        AnalyticsService.shared.track(.permissionNotificationsResult(granted: granted))
        if granted {
            HapticEngine.shared.fire(.weeklyUnlock)
        } else {
            // Permission denied: drop the reminder preference too so
            // the rest of the app's state stays coherent.
            store.reminderEnabled = false
        }
        // Small delay so the user sees the system sheet dismiss
        // before we transition.
        try? await Task.sleep(for: .milliseconds(350))
        onContinue()
    }
}

#Preview {
    NotificationsPermissionScreen(store: OnboardingStore(), onContinue: {}, onBack: {})
}

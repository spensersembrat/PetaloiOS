//
//  SyncSettings.swift
//  Petalo — Core / Persistence
//
//  Backed by `Defaults` (Sindre Sorhus) — Tech §11 + §17 #8.
//  Persists the user's iCloud-sync opt-in across launches.
//

import Foundation
import Defaults

extension Defaults.Keys {
    /// Tech §3.2 + §16.5 — opt-in but prompted once on second launch (TQ8).
    public static let iCloudSyncEnabled = Key<Bool>("petalo.sync.iCloudEnabled", default: false)

    /// Has the iCloud sync opt-in prompt been shown? Tech §16.5: never re-prompt
    /// as a popup; lives permanently in Settings → Privacy & data afterwards.
    public static let iCloudSyncPromptShown = Key<Bool>("petalo.sync.iCloudPromptShown", default: false)

    /// Cold-launch counter so we can fire the iCloud prompt on launch 2 (Tech §16.5).
    public static let coldLaunchCount = Key<Int>("petalo.launch.coldCount", default: 0)

    /// AppRouter signal: have we ever completed onboarding?
    public static let hasCompletedOnboarding = Key<Bool>("petalo.onboarding.complete", default: false)

    /// One-way hashed install identifier used by Sentry + TelemetryDeck (Tech §8.1).
    public static let installHashID = Key<String>("petalo.install.hashID", default: "")

    /// Last session-end timestamp for the 4-hour push suppression rule (Tech §9).
    public static let lastSessionEndedAt = Key<Date?>("petalo.session.lastEndedAt", default: nil)

    /// Calm-mode preference duplicated here for super-cheap reads on Today / Timeline
    /// without round-tripping through SwiftData.
    public static let calmModeEnabled = Key<Bool>("petalo.display.calmMode", default: false)

    // MARK: - Weekly photo reminder (F-NOT — n_photo_weekly)
    //
    // Founder decision: photos are explicitly a *weekly* cadence (not daily),
    // and the reminder is opt-in. The user picks a day + time and is asked
    // for notification permission *only* when they opt in — never on cold
    // launch (Brand §16: never bait the OS permission prompt).
    //
    // Three keys instead of one combined struct so we can read each cheaply
    // from inside SwiftUI views without decoding.

    /// Has the user opted in to the weekly photo reminder? When false, no
    /// `n_photo_weekly` is scheduled regardless of permission state.
    public static let photoReminderEnabled = Key<Bool>("petalo.photoReminder.enabled", default: false)

    /// Weekday using `Calendar.current` numbering — 1 = Sunday, 7 = Saturday.
    /// Default matches `NotificationScheduler.scheduleWeeklyPhotoReminder`'s
    /// historic default so existing schedules stay coherent if we ever flip
    /// `photoReminderEnabled` to true silently in tests.
    public static let photoReminderWeekday = Key<Int>("petalo.photoReminder.weekday", default: 1)

    /// Local hour of day, 0–23. Clamped into the 07:00–21:00 quiet window by
    /// `NotificationScheduler.adjustedForQuietHours` at schedule time.
    public static let photoReminderHour = Key<Int>("petalo.photoReminder.hour", default: 9)

    /// Has the one-shot inline "set up reminder?" prompt been shown on Today?
    /// Tech §16.5 pattern — never re-prompt as an in-app card; user re-opens
    /// from Settings if they dismissed.
    public static let photoReminderPromptShown = Key<Bool>("petalo.photoReminder.promptShown", default: false)

    /// Has the user dismissed the "See an example" card on the Timeline tab?
    /// One-shot per install — Brand §16.5 — once dismissed, the only way it
    /// comes back is the debug "Reset 'See an example' card" button.
    public static let timelineExampleDismissed = Key<Bool>("petalo.timeline.exampleDismissed", default: false)

    // MARK: - Onboarding v2 — exclusive offer countdown

    /// Timestamp the ExclusiveOfferScreen countdown is anchored at, so the
    /// 10:00 timer survives backgrounding + relaunches (instead of
    /// resetting every time the screen mounts). Nil = the offer has not
    /// been shown yet. `AppRouter` writes this on first transition to
    /// `.exclusiveOffer`; the screen reads it and computes remaining
    /// time as `expiresAt - .now`.
    public static let exclusiveOfferExpiresAt = Key<Date?>("petalo.paywall.exclusiveOfferExpiresAt", default: nil)

    /// One-shot guard: once true, AppRouter never routes to
    /// `.exclusiveOffer` again, even on a fresh paywall dismiss. Goes
    /// true the moment the screen first mounts (not on dismiss) so we
    /// never double-show it.
    public static let exclusiveOfferShown = Key<Bool>("petalo.paywall.exclusiveOfferShown", default: false)

    // MARK: - Debug time-travel offset (DEBUG only — release builds keep it 0)
    //
    // Number of days to add to `Date.now` everywhere the app asks for
    // "now" via `AppClock.now`. The DebugTimeTravelView shift / jump
    // buttons mutate this so the entire app — Today picker, chart,
    // milestone unlocks, weekly photo cadence — sees a virtual "today"
    // without the user having to wait real wall-clock days.
    //
    // Persisted across launches so QA can leave the simulator parked
    // 4 weeks into the future between sessions. Reset to 0 by
    // "Reset signup to baseline" and "Restart onboarding".
    //
    // Release builds: this key still exists (so the Defaults schema
    // stays consistent across configs) but no UI mutates it and
    // `AppClock.now` ignores it under `#if !DEBUG` — see `AppClock`.
    public static let debugDayOffsetDays = Key<Int>("petalo.debug.dayOffsetDays", default: 0)
}

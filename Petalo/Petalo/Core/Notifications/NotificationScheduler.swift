//
//  NotificationScheduler.swift
//  Petalo — Core / Notifications
//
//  Source of truth: docs/TECHNICAL_ARCHITECTURE.md §9 + Flows §14.
//
//  v1 ships local notifications only — no APNs, no remote push, no badges.
//  Brand §16 hard rules:
//   • No pushes 22:00 – 07:00 local.
//   • No push within 4 hours of an in-app session.
//   • No streak language anywhere.
//   • `n_reengage_14d` fires once. Never repeated.
//

import Foundation
import UserNotifications
import Defaults

@MainActor
public final class NotificationScheduler {

    public static let shared = NotificationScheduler()

    private let center = UNUserNotificationCenter.current()

    private init() {}

    // MARK: - Permission

    /// Tech §10 — `.alert + .sound` only, NOT `.badge` (Brand §16).
    public func requestAuthorization() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .sound])
        } catch {
            AnalyticsService.shared.capture(error: error)
            return false
        }
    }

    public func authorizationStatus() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    // MARK: - Identifiers (Flows §14)

    public enum Identifier: String {
        case photoWeekly        = "n_photo_weekly"
        case milestonePeak      = "n_milestone_peak"
        case milestoneRegrowth  = "n_milestone_regrowth"
        case eduDrop            = "n_edu_drop"
        case reengage14d        = "n_reengage_14d"
        case trialD2Reminder    = "n_trial_d2_reminder"
    }

    // MARK: - Scheduling

    /// Schedules `n_photo_weekly` using the day/hour the user picked in the
    /// photo reminder sheet (Defaults: `photoReminderWeekday` / `photoReminderHour`).
    /// Defaults to Sunday 9am local if the user has never picked. Re-scheduled
    /// every time Today (S-TD-01) opens (Tech §9) — but only when the user
    /// has actually opted in (`Defaults[.photoReminderEnabled] == true`) AND
    /// has granted notification permission. Otherwise it's a no-op.
    public func scheduleWeeklyPhotoReminder(
        weekday: Int = 1,         // 1 = Sunday on `Calendar.current`
        hour: Int = 9,
        minute: Int = 0
    ) async {
        let identifier = Identifier.photoWeekly.rawValue
        center.removePendingNotificationRequests(withIdentifiers: [identifier])

        let content = UNMutableNotificationContent()
        content.title = "Petalo"
        content.body  = "Whenever you have a sec — this week's photo is ready when you are."

        var components = DateComponents()
        components.weekday = weekday
        components.hour = hour
        components.minute = minute
        let adjusted = adjustedForQuietHours(and4HourCooldown(components: components))

        let trigger = UNCalendarNotificationTrigger(dateMatching: adjusted, repeats: true)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        do { try await center.add(request) } catch {
            AnalyticsService.shared.capture(error: error)
        }
    }

    /// Reads the user's opt-in + weekday + hour from Defaults and schedules
    /// `n_photo_weekly` only when both conditions hold:
    ///   1. User toggled the reminder ON in Settings or the Today prompt.
    ///   2. Notification authorization is `.authorized` or `.provisional`.
    /// Safe to call on every Today open — the underlying scheduler clears
    /// the previous pending request first, so this is idempotent.
    public func syncWeeklyPhotoReminderFromDefaults() async {
        let identifier = Identifier.photoWeekly.rawValue
        guard Defaults[.photoReminderEnabled] else {
            center.removePendingNotificationRequests(withIdentifiers: [identifier])
            return
        }
        let status = await authorizationStatus()
        guard status == .authorized || status == .provisional else {
            center.removePendingNotificationRequests(withIdentifiers: [identifier])
            return
        }
        await scheduleWeeklyPhotoReminder(
            weekday: Defaults[.photoReminderWeekday],
            hour:    Defaults[.photoReminderHour]
        )
    }

    /// Cancel any scheduled weekly photo reminder. Used by the Settings toggle
    /// when the user flips the opt-in off — we don't wait for the next Today
    /// open to clear the pending request.
    public func cancelWeeklyPhotoReminder() {
        center.removePendingNotificationRequests(
            withIdentifiers: [Identifier.photoWeekly.rawValue]
        )
    }

    // MARK: - Cooldown helpers (Tech §9)

    /// Enforces the 22:00–07:00 quiet window by clamping hour. Acceptable
    /// degradation: a 22:00 schedule slides to 07:00 next morning.
    private func adjustedForQuietHours(_ components: DateComponents) -> DateComponents {
        var adjusted = components
        let hour = components.hour ?? 9
        if hour >= 22 || hour < 7 {
            adjusted.hour = 9
            adjusted.minute = 0
        }
        return adjusted
    }

    /// Applies the 4-hour-after-session cooldown by sliding the trigger date
    /// past `lastSessionEndedAt + 4h` if needed.
    private func and4HourCooldown(components: DateComponents) -> DateComponents {
        guard let lastEnd = Defaults[.lastSessionEndedAt] else { return components }

        let calendar = Calendar.current
        let earliestAllowed = lastEnd.addingTimeInterval(4 * 60 * 60)
        var probe = DateComponents()
        probe.weekday = components.weekday
        probe.hour = components.hour
        probe.minute = components.minute

        let next = calendar.nextDate(after: .now, matching: probe, matchingPolicy: .nextTime) ?? .now
        if next < earliestAllowed {
            var bumped = components
            let bumpedDate = calendar.date(byAdding: .day, value: 1, to: next) ?? earliestAllowed
            let pieces = calendar.dateComponents([.weekday, .hour, .minute], from: bumpedDate)
            bumped.weekday = pieces.weekday
            bumped.hour = pieces.hour
            bumped.minute = pieces.minute
            return bumped
        }
        return components
    }

    // MARK: - Session bookkeeping

    /// Called from `scenePhase == .background`. Drives the 4-hour suppression
    /// (Tech §9).
    public func markSessionEnded() {
        Defaults[.lastSessionEndedAt] = .now
    }
}

//
//  UserDataDeletion.swift
//  Petalo — Core / Persistence
//
//  F-DELETE — wipe all local user data and return the app to a fresh-install
//  posture. Used by Settings → Delete my data (ship) and debug tooling.
//
//  Subscription is NOT cancelled here — callers must say so in the UI.
//

import Foundation
import SwiftData
import Defaults
import UserNotifications

extension Notification.Name {
    /// Posted after a full local wipe. AppRouter listens and routes back
    /// through splash → onboarding (with `hasCompletedOnboarding` false).
    static let petaloResetToOnboarding = Notification.Name("petalo.userData.resetToOnboarding")
}

@MainActor
enum UserDataDeletion {

    /// Deletes every persisted model row, clears user Defaults, and cancels
    /// scheduled local notifications. Does not touch StoreKit / RevenueCat state.
    static func wipeAllLocalData(in context: ModelContext) throws {
        try deleteAll(UserProfile.self, in: context)
        try deleteAll(PhotoAsset.self, in: context)
        try deleteAll(ShedLog.self, in: context)
        try deleteAll(Milestone.self, in: context)
        try deleteAll(PaywallSession.self, in: context)
        try context.save()

        resetUserDefaults()
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    /// Dismiss any presented sheet, then route the app back through splash.
    static func finishAndRestart(dismiss: (() -> Void)? = nil) {
        dismiss?()
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .petaloResetToOnboarding, object: nil)
        }
    }

    private static func deleteAll<T: PersistentModel>(_ type: T.Type, in context: ModelContext) throws {
        let descriptor = FetchDescriptor<T>()
        let rows = try context.fetch(descriptor)
        for row in rows {
            context.delete(row)
        }
    }

    private static func resetUserDefaults() {
        Defaults[.hasCompletedOnboarding] = false
        Defaults[.timelineExampleDismissed] = false
        Defaults[.iCloudSyncPromptShown] = false
        Defaults[.iCloudSyncEnabled] = false
        Defaults[.coldLaunchCount] = 0
        Defaults[.photoReminderEnabled] = false
        Defaults[.photoReminderPromptShown] = false
        Defaults[.photoReminderWeekday] = 1
        Defaults[.photoReminderHour] = 9
        Defaults[.exclusiveOfferExpiresAt] = nil
        Defaults[.exclusiveOfferShown] = false
        Defaults[.calmModeEnabled] = false
        Defaults[.debugDayOffsetDays] = 0
        Defaults[.lastSessionEndedAt] = nil
    }
}

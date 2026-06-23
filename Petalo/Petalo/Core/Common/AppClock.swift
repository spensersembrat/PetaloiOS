//
//  AppClock.swift
//  Petalo — Core / Common
//
//  Single source of truth for "now" anywhere in the app that's
//  meaningful for the user's recovery clock: Today's date eyebrow,
//  the shed-log's `startOfDay`, the recovery curve's currentWeek,
//  milestone unlock windows, weekly photo cadence, etc.
//
//  Why a layer instead of `Date.now`
//  ---------------------------------
//  Debug builds expose a `DebugTimeTravelView` that advances the user
//  N days forward without actually waiting wall-clock time. Previously
//  this was done by mutating `UserProfile.signupDate` backwards — which
//  worked for the curve calculator but left every "today's row" lookup
//  ( `startOfDay(.now)` ) anchored to the *real* device today. As a
//  result, advancing "+1 day" in admin advanced the recovery week but
//  left the daily log picker stuck on yesterday's already-logged row.
//
//  `AppClock.now` solves that: every call site that reads "now" goes
//  through this enum, and in DEBUG the value picks up
//  `Defaults[.debugDayOffsetDays]` so the entire app shifts in lockstep.
//  In release, the offset is hard-zero — there's no codepath that
//  diverges from `Date.now` for a real user.
//
//  Add new call sites freely. Anywhere you'd type `.now` for product
//  meaning (NOT for instrumentation timestamps like analytics or
//  `Date()` IDs), use `AppClock.now`.
//

import Foundation
import Defaults

public enum AppClock {

    /// Product-meaningful "now". DEBUG builds layer in the
    /// `debugDayOffsetDays` offset so DebugTimeTravelView's shift
    /// buttons actually move the picker, the curve, and the chart
    /// together. Release: always equal to `Date.now`.
    public static var now: Date {
        #if DEBUG
        let offset = Defaults[.debugDayOffsetDays]
        guard offset != 0 else { return Date.now }
        return Date.now.addingTimeInterval(TimeInterval(offset) * 86_400)
        #else
        return Date.now
        #endif
    }

    /// Convenience: start-of-day for the virtual now. Used everywhere
    /// we key data by "today's row" (ShedLog lookups, milestone
    /// windowing, week-of-recovery math).
    public static var startOfToday: Date {
        Calendar.current.startOfDay(for: now)
    }
}

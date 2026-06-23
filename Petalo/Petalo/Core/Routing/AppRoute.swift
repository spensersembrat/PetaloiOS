//
//  AppRoute.swift
//  Petalo — Core / Routing
//
//  AppRouter drives top-level routing from the splash screen per
//  docs/FLOWS_AND_SCREENS.md §3 and Tech §7.4:
//
//     splash ─┬─ !hasCompletedOnboarding              → .onboarding
//             ├─ hasCompletedOnboarding && !entitled → .softKillPaywall
//             └─ entitled                              → .mainTabs
//
//  We expose this as a single enum so the router stays declarative.
//

import Foundation

public enum AppRoute: Equatable {
    case splash
    case onboarding
    /// Initial post-onboarding paywall (S-PAY-01). Driven by Superwall.
    case primaryPaywall
    /// One-shot Prayer-Lock-style discount fallback. Shown exactly once
    /// per install, if the user dismisses `.primaryPaywall` and the offer
    /// has not yet been presented (`Defaults[.exclusiveOfferShown]` gate).
    /// Routes back to `.primaryPaywall` on accept (placeholder for a
    /// future Superwall discounted variant) or to `.softKillPaywall`
    /// on dismiss.
    case exclusiveOffer
    /// Re-entry paywall on every cold launch after a lapsed sub (S-PAY-04).
    case softKillPaywall
    /// One-shot celebratory welcome shown immediately after a successful
    /// subscription, before dropping into the core app. NOT shown to
    /// already-entitled users on cold launch — only post-purchase.
    case subscriptionWelcome
    case mainTabs
}

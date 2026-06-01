//
//  TabNavigator.swift
//  Petalo — App
//
//  Cross-tab navigation router. Lives as a single `@Observable` injected
//  into the SwiftUI environment by `TabRoot`. Anyone in any tab can
//  switch the selected tab without owning a binding to TabRoot's state.
//
//  Why this exists (May 2026)
//  --------------------------
//  Cross-tab nav used to be punted: TodayView's `handleOpenTimeline`
//  could only emit an analytics event because we had no shared tab
//  selection. This module is the canonical place that need lives now.
//
//  Why @Observable instead of @State + closures
//  --------------------------------------------
//  Two reasons:
//   • A closure-per-destination (`onOpenTimeline`, `onOpenLearn`, …) is
//     N closures on every tab root — adds noise, doesn't scale. One
//     @Observable scales to every new destination by one method.
//   • Deep links (e.g., universal links, "Open in Petalo" from a push
//     notification) need to set the tab from outside the view tree.
//     An environment-injected @Observable lets the AppRouter call
//     `tabNavigator.go(to: .timeline)` from anywhere — no view-graph
//     plumbing required.
//
//  Single source of truth
//  ----------------------
//  TabRoot binds its `TabView` selection to `tabNavigator.selectedTab`
//  with `@Bindable`. Mutating the property programmatically anywhere
//  causes the TabView to switch tabs immediately and broadcasts to
//  every other consumer of the environment.
//

import SwiftUI

@Observable
final class TabNavigator {

    /// Currently active tab. Bound to `TabRoot`'s `TabView(selection:)`,
    /// so mutating this triggers an actual tab switch.
    var selectedTab: TabRoot.Tab

    init(initial: TabRoot.Tab = .today) {
        self.selectedTab = initial
    }

    // MARK: - Semantic navigators
    //
    // Prefer these over mutating `selectedTab` directly at call sites
    // so the intent is grep-able. Adding a new destination (e.g.,
    // `openSettings` if Settings becomes a tab) is one method here.

    /// Jump to the Today tab.
    func openToday() { go(to: .today) }

    /// Jump to the Timeline tab — typically used to bring the user to
    /// the recommendation card / chart / photo grid from another tab.
    func openTimeline() { go(to: .timeline) }

    /// Jump to the Learn tab.
    func openLearn() { go(to: .learn) }

    /// Generic switch. AppRouter and deep-link handlers can route by
    /// tag without knowing about each individual method.
    func go(to tab: TabRoot.Tab) {
        selectedTab = tab
    }
}

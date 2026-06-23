//
//  PetaloApp.swift
//  Petalo — App
//
//  Source of truth: docs/TECHNICAL_ARCHITECTURE.md §2.
//
//  App entry. Boots third-party SDKs in `init` (RevenueCat, Superwall, Sentry,
//  TelemetryDeck), installs the SwiftData container, and renders the AppRouter.
//

import SwiftUI
import SwiftData
import Defaults

@main
struct PetaloApp: App {

    @Environment(\.scenePhase) private var scenePhase

    init() {
        // SDK bring-up. Each .configure() is a silent no-op if its key is the
        // PLACEHOLDER value injected by Debug.xcconfig (Checklist P1-7).
        //
        // Paywall stack is RevenueCat-only: RevenueCat owns entitlement
        // state AND presents the paywall via RevenueCatUI (see
        // RCPaywallScreen). Superwall is intentionally NOT configured —
        // the dependency stays in the project but is dormant. To
        // re-enable Superwall later, restore `PaywallService.shared.configure()`.
        Task { @MainActor in
            SubscriptionService.shared.configure()
            AnalyticsService.shared.configure()
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .modelContainer(PersistenceController.shared.container)
        }
        .onChange(of: scenePhase) { _, newPhase in
            // Tech §9 — push 4-hour cooldown window starts from session end.
            if newPhase == .background {
                Task { @MainActor in
                    NotificationScheduler.shared.markSessionEnded()
                }
            }
        }
    }
}

/// Thin wrapper so we can subscribe to entitlement updates and propagate them
/// into the environment. Lives here (not in AppRouter) so that AppRouter
/// stays a pure route reducer.
private struct RootView: View {
    @StateObject private var subscriptionService = SubscriptionService.shared

    var body: some View {
        AppRouter()
            .environment(\.hasActiveEntitlement, subscriptionService.hasActiveEntitlement)
            // Hard-locked to light mode (founder decision — overrides Brand
            // §4.4's "honor system" default). The Quiet palette was designed
            // against cream/light surfaces; dark-mode tokens haven't been
            // tuned. Revisit when we ship a proper dark variant.
            .preferredColorScheme(.light)
    }
}

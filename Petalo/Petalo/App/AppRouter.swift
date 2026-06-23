//
//  AppRouter.swift
//  Petalo — App
//
//  Source of truth: docs/FLOWS_AND_SCREENS.md §3 (F-LAUNCH) + Tech §7.4.
//
//  Top-level reducer for the splash → onboarding | paywall | tabs decision.
//  Holds the splash for ≤ 800ms (Brand §13) then routes. Cold-launch counter
//  ticks once here for the iCloud sync prompt on launch 2 (Tech §16.5).
//

import SwiftUI
import SwiftData
import Defaults

struct AppRouter: View {

    @Environment(\.hasActiveEntitlement) private var hasActiveEntitlement
    @Environment(\.modelContext) private var modelContext
    @State private var route: AppRoute = .splash

    var body: some View {
        ZStack {
            switch route {
            case .splash:
                SplashView()
                    .task {
                        await bootRoute()
                    }
            case .onboarding:
                OnboardingFlow(onComplete: { transition(to: .primaryPaywall) })
            case .primaryPaywall:
                // Primary post-onboarding placement. Custom branded
                // paywall (styled like onboarding) — RevenueCat drives
                // the prices + processes the purchase via
                // SubscriptionService; the design lives here in SwiftUI.
                PaywallView(
                    position: .postFirstPhoto,
                    onTrialStarted: { transition(to: .subscriptionWelcome) },
                    onDismissed: { handlePrimaryPaywallDismiss() }
                )
            case .exclusiveOffer:
                ExclusiveOfferScreen(
                    // The screen purchases the discounted annual package
                    // directly via RevenueCat (the `discount` offering),
                    // so onAccept means "entitled now → celebrate, then app".
                    onAccept: { transition(to: .subscriptionWelcome) },
                    onDismiss: { transition(to: .softKillPaywall) }
                )
            case .softKillPaywall:
                SoftKillView(
                    onResumePaywall: { transition(to: .primaryPaywall) }
                )
            case .subscriptionWelcome:
                SubscriptionWelcomeScreen(
                    onContinue: { transition(to: .mainTabs) }
                )
            case .mainTabs:
                TabRoot()
            }
        }
        .animation(.easeInOut(duration: PetaloMotion.standardDuration), value: route)
        .background(PetaloColors.Quiet.background.ignoresSafeArea())
        // After Settings → Delete my data (or debug restart), splash re-runs
        // bootRoute with `hasCompletedOnboarding == false`.
        .onReceive(NotificationCenter.default.publisher(for: .petaloResetToOnboarding)) { _ in
            transition(to: .splash)
        }
    }

    // MARK: - Routing

    /// Decides where to send the user from the splash screen, per Flows §3
    /// and Tech §7.4. Holds the splash to its 800ms ceiling.
    @MainActor
    private func bootRoute() async {
        Defaults[.coldLaunchCount] += 1
        // Always wait at least 0.6s so the petal mark has time to settle
        // (Brand §9.2 — 600ms wordmark fade-in, 200ms hold).
        try? await Task.sleep(for: .seconds(0.8))

        #if DEBUG
        if Self.shouldSkipToTabs {
            seedDebugProfileIfNeeded()
            Defaults[.hasCompletedOnboarding] = true
            AnalyticsService.shared.track(.appLaunch(routedTo: "today_debug"))
            transition(to: .mainTabs)
            return
        }
        // Even without the skip arg, if founder-supplied screenshot photos
        // are bundled, seed them so the Timeline is populated for App Store
        // screenshots on the normal route (e.g. an entitled user landing on
        // Today). No-op in builds with no bundled `tl-` photos.
        DebugSeeder.seedScreenshotPhotosIfPresent(in: modelContext)
        #endif

        await SubscriptionService.shared.refreshEntitlement()

        // Read entitlement state directly from the service, NOT from the
        // `@Environment(\.hasActiveEntitlement)` copy: the environment value
        // is captured when this view first rendered (false), and the `.task`
        // closure keeps that stale value across the `await` above. After
        // refreshEntitlement() the service is the source of truth that's
        // actually current — using the environment here routes a paid user
        // to the paywall on every cold launch.
        let isEntitled = SubscriptionService.shared.hasActiveEntitlement

        let target: AppRoute
        if !Defaults[.hasCompletedOnboarding] {
            target = .onboarding
            AnalyticsService.shared.track(.appLaunch(routedTo: "onboarding"))
        } else if !isEntitled {
            target = .softKillPaywall
            AnalyticsService.shared.track(.appLaunch(routedTo: "softkill"))
        } else {
            target = .mainTabs
            AnalyticsService.shared.track(.appLaunch(routedTo: "today"))
        }
        transition(to: target)
    }

    // MARK: - DEBUG-only skip-to-tabs (Tech §15 — engineering ergonomics)
    //
    // Skip splash → onboarding → paywall and land directly on TabRoot with a
    // pre-seeded UserProfile. Triggered by either a launch argument
    // (`-PetaloSkipToTabs`) or an environment variable
    // (`PETALO_SKIP_TO_TABS=1`). Stripped from RELEASE.

    #if DEBUG
    private static var shouldSkipToTabs: Bool {
        if CommandLine.arguments.contains("-PetaloSkipToTabs") { return true }
        if ProcessInfo.processInfo.environment["PETALO_SKIP_TO_TABS"] == "1" { return true }
        return false
    }

    @MainActor
    private func seedDebugProfileIfNeeded() {
        let descriptor = FetchDescriptor<UserProfile>()
        let profile: UserProfile
        if let existing = try? modelContext.fetch(descriptor), let first = existing.first {
            profile = first
        } else {
            let signup = Calendar.current.date(byAdding: .weekOfYear, value: -10, to: .now) ?? .now
            profile = UserProfile(
                firstName: "Spenser",
                signupDate: signup,
                weeksPostpartumAtSignup: 6,
                factors: [.breastfeeding, .troubleSleeping],
                hairTexture: .wavy,
                hairDensity: .medium,
                baselineShedScore: 3
            )
            modelContext.insert(profile)
            try? modelContext.save()
        }
        // Always (idempotently) seed photos + shed logs so Timeline has
        // something to render against in the debug skip flow.
        DebugSeeder.seed(in: modelContext, profile: profile)
    }
    #endif

    private func transition(to newRoute: AppRoute) {
        // Tech §8.1 — every top-level route change drops a breadcrumb so
        // any subsequent Sentry crash report shows the navigation trail
        // (PII-safe by design; route names are static strings).
        AnalyticsService.shared.breadcrumb("Route: \(newRoute)", category: "routing")
        withAnimation(PetaloMotion.standard) {
            route = newRoute
        }
    }

    /// Decides what happens when the user dismisses the primary paywall
    /// without converting. First dismiss → show `ExclusiveOfferScreen`.
    /// Subsequent dismisses → go straight to `softKillPaywall` (the
    /// existing recurring re-paywall).
    private func handlePrimaryPaywallDismiss() {
        if Defaults[.exclusiveOfferShown] {
            transition(to: .softKillPaywall)
        } else {
            transition(to: .exclusiveOffer)
        }
    }
}

#Preview("Splash → Onboarding") {
    AppRouter()
        .modelContainer(PersistenceController.makeInMemoryContainer())
}

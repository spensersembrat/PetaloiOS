//
//  PaywallService.swift
//  Petalo — Core / Subscription
//
//  Source of truth: docs/TECHNICAL_ARCHITECTURE.md §7.1 + §7.3.
//
//  Superwall presents the paywall (UI, A/B variants, copy/image swaps without
//  an App Store release). RevenueCat owns entitlement state. The two SDKs
//  interoperate through the **PurchaseController bridge** below — every
//  StoreKit transaction Superwall initiates is actually executed by
//  RevenueCat, so `SubscriptionService.hasActiveEntitlement` stays the
//  single source of truth (Tech §7.4).
//
//  Lifecycle:
//   1. App boots → `PaywallService.shared.configure()` runs.
//      Superwall is started with the RevenueCat-backed PurchaseController.
//      If `SuperwallAPIKey` is the PLACEHOLDER, configure() is a no-op.
//   2. A presentation site (AppRouter for `.primaryPaywall`,
//      `PhotoCaptureCoordinator` for post-first-photo, etc.) calls
//      `PaywallService.shared.present(.postFirstPhoto, fallback: …)`.
//      - Configured: Superwall picks a remote-config variant and presents it.
//      - Unconfigured: the `fallback` closure runs (we render the local
//        `PaywallView` instead so the flow still works in development).
//   3. Outcome — `.purchased`, `.dismissed`, `.notPresented`, `.error` —
//      is reported via the completion handler. Callers don't see Superwall
//      types directly; they switch on `PaywallOutcome`.
//
//  KEYS REQUIRED — `SuperwallAPIKey` in Info.plist (injected from .xcconfig).
//

import Foundation
import SuperwallKit
import RevenueCat
import os

// Module-qualified typealiases keep the call sites readable when we need to
// disambiguate Superwall's `PaywallResult`/`StoreProduct` from RevenueCat's.
private typealias SWStoreProduct = SuperwallKit.StoreProduct
private typealias RCStoreProduct = RevenueCat.StoreProduct
private typealias SWPaywallResult = SuperwallKit.PaywallResult

// MARK: - Public surface

@MainActor
public final class PaywallService {

    public static let shared = PaywallService()

    /// Tech §7.3 placement names. Adding a new placement here is the
    /// only place we register the canonical identifier — every callsite
    /// (AppRouter, PhotoCaptureCoordinator, Settings/resubscribe) uses
    /// the enum so a typo can't reach the Superwall dashboard.
    public enum Placement: String {
        case postFirstPhoto    = "paywall_post_first_photo"
        case postQuiz          = "paywall_post_quiz"
        case softKillRelaunch  = "paywall_softkill_relaunch"
        case resubscribe       = "paywall_resubscribe"
    }

    /// What happened after `present(...)` returned. Callers route the
    /// app forward by switching on this — never on raw Superwall state.
    ///
    /// Named `PaywallOutcome` (not `PaywallResult`) so it doesn't clash
    /// with `SuperwallKit.PaywallResult`, which we map into this.
    public enum PaywallOutcome: Equatable {
        /// User completed a purchase (or restored an active entitlement)
        /// during the placement. `SubscriptionService.hasActiveEntitlement`
        /// is already true by the time this fires.
        case purchased
        /// User saw the paywall and explicitly dismissed it.
        case dismissed
        /// Placement evaluated but Superwall chose not to present
        /// (audience filter, frequency cap, already entitled, etc.).
        /// Callers should treat this as "user is past the gate"
        /// rather than re-prompting.
        case notPresented
        /// Superwall errored while presenting. Caller can fall back
        /// to the local paywall or surface a calm retry — every error
        /// is also `AnalyticsService.shared.capture(error:)`'d.
        case error
    }

    public private(set) var configured: Bool = false
    private let logger = Logger(subsystem: "app.petalo", category: "paywall")

    private init() {}

    // MARK: - Configuration

    public func configure() {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "SuperwallAPIKey") as? String,
              !key.isEmpty,
              key != "PLACEHOLDER"
        else {
            logger.notice("PaywallService: skipping configure() — no Superwall key. Local fallback paywall will be used.")
            return
        }

        // Key format guard. Superwall's iOS SDK expects the **public**
        // API key (prefix `pk_`). The `sk_` key is the server/secret
        // key — pasting that here causes Superwall to silently reject
        // every register() call and the remote paywall never appears,
        // which is exactly the failure mode that wasted hours during
        // initial bring-up. Fail loud here so the wrong key is caught
        // at boot instead of at first placement.
        switch key.prefix(3) {
        case "pk_":
            break // expected — public iOS key
        case "sk_":
            let msg = "PaywallService: SuperwallAPIKey looks like a SECRET key (sk_…). Use the public iOS key (pk_…) from Superwall dashboard → Settings → Keys. Skipping configure() so the local fallback paywall is used instead."
            logger.error("\(msg, privacy: .public)")
            AnalyticsService.shared.capture(
                error: NSError(
                    domain: "app.petalo.paywall",
                    code: -10,
                    userInfo: [NSLocalizedDescriptionKey: msg]
                )
            )
            return
        default:
            logger.notice("PaywallService: SuperwallAPIKey has an unexpected prefix (\(String(key.prefix(3)), privacy: .public)…). Proceeding, but verify it's the iOS public key.")
        }

        // Tech §7.1 — Superwall + RevenueCat documented integration.
        // We hand Superwall a PurchaseController so every StoreKit
        // transaction goes through RevenueCat (NOT Superwall's own
        // StoreKit path). This keeps `SubscriptionService` the single
        // source of truth for entitlement.
        let controller = RevenueCatPurchaseController()
        Superwall.configure(apiKey: key, purchaseController: controller)
        configured = true
        logger.notice("PaywallService: configured with RevenueCat purchase controller.")

        // Push whatever entitlement state we already know to Superwall
        // so audience-filtered paywalls can gate correctly on first
        // launch (Tech §7.4 — single source of truth).
        syncSubscriptionStatus(active: SubscriptionService.shared.hasActiveEntitlement)
    }

    /// Mirror `SubscriptionService.hasActiveEntitlement` into Superwall's
    /// `subscriptionStatus`. PurchaseController docs require this so
    /// Superwall can correctly skip paywalls for already-entitled users.
    /// Safe to call before `configure()`; it no-ops.
    public func syncSubscriptionStatus(active: Bool) {
        guard configured else { return }
        let entitlement = Entitlement(id: SubscriptionService.entitlementID)
        Superwall.shared.subscriptionStatus = active ? .active([entitlement]) : .inactive
    }

    // MARK: - Present

    /// Fire a placement. If Superwall is configured, it decides whether
    /// to present a remote-config paywall variant; the `completion`
    /// reports the outcome via `PaywallOutcome`. If Superwall is *not*
    /// configured (placeholder key in dev / TestFlight), the `fallback`
    /// closure runs synchronously and the placement is treated as
    /// `.notPresented` so the host flow can still progress.
    ///
    /// - Parameters:
    ///   - placement: The Tech §7.3 placement to register.
    ///   - params:    Optional analytics-shaped key/values forwarded to
    ///                Superwall's dashboard for A/B segmentation.
    ///   - fallback:  Closure invoked when Superwall isn't configured.
    ///                Use this to present the local `PaywallView`.
    ///   - completion: Called on the main thread with the outcome.
    public func present(
        _ placement: Placement,
        params: [String: Any]? = nil,
        fallback: (() -> Void)? = nil,
        completion: ((PaywallOutcome) -> Void)? = nil
    ) {
        guard configured else {
            logger.notice("PaywallService: \(placement.rawValue, privacy: .public) — not configured, falling back.")
            fallback?()
            completion?(.notPresented)
            return
        }

        // Track that we asked Superwall to evaluate the placement so we
        // can correlate with paywall_viewed analytics downstream.
        AnalyticsService.shared.breadcrumb(
            "Paywall placement: \(placement.rawValue)",
            category: "paywall"
        )

        // Closure-shared latches so we can collapse Superwall's
        // multi-step lifecycle (present → dismiss + result) into a
        // single `PaywallOutcome` for our callers.
        //
        // `didPresent` tracks whether the paywall was ever rendered
        // (needed to distinguish "user closed the X" from "audience
        // filter skipped us"). `resolved` makes sure `completion`
        // fires exactly once across the multiple Superwall callbacks
        // that can all surface the same outcome — most notably,
        // `feature` AND `onDismiss(.purchased)` both fire on a
        // successful purchase, and `feature` fires alone when the
        // user is already entitled.
        let didPresent = MutableLatch(false)
        let resolved   = MutableLatch(false)

        let handler = PaywallPresentationHandler()
        handler.onPresent { _ in
            didPresent.value = true
        }
        handler.onDismiss { _, result in
            // Only the dismiss-without-purchase path resolves here.
            // The purchase path is handled by the `feature` closure
            // below, which is Superwall's canonical "user is entitled
            // now" signal (it also fires immediately when the user
            // was already entitled before we registered the placement
            // — onDismiss never fires in that case, so we'd otherwise
            // leak the completion).
            guard case .declined = result else { return }
            guard !resolved.value else { return }
            resolved.value = true
            completion?(didPresent.value ? .dismissed : .notPresented)
        }
        handler.onError { error in
            AnalyticsService.shared.capture(error: error)
            self.logger.error("PaywallService: \(placement.rawValue, privacy: .public) error — \(error.localizedDescription, privacy: .public)")
            guard !resolved.value else { return }
            resolved.value = true
            completion?(.error)
        }
        handler.onSkip { _ in
            // Audience filter / frequency cap / already entitled —
            // not a dismiss, not a present. Caller should let the
            // host flow continue without re-prompting.
            guard !resolved.value else { return }
            resolved.value = true
            completion?(.notPresented)
        }

        Superwall.shared.register(
            placement: placement.rawValue,
            params: params,
            handler: handler
        ) {
            // Superwall's `feature` closure is the canonical
            // "user is entitled now" signal. It fires in two cases
            // (per Superwall docs):
            //   1. User just completed a purchase or restore in
            //      the presented paywall, OR
            //   2. User was already entitled before we registered
            //      the placement (no paywall was ever shown).
            // Both cases route the app forward identically — the
            // gate is open. Without this, the already-entitled
            // case would leave the user staring at our local
            // fallback PaywallView with no way to advance.
            guard !resolved.value else { return }
            resolved.value = true
            completion?(.purchased)
        }
    }
}

// MARK: - MutableLatch

/// Tiny reference-typed mailbox so escaping closures inside
/// `present(...)` can write back to the same slot. Lives inside
/// `PaywallService` because it's only useful for the lifecycle bridge.
private final class MutableLatch<T> {
    var value: T
    init(_ value: T) { self.value = value }
}

// MARK: - RevenueCat ↔ Superwall purchase bridge

/// Routes Superwall's purchase + restore intents through RevenueCat
/// so `SubscriptionService` stays the single entitlement authority.
/// Documented integration pattern — see
/// https://docs.superwall.com/docs/using-revenuecat
///
/// Why this isn't inside `SubscriptionService`: it's a bridge object
/// owned by Superwall (held strongly by the SDK after `configure(...)`),
/// not by us. Keeping it isolated here means SubscriptionService can
/// stay focused on entitlement reads + restores without knowing about
/// Superwall types.
@MainActor
private final class RevenueCatPurchaseController: PurchaseController {

    private let logger = Logger(subsystem: "app.petalo", category: "paywall")

    /// Superwall hands us its own `StoreProduct` (a wrapper around
    /// SK1Product or SK2Product). RevenueCat exposes initialisers for
    /// both, so we unwrap → re-wrap and call `Purchases.shared.purchase`.
    /// Every transaction therefore lands on `SubscriptionService.apply`
    /// via the RevenueCat delegate.
    func purchase(product: SWStoreProduct) async -> PurchaseResult {
        let rcProduct: RCStoreProduct
        if #available(iOS 15.0, *), let sk2 = product.sk2Product {
            rcProduct = RCStoreProduct(sk2Product: sk2)
        } else if let sk1 = product.sk1Product {
            rcProduct = RCStoreProduct(sk1Product: sk1)
        } else {
            let err = NSError(
                domain: "app.petalo.paywall",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Superwall product missing SK1/SK2 backing."]
            )
            AnalyticsService.shared.capture(error: err)
            return .failed(err)
        }

        do {
            let isEntitled = try await SubscriptionService.shared.purchase(product: rcProduct)
            // Reflect the freshly-mutated entitlement back to Superwall
            // so any subsequent paywall the user opens picks up the
            // new status without an extra refresh cycle.
            PaywallService.shared.syncSubscriptionStatus(active: isEntitled)
            // RevenueCat returns `false` for user-initiated cancel
            // without throwing. Surface that to Superwall as `.cancelled`
            // so it can dismiss the loader without an error toast.
            return isEntitled ? .purchased : .cancelled
        } catch let error as ErrorCode where error == .purchaseCancelledError {
            return .cancelled
        } catch {
            AnalyticsService.shared.capture(error: error)
            logger.error("Purchase failed: \(error.localizedDescription, privacy: .public)")
            return .failed(error)
        }
    }

    /// Restore taps inside Superwall paywalls route here. We delegate
    /// to RevenueCat the same as our own Settings → Subscription →
    /// Restore button — single restore path, no divergence.
    func restorePurchases() async -> RestorationResult {
        do {
            let isEntitled = try await SubscriptionService.shared.restore()
            PaywallService.shared.syncSubscriptionStatus(active: isEntitled)
            return .restored
        } catch {
            AnalyticsService.shared.capture(error: error)
            logger.error("Restore failed: \(error.localizedDescription, privacy: .public)")
            return .failed(error)
        }
    }
}

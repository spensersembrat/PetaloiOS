//
//  ExclusiveOfferScreen.swift
//  Petalo — Features / Paywall (v2 onboarding tail, Prayer-Lock-style)
//
//  Discount-fallback shown when the primary paywall is dismissed without
//  conversion. Persists a 10:00 countdown across launches via
//  `Defaults[.exclusiveOfferExpiresAt]` so the timer survives backgrounding
//  ("let me think about it overnight" still expires the offer).
//
//  This is a PLACEHOLDER. In production the "Get the offer" tap will route
//  back into Superwall with a discounted variant ID. Today it just routes
//  back to `.primaryPaywall` (which renders the same paywall) — Superwall
//  variant selection lands when we wire the discount product in.
//
//  Sequencing
//  ----------
//  AppRouter is the only place that decides when to show this. The route
//  fires `.exclusiveOffer` exactly once per install (gated by
//  `Defaults[.exclusiveOfferShown]`). On dismiss → `.softKillPaywall`
//  (the recurring re-paywall). On accept → `.primaryPaywall` (which will
//  later be the Superwall discounted variant).
//
//  Haptic palette
//  --------------
//   • On appear:       `petalBloom` (warm reveal)
//   • Per countdown tick at urgency thresholds (5:00, 1:00, 0:10): `paywallWarn`
//   • On accept:       `commitmentSeal`
//   • On dismiss:      `petalTapSecondary`
//

import SwiftUI
import Defaults
import RevenueCat

struct ExclusiveOfferScreen: View {

    /// Called once the discounted purchase succeeds (or, in unconfigured
    /// dev builds, when the user taps accept) — proceed into the app.
    let onAccept: () -> Void
    let onDismiss: () -> Void

    @Default(.exclusiveOfferExpiresAt) private var expiresAt
    @State private var now: Date = .now

    /// The `discount` offering (annual promo package) pulled from
    /// RevenueCat, plus the standard annual price for the strikethrough.
    /// All copy + prices below derive from these so nothing is hardcoded.
    @State private var discountOffering: Offering?
    @State private var regularAnnualPriceText: String?
    @State private var regularAnnualPriceValue: Decimal?
    @State private var isPurchasing = false
    @State private var purchaseError: String?

    /// Whether this user can still get the free trial on the discounted
    /// annual. The discount product shares the `Petalo1` subscription group
    /// with the standard annual, and Apple grants the intro offer once per
    /// group per Apple ID — so a user who already started the trial on the
    /// standard plan is ineligible here. Optimistic until the async check
    /// resolves; gating it prevents advertising a trial the sheet won't
    /// honor (Apple 2.1(b)).
    @State private var discountEligibleForTrial = true

    /// 10 minutes is Prayer Lock's empirically-tuned countdown window.
    /// Long enough that the user feels they have time, short enough that
    /// it pressures the decision.
    private static let offerDuration: TimeInterval = 10 * 60

    /// Re-fire tick-warn haptic only once per threshold per mount.
    @State private var firedWarn5min = false
    @State private var firedWarn1min = false
    @State private var firedWarn10s = false

    var body: some View {
        ZStack {
            // Saturated bloom background — louder than the primary
            // paywall so the user reads this as a discrete moment.
            BloomBackground(.midnightWarm)

            VStack(spacing: 0) {
                Spacer(minLength: PetaloSpacing.lg)
                badge
                Spacer(minLength: PetaloSpacing.md)
                headline
                Spacer(minLength: PetaloSpacing.md)
                countdownTimer
                Spacer(minLength: PetaloSpacing.lg)
                priceBlock
                if discountHasTrial, !hasExpired {
                    Spacer(minLength: PetaloSpacing.md)
                    trialNote
                        .padding(.horizontal, PetaloSpacing.screenHorizontal)
                }
                Spacer(minLength: PetaloSpacing.lg)
                ctaStack
                    .padding(.horizontal, PetaloSpacing.screenHorizontal)
                    .padding(.bottom, PetaloSpacing.lg)
            }
        }
        .onAppear {
            anchorExpiryIfNeeded()
            AnalyticsService.shared.track(.exclusiveOfferShown)
            Defaults[.exclusiveOfferShown] = true
            HapticEngine.shared.fire(.petalBloom)
        }
        .task {
            await tickClock()
        }
        .task {
            await loadOfferings()
        }
    }

    // MARK: - Offering load + derived prices

    /// Pull the `discount` offering (annual promo) and the standard annual
    /// price (for the strikethrough). Falls back to baseline copy if either
    /// is missing so the screen always renders something coherent.
    private func loadOfferings() async {
        do {
            discountOffering = try await SubscriptionService.shared.loadOffering("discount")
            if let standardAnnual = try await SubscriptionService.shared.loadOffering()?.annual {
                regularAnnualPriceText = standardAnnual.localizedPriceString
                regularAnnualPriceValue = standardAnnual.storeProduct.price
            }
            // Refine trial copy to this user's actual eligibility.
            if let product = discountPackage?.storeProduct {
                discountEligibleForTrial = await SubscriptionService.shared.isEligibleForIntroOffer(product)
            }
        } catch {
            AnalyticsService.shared.capture(error: error)
        }
    }

    /// The annual package inside the `discount` offering.
    private var discountPackage: Package? { discountOffering?.annual }

    /// Discounted price string (e.g. "$39.99"), live or fallback.
    private var offerPriceText: String {
        discountPackage?.localizedPriceString ?? "$39.99"
    }

    /// Standard annual price string (strikethrough), live or fallback.
    private var regularPriceText: String {
        regularAnnualPriceText ?? "$79.99"
    }

    /// Discounted annual price broken down per month (e.g. "$3.33"),
    /// formatted in the store's locale/currency. Falls back to the discounted
    /// annual ÷ 12 baseline when the offering hasn't loaded yet.
    private var offerPricePerMonthText: String {
        if let product = discountPackage?.storeProduct,
           let perMonth = product.pricePerMonth,
           let formatted = product.priceFormatter?.string(from: perMonth) {
            return formatted
        }
        return "$3.33"
    }

    /// % saved vs the standard annual price, when both prices are known.
    private var savingsPercent: Int? {
        guard let offer = discountPackage?.storeProduct.price,
              let regular = regularAnnualPriceValue, regular > 0 else { return nil }
        let ratio = (1 - (offer / regular)) * 100
        let pct = Int(NSDecimalNumber(decimal: ratio).doubleValue.rounded())
        return pct > 0 ? pct : nil
    }

    /// Whether the discounted annual product carries a free-trial
    /// introductory offer. Driven by the real StoreKit product so the copy
    /// below can never promise a trial the payment sheet won't honor
    /// (Apple 2.1(b)). Before the offering loads we optimistically assume a
    /// trial so the layout reserves space; it self-corrects once loaded.
    private var discountHasTrial: Bool {
        guard let product = discountPackage?.storeProduct else { return true }
        let productHasTrial = product.introductoryDiscount?.paymentMode == .freeTrial
        return productHasTrial && discountEligibleForTrial
    }

    /// Trial length string (e.g. "3-day"), derived from the product's
    /// introductory period when available, falling back to the planned
    /// 3-day trial so copy renders before the offering loads.
    private var trialLengthText: String {
        guard let period = discountPackage?.storeProduct.introductoryDiscount?.subscriptionPeriod else {
            return "3-day"
        }
        let unit: String
        switch period.unit {
        case .day:   unit = "day"
        case .week:  unit = "week"
        case .month: unit = "month"
        case .year:  unit = "year"
        @unknown default: unit = "day"
        }
        return "\(period.value)-\(unit)"
    }

    // MARK: - Anchor the expiry

    /// First time this screen is shown, write the expiry into Defaults
    /// so the countdown survives backgrounding. Subsequent re-mounts
    /// read the stored value (so we don't reset the timer if the user
    /// backgrounds and returns).
    private func anchorExpiryIfNeeded() {
        if expiresAt == nil {
            expiresAt = Date().addingTimeInterval(Self.offerDuration)
        }
    }

    // MARK: - Tick loop

    /// 1-Hz refresh of `now`. Stops when the screen disappears OR the
    /// offer expires. We fire `paywallWarn` haptic at 5:00 / 1:00 / 0:10
    /// to mark urgency without spamming the user every second.
    private func tickClock() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(1))
            await MainActor.run {
                now = Date()
                checkWarnThresholds(remaining: remainingSeconds)
                if remainingSeconds <= 0 {
                    AnalyticsService.shared.track(.exclusiveOfferExpired)
                    // Don't dismiss automatically — show the "expired" state.
                }
            }
        }
    }

    private func checkWarnThresholds(remaining: Int) {
        if !firedWarn5min, remaining <= 300, remaining > 60 {
            firedWarn5min = true
            HapticEngine.shared.fire(.paywallWarn)
        }
        if !firedWarn1min, remaining <= 60, remaining > 10 {
            firedWarn1min = true
            HapticEngine.shared.fire(.paywallWarn)
        }
        if !firedWarn10s, remaining <= 10, remaining > 0 {
            firedWarn10s = true
            HapticEngine.shared.fire(.paywallWarn)
        }
    }

    private var remainingSeconds: Int {
        guard let expiresAt else { return Int(Self.offerDuration) }
        return max(0, Int(expiresAt.timeIntervalSince(now)))
    }

    private var hasExpired: Bool { remainingSeconds <= 0 }

    // MARK: - Badge

    private var badge: some View {
        Text("EXCLUSIVE OFFER")
            .font(.system(.caption, design: .default).weight(.bold))
            .tracking(2.0)
            .foregroundStyle(PetaloColors.Bloom.gold)
            .padding(.horizontal, PetaloSpacing.md)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(PetaloColors.Bloom.gold.opacity(0.12))
            )
            .overlay(
                Capsule().stroke(PetaloColors.Bloom.gold.opacity(0.45), lineWidth: 1)
            )
    }

    // MARK: - Headline

    private var headlineText: String {
        if let pct = savingsPercent {
            return "\(pct)% off your annual plan."
        }
        return "A special price, just for you."
    }

    private var headline: some View {
        VStack(spacing: PetaloSpacing.xs) {
            Text(hasExpired ? "This offer just expired." : headlineText)
                .font(PetaloTypography.Bloom.hero(32))
                .foregroundStyle(BloomMood.midnightWarm.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, PetaloSpacing.md)

            Text(hasExpired
                 ? "Standard pricing still applies. Tap below to continue."
                 : "One time only. We have all your information and your custom plan is ready.")
                .font(.system(.body, design: .default))
                .foregroundStyle(BloomMood.midnightWarm.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, PetaloSpacing.md)
        }
    }

    // MARK: - Countdown

    private var countdownTimer: some View {
        VStack(spacing: 6) {
            Text(timeString)
                .font(.system(size: 56, weight: .heavy, design: .rounded).monospacedDigit())
                .foregroundStyle(hasExpired
                                 ? PetaloColors.Bloom.dustyRose
                                 : PetaloColors.Bloom.gold)
                .contentTransition(.numericText(countsDown: true))
                .animation(.easeInOut(duration: 0.2), value: remainingSeconds)

            Text(hasExpired ? "EXPIRED" : "REMAINING")
                .font(.system(.caption, design: .default).weight(.semibold))
                .tracking(2.0)
                .foregroundStyle(BloomMood.midnightWarm.inkSoft)
        }
    }

    private var timeString: String {
        let total = remainingSeconds
        let m = total / 60
        let s = total % 60
        return String(format: "%d:%02d", m, s)
    }

    // MARK: - Price block

    private var priceBlock: some View {
        HStack(spacing: PetaloSpacing.lg) {
            VStack(alignment: .center, spacing: 4) {
                Text(regularPriceText)
                    .font(.system(.title2, design: .serif).weight(.bold))
                    .foregroundStyle(BloomMood.midnightWarm.inkSoft)
                    .strikethrough(true, color: PetaloColors.Bloom.dustyRose)
                Text("REGULAR / YR")
                    .font(.system(.caption2, design: .default).weight(.semibold))
                    .tracking(1.2)
                    .foregroundStyle(BloomMood.midnightWarm.inkSoft)
            }

            Image(systemName: "arrow.right")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(BloomMood.midnightWarm.inkSoft.opacity(0.6))

            VStack(alignment: .center, spacing: 4) {
                if discountHasTrial {
                    Text("\(trialLengthText.uppercased()) FREE TRIAL")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(0.5)
                        .foregroundStyle(PetaloColors.Bloom.gold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(PetaloColors.Bloom.gold.opacity(0.15)))
                }
                Text(offerPriceText)
                    .font(.system(.largeTitle, design: .serif).weight(.bold))
                    .foregroundStyle(PetaloColors.Bloom.gold)
                Text("FOR YOU / YR")
                    .font(.system(.caption2, design: .default).weight(.semibold))
                    .tracking(1.2)
                    .foregroundStyle(PetaloColors.Bloom.gold)
                Text("\(offerPricePerMonthText)/mo")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(BloomMood.midnightWarm.inkSoft)
            }
        }
        .padding(.vertical, PetaloSpacing.md)
        .padding(.horizontal, PetaloSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(PetaloColors.Bloom.gold.opacity(0.30), lineWidth: 1)
                )
        )
    }

    // MARK: - Trial reassurance

    /// Calm "no charge today" line shown only when the discounted product
    /// actually carries a free trial. Mirrors the primary paywall's
    /// "No payment due today" beat so the two surfaces stay consistent.
    private var trialNote: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(PetaloColors.Bloom.gold)
            Text("No charge today")
                .font(PetaloTypography.Bloom.body(14).weight(.semibold))
                .foregroundStyle(BloomMood.midnightWarm.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PetaloSpacing.sm)
        .background(
            Capsule()
                .fill(Color.white.opacity(0.06))
                .overlay(Capsule().stroke(PetaloColors.Bloom.gold.opacity(0.30), lineWidth: 1))
        )
        .transition(.opacity)
    }

    // MARK: - CTAs

    private var ctaStack: some View {
        VStack(spacing: PetaloSpacing.xs) {
            Button(action: handleAccept) {
                HStack(spacing: 8) {
                    if isPurchasing { ProgressView().tint(.white) }
                    Text(acceptTitle)
                }
            }
            .buttonStyle(.petaloPrimary)
            .disabled(isPurchasing)

            if let purchaseError {
                Text(purchaseError)
                    .font(PetaloTypography.Quiet.footnote)
                    .foregroundStyle(PetaloColors.Bloom.gold)
                    .multilineTextAlignment(.center)
            }

            // Apple Review §3.1.2(a) — auto-renew terms (incl. any free
            // trial) visible without a tap, on every screen that can start
            // a subscription.
            Text(disclosureCopy)
                .font(.system(size: 11))
                .foregroundStyle(BloomMood.midnightWarm.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, PetaloSpacing.xs)
                .padding(.top, 2)

            Button("No thanks") {
                HapticEngine.shared.fire(.petalTapSecondary)
                AnalyticsService.shared.track(.exclusiveOfferDismissed)
                onDismiss()
            }
            .buttonStyle(.petaloSecondary)
            .foregroundStyle(BloomMood.midnightWarm.inkSoft)

            footerLinks
        }
    }

    /// Restore + legal links — §3.1.2(a) requires functional Terms/Privacy
    /// links on subscription-purchase surfaces.
    private var footerLinks: some View {
        HStack(spacing: PetaloSpacing.md) {
            Button("Restore") { Task { await restore() } }
            Button("Privacy") { LegalLinks.open(LegalLinks.privacyPolicy) }
            Button("Terms") { LegalLinks.open(LegalLinks.termsOfService) }
        }
        .font(.system(size: 12))
        .foregroundStyle(BloomMood.midnightWarm.inkSoft)
        .padding(.top, 2)
    }

    private var acceptTitle: String {
        if isPurchasing { return "Starting…" }
        if hasExpired { return "Continue to regular pricing" }
        if discountHasTrial { return "Start free trial" }
        if let pct = savingsPercent { return "Claim \(pct)% off" }
        return "Claim this offer"
    }

    /// Auto-renew disclosure for the discounted annual. Leads with the
    /// trial when present so the marketed trial matches the payment sheet.
    private var disclosureCopy: String {
        let base = "\(offerPriceText)/year. Renews automatically. Cancel anytime."
        if hasExpired {
            return "\(regularPriceText)/year. Renews automatically. Cancel anytime."
        }
        return discountHasTrial ? "\(trialLengthText) free trial, then \(base)" : base
    }

    private func handleAccept() {
        HapticEngine.shared.fire(.commitmentSeal)
        AnalyticsService.shared.track(.exclusiveOfferAccepted)

        // Expired → just continue to the regular paywall flow.
        if hasExpired {
            onAccept()
            return
        }
        Task { await purchaseOffer() }
    }

    /// Purchase the discounted annual package via RevenueCat. On success
    /// (or in unconfigured dev builds) proceed via `onAccept`.
    @MainActor
    private func purchaseOffer() async {
        // Dev / unconfigured: keep the flow walkable.
        guard SubscriptionService.shared.isConfigured else {
            onAccept()
            return
        }
        // Misconfigured `discount` offering: don't grant access — send the
        // user to the recurring soft-kill paywall instead.
        guard let pkg = discountPackage else {
            purchaseError = "This offer isn't available right now."
            onDismiss()
            return
        }

        isPurchasing = true
        purchaseError = nil
        defer { isPurchasing = false }

        do {
            let entitled = try await SubscriptionService.shared.purchase(package: pkg)
            if entitled {
                AnalyticsService.shared.track(.trialStarted(planID: pkg.storeProduct.productIdentifier))
                onAccept()
            }
            // userCancelled → no surface; let them re-tap.
        } catch {
            AnalyticsService.shared.capture(error: error)
            purchaseError = "Purchase didn't go through. Please try again."
        }
    }

    /// Restore an existing entitlement (Apple requires this affordance on
    /// purchase surfaces). On success, proceed via `onAccept`.
    @MainActor
    private func restore() async {
        do {
            let entitled = try await SubscriptionService.shared.restore()
            if entitled {
                onAccept()
            } else {
                purchaseError = "No active subscription found to restore."
            }
        } catch {
            AnalyticsService.shared.capture(error: error)
            purchaseError = "Restore failed. Please try again."
        }
    }
}

#Preview {
    ExclusiveOfferScreen(onAccept: {}, onDismiss: {})
}

//
//  PaywallView.swift
//  Petalo — Features / Paywall (S-PAY-01)
//
//  Source of truth: docs/FLOWS_AND_SCREENS.md §5.4.
//
//  The production paywall. Styled to match the onboarding flow
//  (BloomBackground, Bloom typography, pinned CTA) so the handoff
//  from onboarding → paywall feels like one continuous experience,
//  NOT a jarring jump to a generic store screen.
//
//  Division of labor (RevenueCat-only stack):
//   • This view owns the UI/design.
//   • RevenueCat owns prices (loaded from the `default` offering) and
//     processes the purchase via `SubscriptionService`.
//   • Changing prices/plans in the RevenueCat dashboard flows through
//     here automatically — no app release needed.
//
//  Plans (Tech §7.2): Monthly · Yearly (3-day trial, best value).
//  Yearly is preselected.
//

import SwiftUI
import SwiftData
import RevenueCat

struct PaywallView: View {

    let position: PaywallPosition
    let onTrialStarted: () -> Void
    let onDismissed: () -> Void

    @Environment(\.modelContext) private var modelContext

    /// The current RevenueCat offering (Tech §7.2 — `default` offering).
    /// Nil while loading or when the SDK is unconfigured; the plan rows
    /// fall back to baseline copy + prices so the screen always renders.
    @State private var offering: Offering?

    /// Spinner + re-tap guard while a StoreKit transaction is in flight.
    @State private var isPurchasing = false

    /// Calm inline error when a purchase fails for non-cancel reasons.
    @State private var purchaseError: String?

    /// Which plan the user has selected. Yearly is preselected (best
    /// value framing per Flows §5.4).
    @State private var selectedPlan: Plan = .yearly

    /// Whether this user can still get the yearly free trial. Apple grants
    /// it once per subscription group per Apple ID, so a returning user who
    /// already used it is ineligible — we must not advertise a trial the
    /// payment sheet won't honor (Apple 2.1(b)). Optimistic until the async
    /// eligibility check resolves so the first-run layout reserves the trial
    /// framing.
    @State private var yearlyEligibleForTrial = true

    /// Staggered entrance flags, mirroring the onboarding cadence.
    @State private var heroVisible = false
    @State private var plansVisible = false

    enum Plan: CaseIterable {
        case monthly, yearly
    }

    private let mood: BloomMood = .rose

    var body: some View {
        ZStack {
            BloomBackground(mood)

            VStack(spacing: 0) {
                closeBar
                ScrollView(showsIndicators: false) {
                    VStack(spacing: PetaloSpacing.lg) {
                        hero
                        benefits
                        planStack
                        if selectedPlan == .yearly && hasTrial(.yearly) {
                            noPaymentDueToday
                        }
                        if let purchaseError {
                            Text(purchaseError)
                                .font(PetaloTypography.Quiet.footnote)
                                .foregroundStyle(PetaloColors.Bloom.roseDeep)
                                .multilineTextAlignment(.center)
                                .transition(.opacity)
                        }
                    }
                    .padding(.horizontal, PetaloSpacing.screenHorizontal)
                    .padding(.bottom, 160)
                }
                .mask(scrollFadeMask)
            }
        }
        .environment(\.bloomMood, mood)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ctaWell
        }
        .onAppear {
            let session = PaywallSession(position: position, outcome: .viewed)
            modelContext.insert(session)
            try? modelContext.save()
            AnalyticsService.shared.track(.paywallViewed(position: position, variant: nil))
        }
        .task {
            do {
                offering = try await SubscriptionService.shared.loadOffering()
            } catch {
                AnalyticsService.shared.capture(error: error)
            }
            // Refine trial framing to this user's actual eligibility.
            if let annual = offering?.annual?.storeProduct {
                yearlyEligibleForTrial = await SubscriptionService.shared.isEligibleForIntroOffer(annual)
            }
            // Onboarding-style staggered reveal.
            withAnimation(.easeOut(duration: 0.5)) { heroVisible = true }
            try? await Task.sleep(for: .milliseconds(180))
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) { plansVisible = true }
        }
    }

    // MARK: - Top bar

    private var closeBar: some View {
        HStack {
            #if DEBUG
            if PetaloDebugTools.showsInAppControls {
                // Skip the paywall in dev without a real purchase round-trip.
                Button {
                    AnalyticsService.shared.track(.trialStarted(planID: "debug.skip"))
                    onTrialStarted()
                } label: {
                    Text("Skip (DEBUG)")
                        .font(PetaloTypography.Quiet.footnote.weight(.semibold))
                        .foregroundStyle(mood.inkSoft)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(PetaloColors.Bloom.cream.opacity(0.6)))
                        .overlay(Capsule().stroke(mood.inkSoft.opacity(0.3), lineWidth: 0.5))
                }
                .padding(.leading, PetaloSpacing.sm)
            }
            #endif
            Spacer()
            Button {
                HapticEngine.shared.fire(.petalTapSecondary)
                AnalyticsService.shared.track(.paywallDismissed)
                onDismissed()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(mood.inkSoft)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(PetaloColors.Bloom.cream.opacity(0.55)))
            }
            .accessibilityLabel("Close")
            .padding(.trailing, PetaloSpacing.sm)
        }
        .padding(.top, PetaloSpacing.xs)
    }

    // MARK: - Hero

    private var hero: some View {
        VStack(spacing: PetaloSpacing.md) {
            Text("Watch your hair come back.")
                .font(PetaloTypography.Bloom.hero(32))
                .multilineTextAlignment(.center)
                .foregroundStyle(mood.ink)
                .padding(.horizontal, PetaloSpacing.xs)

            Text("Unlock your full recovery timeline.")
                .font(PetaloTypography.Bloom.body(16))
                .foregroundStyle(mood.inkSoft)
                .multilineTextAlignment(.center)
        }
        .opacity(heroVisible ? 1 : 0)
        .offset(y: heroVisible ? 0 : 10)
        .padding(.top, PetaloSpacing.sm)
    }

    // MARK: - Benefits

    private var benefits: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            benefitRow("A timeline based on your weeks postpartum")
            benefitRow("Side-by-side photos that prove the recovery")
            benefitRow("Honest, evidence-based education — nothing to sell you")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .opacity(heroVisible ? 1 : 0)
    }

    private func benefitRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: PetaloSpacing.sm) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.top, 1)
            Text(text)
                .font(PetaloTypography.Bloom.body(15))
                .foregroundStyle(mood.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Plans

    private var planStack: some View {
        VStack(spacing: PetaloSpacing.sm) {
            ForEach(Array(Plan.allCases.enumerated()), id: \.offset) { idx, plan in
                planRow(plan)
                    .opacity(plansVisible ? 1 : 0)
                    .offset(y: plansVisible ? 0 : 14)
                    .animation(
                        .spring(response: 0.5, dampingFraction: 0.85)
                            .delay(Double(idx) * 0.06),
                        value: plansVisible
                    )
            }
        }
    }

    private func planRow(_ plan: Plan) -> some View {
        let isSelected = selectedPlan == plan
        return Button {
            HapticEngine.shared.fire(.pillSelect)
            withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                selectedPlan = plan
            }
            AnalyticsService.shared.track(.paywallPlanSelected(planID: productID(plan)))
        } label: {
            HStack(spacing: PetaloSpacing.sm) {
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(isSelected ? PetaloColors.Bloom.roseDeep : mood.inkSoft.opacity(0.4))

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(title(plan))
                            .font(PetaloTypography.Bloom.body(17).weight(.semibold))
                            .foregroundStyle(mood.ink)
                        if let badge = badge(plan) {
                            Text(badge)
                                .font(.system(size: 10, weight: .bold))
                                .tracking(0.5)
                                .foregroundStyle(PetaloColors.Bloom.roseDeep)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(PetaloColors.Bloom.roseDeep.opacity(0.12)))
                        }
                    }
                    Text(subtitle(plan))
                        .font(PetaloTypography.Bloom.body(13))
                        .foregroundStyle(mood.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                priceColumn(plan)
            }
            .padding(PetaloSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(PetaloColors.Bloom.cream.opacity(isSelected ? 0.9 : 0.55))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(
                                isSelected ? PetaloColors.Bloom.roseDeep : PetaloColors.Bloom.peach.opacity(0.6),
                                lineWidth: isSelected ? 2 : 1
                            )
                    )
            )
        }
        .buttonStyle(.plain)
    }

    /// Right-side price. The billed amount is always the most clear and
    /// conspicuous element (Apple Review §3.1.2(c)). For yearly that means
    /// the full annual charge leads in bold, and the calculated per-month
    /// figure sits below it in a smaller, subordinate size.
    @ViewBuilder
    private func priceColumn(_ plan: Plan) -> some View {
        switch plan {
        case .monthly:
            HStack(alignment: .firstTextBaseline, spacing: 1) {
                Text(priceText(.monthly))
                    .font(PetaloTypography.Bloom.body(17).weight(.bold))
                    .foregroundStyle(mood.ink)
                Text("/mo")
                    .font(PetaloTypography.Bloom.body(12).weight(.semibold))
                    .foregroundStyle(mood.inkSoft)
            }
        case .yearly:
            VStack(alignment: .trailing, spacing: 1) {
                HStack(alignment: .firstTextBaseline, spacing: 1) {
                    Text(priceText(.yearly))
                        .font(PetaloTypography.Bloom.body(17).weight(.bold))
                        .foregroundStyle(mood.ink)
                    Text("/yr")
                        .font(PetaloTypography.Bloom.body(12).weight(.semibold))
                        .foregroundStyle(mood.inkSoft)
                }
                Text("\(yearlyPricePerMonthText)/mo")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(mood.inkSoft)
            }
        }
    }

    // MARK: - "No payment due today"
    //
    // Sits directly beneath the plan cards (only when the trial-bearing
    // yearly plan is selected) instead of up by the CTA — it reads as a
    // reassurance attached to the choice she just made. Larger + bolder
    // than the old inline version so it carries real conversion weight.
    private var noPaymentDueToday: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
            Text("No payment due today")
                .font(PetaloTypography.Bloom.body(14).weight(.semibold))
                .foregroundStyle(mood.ink)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PetaloSpacing.sm)
        .background(
            Capsule()
                .fill(PetaloColors.Bloom.cream.opacity(0.55))
                .overlay(Capsule().stroke(PetaloColors.Bloom.peach.opacity(0.6), lineWidth: 1))
        )
        .transition(.opacity)
    }

    // MARK: - CTA well (pinned)

    private var ctaWell: some View {
        VStack(spacing: PetaloSpacing.xs) {
            Button {
                Task { await purchaseSelected() }
            } label: {
                HStack(spacing: 8) {
                    if isPurchasing { ProgressView().tint(.white) }
                    Text(ctaTitle)
                }
            }
            .buttonStyle(.petaloPrimary)
            .disabled(isPurchasing)

            Text(disclosureCopy)
                .font(.system(size: 11))
                .foregroundStyle(mood.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, PetaloSpacing.xs)

            footerLinks
        }
        .padding(.horizontal, PetaloSpacing.screenHorizontal)
        .padding(.top, PetaloSpacing.sm)
        .padding(.bottom, PetaloSpacing.md)
    }

    private var footerLinks: some View {
        HStack(spacing: PetaloSpacing.md) {
            Button("Restore") {
                Task { await restore() }
            }
            Button("Privacy") { LegalLinks.open(LegalLinks.privacyPolicy) }
            Button("Terms") { LegalLinks.open(LegalLinks.termsOfService) }
        }
        .font(.system(size: 12))
        .foregroundStyle(mood.inkSoft)
        .padding(.top, 2)
    }

    private var scrollFadeMask: some View {
        GeometryReader { geo in
            let fade: CGFloat = 90
            VStack(spacing: 0) {
                Rectangle().fill(Color.black)
                    .frame(height: max(geo.size.height - fade, 0))
                LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: fade)
            }
        }
    }

    // MARK: - Plan content (RevenueCat-driven with fallbacks)

    private func package(_ plan: Plan) -> Package? {
        guard let offering else { return nil }
        switch plan {
        case .monthly:  return offering.monthly
        case .yearly:   return offering.annual
        }
    }

    private func title(_ plan: Plan) -> String {
        switch plan {
        case .monthly:  return "Monthly"
        case .yearly:   return "Yearly"
        }
    }

    private func badge(_ plan: Plan) -> String? {
        switch plan {
        case .yearly:   return "BEST VALUE"
        case .monthly:  return nil
        }
    }

    private func subtitle(_ plan: Plan) -> String {
        switch plan {
        case .monthly:
            return "Flexible, cancel any time"
        case .yearly:
            // The billed annual total leads in the price column, so the
            // subtitle carries the subordinate trial info only.
            return hasTrial(.yearly)
                ? "3-day free trial included"
                : "Billed annually"
        }
    }

    /// The annual price broken down per month (e.g. "$6.65"), formatted in
    /// the store's locale/currency. Falls back to a fixed per-month string
    /// when the offering hasn't loaded yet (e.g. test key / no products).
    ///
    /// Note: when the real offering loads this reflects the App Store
    /// annual price ÷ 12. To land exactly on $6.65 in production, price the
    /// annual product at $79.80 (otherwise $79.99 rounds to ~$6.66).
    private var yearlyPricePerMonthText: String {
        if let product = package(.yearly)?.storeProduct,
           let perMonth = product.pricePerMonth,
           let formatted = product.priceFormatter?.string(from: perMonth) {
            return formatted
        }
        return "$6.65"
    }

    /// Localized price from RevenueCat, with a baseline fallback that
    /// matches the dashboard so the row never shows a blank or $0.
    private func priceText(_ plan: Plan) -> String {
        if let pkg = package(plan) { return pkg.localizedPriceString }
        switch plan {
        case .monthly:  return "$9.99"
        case .yearly:   return "$79.99"
        }
    }

    private func productID(_ plan: Plan) -> String {
        if let id = package(plan)?.storeProduct.productIdentifier { return id }
        switch plan {
        case .monthly:  return "monthly"
        case .yearly:   return "yearly"
        }
    }

    private func hasTrial(_ plan: Plan) -> Bool {
        // Eligibility only gates the plan that carries the trial (yearly);
        // a user who already used their one trial in the group can't get it
        // again, so we must not advertise it to them (Apple 2.1(b)).
        let eligible = (plan == .yearly) ? yearlyEligibleForTrial : true
        guard let package = package(plan) else {
            // Offering not loaded yet (or SDK unconfigured): optimistic
            // default so the layout reserves the trial framing. Once the
            // real product loads this re-evaluates against the actual offer.
            return plan == .yearly && eligible
        }
        // Product is loaded — trust StoreKit, never the plan. A product with
        // no free-trial introductory offer must NOT advertise a trial, or the
        // marketed trial won't appear on the payment sheet (Apple 2.1(b)).
        let productHasTrial = package.storeProduct.introductoryDiscount?.paymentMode == .freeTrial
        return productHasTrial && eligible
    }

    private var ctaTitle: String {
        if isPurchasing { return "Starting…" }
        switch selectedPlan {
        case .yearly:   return hasTrial(.yearly) ? "Start free trial" : "Continue"
        case .monthly:  return "Subscribe monthly"
        }
    }

    /// Apple Review §3.1.2(a) — auto-renew terms visible without a tap.
    private var disclosureCopy: String {
        switch selectedPlan {
        case .yearly:
            let base = "\(priceText(.yearly))/year. Renews automatically. Cancel any time."
            return hasTrial(.yearly) ? "3-day free trial, then \(base)" : base
        case .monthly:
            return "\(priceText(.monthly))/month. Renews automatically. Cancel any time."
        }
    }

    // MARK: - Actions

    @MainActor
    private func purchaseSelected() async {
        AnalyticsService.shared.track(.paywallCtaTapped)
        HapticEngine.shared.fire(.petalBloom)

        guard SubscriptionService.shared.isConfigured else {
            // Dev path: keep the flow walkable without real keys.
            AnalyticsService.shared.track(.trialStarted(planID: productID(selectedPlan)))
            onTrialStarted()
            return
        }
        guard let pkg = package(selectedPlan) else {
            purchaseError = "We couldn't load that plan. Tap Restore or try again."
            return
        }

        isPurchasing = true
        purchaseError = nil
        defer { isPurchasing = false }

        do {
            let entitled = try await SubscriptionService.shared.purchase(package: pkg)
            if entitled {
                AnalyticsService.shared.track(.trialStarted(planID: pkg.storeProduct.productIdentifier))
                onTrialStarted()
            }
            // userCancelled → no surface, let them re-tap.
        } catch {
            AnalyticsService.shared.capture(error: error)
            purchaseError = "Purchase didn't go through. Please try again."
        }
    }

    @MainActor
    private func restore() async {
        do {
            let entitled = try await SubscriptionService.shared.restore()
            if entitled { onTrialStarted() }
            else { purchaseError = "No active subscription found to restore." }
        } catch {
            AnalyticsService.shared.capture(error: error)
            purchaseError = "Restore failed. Please try again."
        }
    }
}

#Preview {
    PaywallView(position: .postFirstPhoto, onTrialStarted: {}, onDismissed: {})
        .modelContainer(PersistenceController.makeInMemoryContainer())
}

//
//  PlanComparisonSheet.swift
//  Petalo — Features / Paywall (S-PAY-03)
//
//  Medium-detent sheet. Two rows: Annual (preselected, sage check) and Monthly.
//  Founder call — we ship the two plans we actually want users on (Tech §7.2).
//

import SwiftUI
import RevenueCat

struct PlanComparisonSheet: View {

    @State private var selected: Plan = .annual

    /// Live RevenueCat offering so prices always match `PaywallView`.
    /// Nil while loading or when the SDK is unconfigured; rows fall back
    /// to the same baseline prices `PaywallView` uses.
    @State private var offering: Offering?

    let onSelected: (Plan) -> Void

    enum Plan: String, CaseIterable, Identifiable {
        case annual = "petalo.annual.v1"
        case monthly = "petalo.monthly.v1"

        var id: String { rawValue }

        var headline: String {
            switch self {
            case .annual:  return "Annual"
            case .monthly: return "Monthly"
            }
        }

        var sublabel: String {
            switch self {
            case .annual:  return "Best value — covers your full recovery"
            case .monthly: return "Flexibility, month-to-month"
            }
        }
    }

    /// RevenueCat package backing each plan, when the offering has loaded.
    private func package(_ plan: Plan) -> Package? {
        switch plan {
        case .annual:  return offering?.annual
        case .monthly: return offering?.monthly
        }
    }

    /// Localized billed price for a plan, matching `PaywallView`'s
    /// fallbacks so the two surfaces never disagree.
    private func priceText(_ plan: Plan) -> String {
        let localized = package(plan)?.localizedPriceString
        switch plan {
        case .annual:  return "\(localized ?? "$79.99") / year"
        case .monthly: return "\(localized ?? "$9.99") / month"
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(Plan.allCases) { plan in
                    Button {
                        HapticEngine.shared.fire(.petalTapSecondary)
                        selected = plan
                        AnalyticsService.shared.track(.paywallPlanSelected(planID: plan.rawValue))
                    } label: {
                        HStack(alignment: .top, spacing: PetaloSpacing.md) {
                            Image(systemName: selected == plan ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(selected == plan
                                    ? PetaloColors.Quiet.sage
                                    : PetaloColors.Quiet.labelSecondary)
                                .font(.title3)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(plan.headline)
                                    .font(PetaloTypography.Quiet.headline)
                                Text(priceText(plan))
                                    .font(PetaloTypography.Quiet.body)
                                    .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                                Text(plan.sublabel)
                                    .font(PetaloTypography.Quiet.footnote)
                                    .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                            }
                        }
                        .padding(.vertical, PetaloSpacing.xxs)
                    }
                    .buttonStyle(.plain)
                }

                Section {
                    Button {
                        Task { _ = try? await SubscriptionService.shared.restore() }
                    } label: {
                        Text("Restore purchase")
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Plans")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Continue") { onSelected(selected) }
                        .fontWeight(.semibold)
                }
            }
            .onAppear {
                AnalyticsService.shared.track(.paywallPlansViewed)
            }
            .task {
                do {
                    offering = try await SubscriptionService.shared.loadOffering()
                } catch {
                    AnalyticsService.shared.capture(error: error)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    PlanComparisonSheet(onSelected: { _ in })
}

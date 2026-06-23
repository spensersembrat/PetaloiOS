//
//  SubscriptionDetailView.swift
//  Petalo — Features / Settings
//
//  Pushed from Settings → Subscription. Surfaces the plan the user is on
//  and keeps the cancel action a couple of taps deeper than the top-level
//  Settings list (cancellation should be deliberate, not a one-tap slip).
//

import SwiftUI
import StoreKit
import UIKit

struct SubscriptionDetailView: View {

    @ObservedObject private var subscription = SubscriptionService.shared
    @State private var isRestoring = false

    var body: some View {
        List {
            Section {
                LabeledContent("Plan", value: planName)
                if let renewal = subscription.renewalDetail {
                    LabeledContent("Status", value: renewal)
                }
            } header: {
                Text("Your subscription")
            } footer: {
                if subscription.currentPlanName == nil {
                    Text("You don't have an active subscription on this account.")
                }
            }

            Section {
                Button {
                    Task {
                        isRestoring = true
                        _ = try? await subscription.restore()
                        isRestoring = false
                    }
                } label: {
                    HStack {
                        Text("Restore purchases")
                        if isRestoring {
                            Spacer()
                            ProgressView()
                        }
                    }
                }
                .disabled(isRestoring)
            }

            Section {
                Button(role: .destructive) {
                    openManageSubscriptions()
                } label: {
                    Text("Cancel subscription")
                }
            } footer: {
                Text("Opens your Apple subscription settings, where you can cancel or change your plan.")
            }
        }
        .navigationTitle("Subscription")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var planName: String {
        subscription.currentPlanName ?? "Not subscribed"
    }

    /// Opens Apple's system-provided subscription management UI (the same
    /// place as Settings › Apple Account › Subscriptions), falling back to
    /// the App Store account URL if no scene/StoreKit is available.
    @MainActor
    private func openManageSubscriptions() {
        Task {
            let scene = UIApplication.shared.connectedScenes
                .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene
                ?? UIApplication.shared.connectedScenes.first as? UIWindowScene
            if let scene {
                do {
                    try await AppStore.showManageSubscriptions(in: scene)
                    return
                } catch {
                    // Fall through to the URL fallback below.
                }
            }
            if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                await UIApplication.shared.open(url)
            }
        }
    }
}

//
//  SoftKillView.swift
//  Petalo — Features / Paywall (S-PAY-04)
//
//  Flows §5.4. Re-launch destination for unentitled sessions. There is no
//  functional Today / Timeline / Learn access without an active entitlement.
//

import SwiftUI

struct SoftKillView: View {
    let onResumePaywall: () -> Void

    var body: some View {
        ZStack {
            PetaloColors.Bloom.cream.ignoresSafeArea()

            VStack(spacing: PetaloSpacing.lg) {
                Spacer()
                PetalMark(size: 88, rotation: .degrees(-4))

                Text("Your timeline is waiting whenever you're ready.")
                    .font(PetaloTypography.Bloom.hero(28))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(PetaloColors.Bloom.ink)
                    .padding(.horizontal, PetaloSpacing.lg)

                Spacer()

                VStack(spacing: PetaloSpacing.md) {
                    Button {
                        AnalyticsService.shared.track(.softkillRelaunched)
                        onResumePaywall()
                    } label: {
                        Text("Start free trial")
                    }
                    .buttonStyle(.petaloPrimary)

                    Button {
                        Task { _ = try? await SubscriptionService.shared.restore() }
                    } label: {
                        Text("Restore purchase")
                    }
                    .buttonStyle(.petaloSecondary)
                }
                .padding(.horizontal, PetaloSpacing.md)
                .padding(.bottom, PetaloSpacing.xl)
            }
        }
        .onAppear { AnalyticsService.shared.track(.softkillViewed) }
    }
}

#Preview {
    SoftKillView(onResumePaywall: {})
}

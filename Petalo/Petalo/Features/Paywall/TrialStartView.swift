//
//  TrialStartView.swift
//  Petalo — Features / Paywall (S-PAY-02)
//
//  Reassure post-purchase. Set expectations. Currently routed-around by the
//  placeholder paywall — wired in when Superwall is configured (Tech §7.3).
//

import SwiftUI

struct TrialStartView: View {

    let trialEndDate: Date
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            PetaloColors.Bloom.cream.ignoresSafeArea()

            VStack(spacing: PetaloSpacing.lg) {
                Spacer()
                PetalMark(size: 96, rotation: .degrees(6))

                Text("You're in.")
                    .font(PetaloTypography.Bloom.hero(34))
                    .foregroundStyle(PetaloColors.Bloom.ink)

                Text("Your free trial runs until \(trialEndDate.formatted(date: .abbreviated, time: .omitted)). We'll send one gentle reminder the day before — never a surprise charge.")
                    .font(PetaloTypography.Bloom.body(17))
                    .foregroundStyle(PetaloColors.Bloom.inkSoft)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, PetaloSpacing.lg)

                Spacer()

                Button {
                    onContinue()
                } label: {
                    Text("Take me to Today")
                }
                .buttonStyle(.petaloPrimary)
                .padding(.horizontal, PetaloSpacing.md)
                .padding(.bottom, PetaloSpacing.xl)
            }
        }
        .onAppear {
            HapticEngine.shared.fire(.petalBloom)
        }
    }
}

#Preview {
    TrialStartView(trialEndDate: .now.addingTimeInterval(3 * 86400), onContinue: {})
}

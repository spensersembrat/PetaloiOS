//
//  PhotoDoneView.swift
//  Petalo — Features / PhotoCapture (S-PH-05)
//
//  Flows §7.2. Cream + petal mark. "Beautiful. Saved to your iPhone."
//

import SwiftUI

struct PhotoDoneView: View {

    let week: Int
    let onSeeTimeline: () -> Void
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: PetaloSpacing.lg) {
            Spacer()

            PetalMark(size: 96, rotation: .degrees(6))

            VStack(spacing: PetaloSpacing.sm) {
                Text("Beautiful. Saved to your iPhone.")
                    .font(PetaloTypography.Bloom.hero(28))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(PetaloColors.Bloom.ink)
                Text("Your week \(week) photo is on your timeline.")
                    .font(PetaloTypography.Bloom.body(17))
                    .foregroundStyle(PetaloColors.Bloom.inkSoft)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, PetaloSpacing.lg)

            Spacer()

            VStack(spacing: PetaloSpacing.sm) {
                Button {
                    onSeeTimeline()
                } label: {
                    Text("See timeline")
                }
                .buttonStyle(.petaloPrimary)

                Button {
                    onDone()
                } label: {
                    Text("Done")
                }
                .buttonStyle(.petaloSecondary)
            }
            .padding(.horizontal, PetaloSpacing.md)
            .padding(.bottom, PetaloSpacing.xl)
        }
        .background(PetaloColors.Bloom.cream.ignoresSafeArea())
    }
}

#Preview {
    PhotoDoneView(week: 5, onSeeTimeline: {}, onDone: {})
}

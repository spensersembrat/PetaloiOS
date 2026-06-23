//
//  PreviewView.swift
//  Petalo — Features / PhotoCapture (S-PH-03)
//
//  Flows §7.2. Captured image filling most of the screen on a cream-shifted
//  background. Bottom row: "Retake" text · "Use photo" primary button.
//

import SwiftUI

struct PreviewView: View {

    let image: UIImage
    let onUse: () -> Void
    let onRetake: () -> Void

    var body: some View {
        VStack(spacing: PetaloSpacing.lg) {
            Spacer()

            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: PetaloSpacing.cardCorner, style: .continuous))
                .padding(.horizontal, PetaloSpacing.md)

            Spacer()

            HStack {
                Button("Retake") { onRetake() }
                    .buttonStyle(.petaloSecondary)
                    .frame(maxWidth: .infinity)

                Button {
                    onUse()
                } label: {
                    Text("Use photo")
                }
                .buttonStyle(.petaloPrimary)
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, PetaloSpacing.md)
            .padding(.bottom, PetaloSpacing.lg)
        }
        .background(PetaloColors.Bloom.cream.ignoresSafeArea())
    }
}

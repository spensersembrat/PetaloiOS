//
//  PhotoConfirmationScreen.swift
//  Petalo — Features / Onboarding (S-OB-15)
//
//  Local-first anchor (Brand §15) + warm transition to paywall. Rose Bloom
//  mood — same color as the opening Welcome screen, closes the loop.
//

import SwiftUI
import UIKit

struct PhotoConfirmationScreen: View {

    let photo: UIImage?
    let onContinue: () -> Void
    let onBack: () -> Void

    var body: some View {
        InfoScreen(
            mood: .rose,
            title: "Beautiful. **Saved to your iPhone.**",
            body: "Photos stay on your iPhone. **We never see them.**",
            primaryTitle: "Continue",
            primaryAction: onContinue,
            onBack: onBack,
            progress: nil,
            hero: {
                if let photo {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 160, height: 160)
                        .clipShape(RoundedRectangle(cornerRadius: PetaloSpacing.cardCorner, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: PetaloSpacing.cardCorner, style: .continuous)
                                .stroke(Color.white.opacity(0.65), lineWidth: 6)
                        )
                        .shadow(color: .black.opacity(0.18), radius: 24, x: 0, y: 12)
                } else {
                    PetalArrangement(layout: .bouquet, tint: PetaloColors.Bloom.peach, size: 200)
                }
            }
        )
        .onAppear { HapticEngine.shared.fire(.gentleComplete) }
    }
}

#Preview {
    PhotoConfirmationScreen(photo: nil, onContinue: {}, onBack: {})
}

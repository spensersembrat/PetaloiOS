//
//  PhotoIntroScreen.swift
//  Petalo — Features / Onboarding (S-OB-10)
//
//  Earn the permission. Peach Bloom mood — warm, hopeful, low-friction.
//

import SwiftUI

struct PhotoIntroScreen: View {

    let onTakePhoto: () -> Void
    let onSkip: () -> Void
    let onBack: () -> Void

    var body: some View {
        InfoScreen(
            mood: .peach,
            title: "One photo a week. **That's the whole thing.**",
            body: "Your photos stay on your iPhone. **We never see them.** In a few weeks you'll be able to compare side by side and see your hair coming back.",
            primaryTitle: "Take my first photo",
            primaryAction: onTakePhoto,
            secondaryTitle: "I'll do this later",
            secondaryAction: onSkip,
            onBack: onBack,
            progress: nil,
            onAppearAnalytics: .onbPhotoIntroViewed,
            hero: { PetalArrangement(layout: .growing, tint: PetaloColors.Bloom.roseDeep, size: 200) }
        )
    }
}

#Preview {
    PhotoIntroScreen(onTakePhoto: {}, onSkip: {}, onBack: {})
}

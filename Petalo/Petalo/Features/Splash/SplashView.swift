//
//  SplashView.swift
//  Petalo — Features / Splash (S-LCH-01)
//
//  Brand §9.2 — Fraunces wordmark fades in over 600ms on cream, holds 200ms,
//  fades to Today. No bounce.
//  Mark fades in over 600ms (Brand §6.2 mark policy + Flows §3 S-LCH-01).
//

import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            PetaloColors.Bloom.cream.ignoresSafeArea()

            // Same app icon + cream background as the native launch screen
            // (UILaunchScreen → LaunchLogo / LaunchBackground), shown at the
            // same size and full opacity so the hand-off from the OS launch
            // screen to this SwiftUI splash is seamless — the user sees one
            // continuous icon, not two.
            Image("LaunchLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 200, height: 200)
                .accessibilityElement()
                .accessibilityLabel("Petalo")
        }
    }
}

#Preview {
    SplashView()
}

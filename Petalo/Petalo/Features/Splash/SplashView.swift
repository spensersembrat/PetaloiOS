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
    @State private var markOpacity: Double = 0

    var body: some View {
        ZStack {
            PetaloColors.Bloom.cream.ignoresSafeArea()

            PetalMark(size: 120, rotation: .degrees(6))
                .opacity(markOpacity)
                .accessibilityElement()
                .accessibilityLabel("Petalo")
        }
        .onAppear {
            withAnimation(.easeOut(duration: PetaloMotion.entranceDuration)) {
                markOpacity = 1
            }
        }
    }
}

#Preview {
    SplashView()
}

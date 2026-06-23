//
//  TakeThisWeekFAB.swift
//  Petalo — Features / Timeline / Components
//
//  Sticky bottom-right floating action button per Flows §11 S-TL-01:
//  *"Hidden if this week's front photo already captured."*
//
//      ╭──────────────────────────╮
//      │  ✿  Take this week's     │   ← warm rose pill + petal glyph
//      ╰──────────────────────────╯
//
//  Sits above the tab bar inside a `safeAreaInset` so scrolling content
//  doesn't get clipped behind it.
//

import SwiftUI

struct TakeThisWeekFAB: View {

    let currentWeek: Int
    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticEngine.shared.fire(.petalTap)
            action()
        }) {
            HStack(spacing: 8) {
                PetalMark(size: 18, rotation: .degrees(-6))
                    .opacity(0.95)
                Text("Take this week's")
                    .font(.system(.subheadline, design: .default).weight(.semibold))
                    .foregroundStyle(Color.white)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(fabBackground)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Take this week's photo, week \(currentWeek)")
    }

    private var fabBackground: some View {
        Capsule()
            .fill(
                LinearGradient(
                    colors: [PetaloColors.Bloom.roseDeep, PetaloColors.Bloom.dustyRose],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                Capsule().stroke(Color.white.opacity(0.30), lineWidth: 0.5)
            )
            .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.35),
                    radius: 18, x: 0, y: 10)
    }
}

#Preview {
    ZStack(alignment: .bottomTrailing) {
        PetaloColors.Quiet.background.ignoresSafeArea()
        TakeThisWeekFAB(currentWeek: 14, action: {})
            .padding(20)
    }
}

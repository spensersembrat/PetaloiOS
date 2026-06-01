//
//  LaurelStars.swift
//  Petalo — Features / Onboarding / Components
//
//  QUITTR's "Give us a rating" hero: a pair of laurel wreaths flanking a
//  row of 5 stars. Rendered in SwiftUI from SF Symbols so we don't need to
//  ship an asset and it scales with Dynamic Type.
//
//  Brand §6.2 — composed SF Symbols are allowed for utility chrome. Real
//  illustrated laurels can swap in later by replacing the symbol with an
//  asset name. // TODO(art): swap for real hand-drawn laurel by Brand v2.
//

import SwiftUI

struct LaurelStars: View {
    /// Number of filled stars (0…5). Defaults to 5 — onboarding social proof.
    var rating: Int = 5
    /// Visual size of one star, in points.
    var starSize: CGFloat = 22

    var body: some View {
        HStack(spacing: 8) {
            laurel(flipped: false)
            stars
            laurel(flipped: true)
        }
        .accessibilityElement()
        .accessibilityLabel("Rated \(rating) out of 5 stars")
    }

    private func laurel(flipped: Bool) -> some View {
        // Tinted to match the stars (May 2026 feedback). The previous
        // white-on-cream laurels read as a separate decoration; now
        // the whole hero is one warm gold unit. Slight opacity drop
        // keeps the stars themselves as the focal point.
        Image(systemName: "laurel.leading")
            .font(.system(size: starSize * 2, weight: .regular))
            .foregroundStyle(PetaloColors.Bloom.gold.opacity(0.85))
            .scaleEffect(x: flipped ? -1 : 1, y: 1)
    }

    private var stars: some View {
        HStack(spacing: 2) {
            ForEach(0..<5, id: \.self) { idx in
                Image(systemName: idx < rating ? "star.fill" : "star")
                    .font(.system(size: starSize, weight: .semibold))
                    .foregroundStyle(PetaloColors.Bloom.gold)
            }
        }
    }
}

#Preview {
    ZStack {
        BloomBackground(.midnightWarm)
        LaurelStars()
    }
}

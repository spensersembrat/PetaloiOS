//
//  PetaloMotion.swift
//  Petalo — Theme
//
//  Source of truth: docs/BRAND_GUIDE.md §9 + docs/TECHNICAL_ARCHITECTURE.md §5.
//
//  Principles (Brand §9.1):
//   1. Slow before fast. Default 280–360ms.
//   2. Ease over spring. Spring only for the photo timeline scrub.
//   3. No haptic confetti.
//   4. Reduce Motion → 120ms cross-fade everywhere non-essential.
//

import SwiftUI

public enum PetaloMotion {

    // MARK: - Durations

    /// 320ms — default for card lifts, tab switches, sheet presentations (Tech §5.4).
    public static let standardDuration: Double = 0.32
    /// 400ms — photo capture confirmation fade (Brand §9.2).
    public static let photoFadeDuration: Double = 0.40
    /// 600ms — launch wordmark fade-in, paywall gradient warm-up (Brand §9.2).
    public static let entranceDuration: Double = 0.60
    /// 800ms — splash hold ceiling (Brand §13 loading rules).
    public static let splashHoldDuration: Double = 0.80
    /// 1.2s — milestone reveal bloom (Brand §9.2).
    public static let milestoneRevealDuration: Double = 1.2
    /// 120ms — Reduce Motion collapse target.
    public static let reduceMotionCrossfade: Double = 0.12

    // MARK: - Animations

    /// Default ease — `.easeInOut(duration: 0.32)`.
    public static let standard = Animation.easeInOut(duration: standardDuration)

    /// Entrance ease for hero fades.
    public static let entrance = Animation.easeOut(duration: entranceDuration)

    /// The ONE spring in the app — side-by-side photo scrub (Brand §9.2 + Tech §5.4).
    /// `interpolatingSpring(stiffness: 90, damping: 12)`.
    public static let photoScrubSpring = Animation.interpolatingSpring(stiffness: 90, damping: 12)

    // MARK: - Reduce-Motion-aware helper

    /// Returns the standard animation, or a 120ms cross-fade if Reduce Motion is on.
    /// Use in views via `PetaloMotion.respectingReduceMotion(reduceMotion)`.
    public static func respectingReduceMotion(_ reduceMotion: Bool) -> Animation {
        reduceMotion
            ? .easeInOut(duration: reduceMotionCrossfade)
            : standard
    }
}

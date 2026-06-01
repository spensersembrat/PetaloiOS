//
//  HapticPattern.swift
//  Petalo — Core / Haptics
//
//  Source of truth: docs/TECHNICAL_ARCHITECTURE.md §6.2.
//
//  Named brand palette. Two delivery mechanisms behind the same enum:
//
//   1. AHAP file in Bundle.main (loaded by HapticEngine via raw filename).
//      Used for the original, finely-tuned patterns from the brand spec.
//
//   2. Programmatic CHHapticEvent list (returned by `programmaticEvents`).
//      Used for newer patterns added during the v2 onboarding pass so we
//      don't have to author + bundle AHAP files for each new beat. The
//      synthesis trades fidelity for velocity, which is fine for the new
//      patterns (they're all simple transient or two-event sequences).
//
//  Variety matters: this is a long onboarding (~30 screens). The user
//  should never feel two consecutive beats are the same. That's why we
//  added distinct transients for commitment selection, the day-1 streak
//  ignition, the building-plan pill ticks, and quiet inhale moments.
//

import Foundation
import CoreHaptics

public enum HapticPattern: String, CaseIterable {

    // MARK: - AHAP-backed (original brand palette, Tech §6.2)

    /// Soft transient — intensity 0.45, sharpness 0.30. **Every primary
    /// onboarding button.** "The Petalo tap."
    case petalTap = "petal_tap"

    /// Even softer — intensity 0.30, sharpness 0.25. Secondary actions, chips.
    case petalTapSecondary = "petal_tap_secondary"

    /// Slow rise — continuous 0 → 0.7 over 600ms, capped by a transient.
    /// Milestone reveal + paywall trial start.
    case petalBloom = "petal_bloom"

    /// Short dry click — intensity 0.35, sharpness 0.85. The 5-tile shed
    /// scale picker (S-LOG-01).
    case shedTick = "shed_tick"

    /// Soft transient + 200ms continuous wash. Photo shutter (S-PH-02).
    /// Replaces the missing acoustic feedback of the silent shutter.
    case photoCapture = "photo_capture"

    /// Two slow transients spaced 180ms apart, gold-warm. First photo of a
    /// new week — fires once.
    case weeklyUnlock = "weekly_unlock"

    /// One soft transient. Daily log save (S-LOG-01 finish).
    case gentleComplete = "gentle_complete"

    // MARK: - Programmatic (v2 onboarding additions)

    /// Slow rise over ~800ms, no transient cap. Used for hero-image
    /// fade-ins where we want a "the screen is exhaling" feeling.
    /// (AnimatedLogoScreen entry, BuildingPlanScreen final beat.)
    case softInhale = "soft_inhale"

    /// Snappy dry click, sharper than `shedTick`. Used per pill fill in
    /// BuildingPlanScreen so each progress beat feels deliberate and
    /// distinct from the daily-log scale tick.
    case pillTick = "pill_tick"

    /// Heavy double-tap, decisive. Used when the user picks a commitment
    /// level (S-OB-K2) so the choice feels weighty, not throwaway. Also
    /// fires when the signed-in pre-paywall CTA commits the profile.
    case commitmentSeal = "commitment_seal"

    /// Warm bloom + transient flare. Used when the user finishes their
    /// first log (FirstLogScreen → Day 1 streak reveal). Distinct from
    /// the daily `gentleComplete` because this is a once-per-lifetime
    /// "you started" moment.
    case streakIgnite = "streak_ignite"

    /// Triple very-light tick. Reserved for the ExclusiveOffer countdown
    /// when it crosses urgency thresholds (5:00, 1:00, 0:10). Used
    /// sparingly so it stays meaningful.
    case paywallWarn = "paywall_warn"

    // MARK: - v3 onboarding polish (May 2026 engagement pass)

    /// A single ultra-light tap. Used as the unit-beat for cascade
    /// stagger animations: each pill/option that fades in fires one of
    /// these, 60–80ms apart, so the user *feels* the row populating.
    /// Lighter than `petalTapSecondary` so a sequence of 5–6 doesn't
    /// fatigue the wrist.
    case cascadeTick = "cascade_tick"

    /// Two soft thumps spaced 380ms apart, then a 600ms quiet. Used on
    /// the "9 in 10 new moms" stat reveal — subconscious motherhood
    /// connection (heartbeat) without registering as a "feature." Fires
    /// once when the number ticker lands.
    case heartbeat = "heartbeat"

    /// Slow continuous build from 0.15 → 0.75 over 1.2s, capped by a
    /// satisfying transient. Used as the final beat of any "we're
    /// preparing something" loading sequence (BuildingPlanScreen 100%).
    /// Distinct from `softInhale` (which is flat) and `petalBloom`
    /// (which peaks earlier and shorter) — this one *earns* the payoff.
    case loadingPayoff = "loading_payoff"

    /// Mid-weight transient — intensity 0.50, sharpness 0.45. Used when
    /// the user toggles a multi-select / single-select quiz pill. Sits
    /// deliberately between `petalTapSecondary` (chips, hover-y taps)
    /// and `petalTap` (primary CTAs) so each pick feels *definite* but
    /// doesn't compete with the "Continue" haptic at the bottom of the
    /// same screen. May 2026 feedback: selections felt too whispery
    /// compared to the visual change.
    case pillSelect = "pill_select"

    // MARK: - Helpers

    /// Patterns that synthesize their events in code rather than loading
    /// from an AHAP file. AHAP-backed patterns return `nil` here.
    var programmaticEvents: [CHHapticEvent]? {
        let t = CHHapticEvent.self
        switch self {
        case .softInhale:
            return [
                t.init(
                    eventType: .hapticContinuous,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.18),
                        .init(parameterID: .hapticSharpness, value: 0.20)
                    ],
                    relativeTime: 0,
                    duration: 0.80
                )
            ]
        case .pillTick:
            return [
                t.init(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.55),
                        .init(parameterID: .hapticSharpness, value: 0.90)
                    ],
                    relativeTime: 0
                )
            ]
        case .commitmentSeal:
            return [
                t.init(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.85),
                        .init(parameterID: .hapticSharpness, value: 0.55)
                    ],
                    relativeTime: 0
                ),
                t.init(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.75),
                        .init(parameterID: .hapticSharpness, value: 0.45)
                    ],
                    relativeTime: 0.10
                )
            ]
        case .streakIgnite:
            return [
                t.init(
                    eventType: .hapticContinuous,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.40),
                        .init(parameterID: .hapticSharpness, value: 0.30)
                    ],
                    relativeTime: 0,
                    duration: 0.45
                ),
                t.init(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.75),
                        .init(parameterID: .hapticSharpness, value: 0.60)
                    ],
                    relativeTime: 0.45
                )
            ]
        case .paywallWarn:
            return [
                t.init(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.35),
                        .init(parameterID: .hapticSharpness, value: 0.85)
                    ],
                    relativeTime: 0
                ),
                t.init(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.35),
                        .init(parameterID: .hapticSharpness, value: 0.85)
                    ],
                    relativeTime: 0.12
                ),
                t.init(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.45),
                        .init(parameterID: .hapticSharpness, value: 0.90)
                    ],
                    relativeTime: 0.24
                )
            ]
        case .cascadeTick:
            return [
                t.init(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.22),
                        .init(parameterID: .hapticSharpness, value: 0.55)
                    ],
                    relativeTime: 0
                )
            ]
        case .heartbeat:
            return [
                t.init(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.55),
                        .init(parameterID: .hapticSharpness, value: 0.25)
                    ],
                    relativeTime: 0
                ),
                t.init(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.48),
                        .init(parameterID: .hapticSharpness, value: 0.22)
                    ],
                    relativeTime: 0.38
                )
            ]
        case .loadingPayoff:
            return [
                t.init(
                    eventType: .hapticContinuous,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.45),
                        .init(parameterID: .hapticSharpness, value: 0.20)
                    ],
                    relativeTime: 0,
                    duration: 1.20
                ),
                t.init(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.85),
                        .init(parameterID: .hapticSharpness, value: 0.55)
                    ],
                    relativeTime: 1.20
                )
            ]
        case .pillSelect:
            return [
                t.init(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.50),
                        .init(parameterID: .hapticSharpness, value: 0.45)
                    ],
                    relativeTime: 0
                )
            ]
        case .petalTap, .petalTapSecondary, .petalBloom,
             .shedTick, .photoCapture, .weeklyUnlock, .gentleComplete:
            return nil
        }
    }
}

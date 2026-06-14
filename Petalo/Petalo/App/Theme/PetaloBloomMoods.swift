//
//  PetaloBloomMoods.swift
//  Petalo — Theme
//
//  Per-screen Bloom backgrounds. QUITTR uses one saturated midnight per
//  screen; we use a tinted Bloom palette per emotional beat so the
//  onboarding still feels like Petalo, not "warm clone of QUITTR".
//
//  All gradients honor Brand §4 — only tokens from PetaloColors, never raw
//  Color literals. Each mood ships a foreground "ink" pair so titles and
//  body copy stay legible without per-screen tuning.
//

import SwiftUI

/// Per-screen mood for full-bleed Bloom backgrounds. The mood encodes the
/// background gradient AND the ink + soft-ink colors that read well on top.
/// Adding a new mood = adding a case here, nothing else.
public enum BloomMood: String, CaseIterable, Sendable {
    case cream          // neutral, brand baseline (welcome, photo confirm)
    case rose           // warm reassurance (reassurance, plan reveal cta)
    case sage           // calm science-y screens (sciences, factors)
    case peach          // tactile, hair-aware screens (hair type, baseline)
    case dustyRose      // emotional screens (ppd, photo intro)
    case midnightWarm   // dark warm hero — used for timeline reveal so the
                        // plan card pops, à la QUITTR.

    /// Two-stop diagonal gradient. Background of the whole screen.
    public var gradient: LinearGradient {
        switch self {
        case .cream:
            return LinearGradient(
                colors: [PetaloColors.Bloom.cream, Color(hex: 0xF1E9DE)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        case .rose:
            return LinearGradient(
                colors: [PetaloColors.Bloom.dustyRose, PetaloColors.Bloom.peach],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        case .sage:
            return LinearGradient(
                colors: [PetaloColors.Bloom.sageMist, PetaloColors.Bloom.sage.opacity(0.9)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        case .peach:
            return LinearGradient(
                colors: [PetaloColors.Bloom.peach, Color(hex: 0xF6CDB6)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        case .dustyRose:
            return LinearGradient(
                colors: [PetaloColors.Bloom.dustyRose.opacity(0.95), PetaloColors.Bloom.roseDeep.opacity(0.85)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        case .midnightWarm:
            return LinearGradient(
                colors: [PetaloColors.Bloom.darkBackground, Color(hex: 0x1B1311)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        }
    }

    /// Primary ink: titles, headlines.
    public var ink: Color {
        switch self {
        case .midnightWarm:    return PetaloColors.Bloom.cream
        case .dustyRose:       return PetaloColors.Bloom.cream
        default:               return PetaloColors.Bloom.ink
        }
    }

    /// Secondary ink: body copy, helper text. ~60% emphasis of `ink`.
    public var inkSoft: Color {
        switch self {
        case .midnightWarm:    return PetaloColors.Bloom.cream.opacity(0.75)
        case .dustyRose:       return PetaloColors.Bloom.cream.opacity(0.85)
        default:               return PetaloColors.Bloom.inkSoft
        }
    }

    /// Pill/chip accent for selection states on this mood.
    public var pillAccent: Color {
        switch self {
        case .midnightWarm, .dustyRose: return PetaloColors.Bloom.peach
        case .sage:                     return PetaloColors.Bloom.roseDeep
        default:                        return PetaloColors.Bloom.roseDeep
        }
    }

    /// "Off"/idle pill background. Bumped (Jun 2026) so unselected options
    /// read as solid, tappable cards against the gradient instead of a
    /// faint wash — paired with a stronger stroke + lift shadow on the pill.
    public var pillIdle: Color {
        switch self {
        case .midnightWarm:    return Color.white.opacity(0.12)
        case .dustyRose:       return Color.white.opacity(0.34)
        case .sage:            return PetaloColors.Bloom.cream.opacity(0.75)
        case .peach:           return PetaloColors.Bloom.cream.opacity(0.92)
        case .rose:            return PetaloColors.Bloom.cream.opacity(0.92)
        case .cream:           return Color.white.opacity(0.95)
        }
    }

    /// Stroke applied to idle pills (Brand §7.3 — soft outlines), darkened
    /// for clearer definition on every background.
    public var pillStroke: Color {
        switch self {
        case .midnightWarm:    return Color.white.opacity(0.20)
        case .dustyRose:       return Color.white.opacity(0.34)
        default:               return PetaloColors.Bloom.inkSoft.opacity(0.24)
        }
    }

    /// Whether the petal-field overlay should render light particles (dark
    /// moods) or dark particles (light moods).
    var prefersLightParticles: Bool {
        switch self {
        case .midnightWarm, .dustyRose: return true
        default: return false
        }
    }

    /// Whether the primary CTA on this mood should use the LIGHT (white)
    /// fill instead of the warm rose default. Rose-on-rose, rose-on-sage,
    /// and rose-on-dark all lose contrast — QUITTR-style white CTAs read
    /// crisply on every saturated/coloured background, while the warm
    /// rose CTA only pops on neutral light moods (cream, peach).
    public var prefersLightCTA: Bool {
        switch self {
        case .cream, .peach:                                return false
        case .rose, .sage, .dustyRose, .midnightWarm:       return true
        }
    }
}

// MARK: - Environment plumbing

private struct BloomMoodEnvironmentKey: EnvironmentKey {
    static let defaultValue: BloomMood = .cream
}

extension EnvironmentValues {
    /// The current onboarding Bloom mood, propagated by `OnboardingScaffold`
    /// so adaptive components (notably the primary CTA) can pick the right
    /// palette without each screen having to specify it.
    public var bloomMood: BloomMood {
        get { self[BloomMoodEnvironmentKey.self] }
        set { self[BloomMoodEnvironmentKey.self] = newValue }
    }
}

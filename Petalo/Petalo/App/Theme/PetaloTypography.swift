//
//  PetaloTypography.swift
//  Petalo — Theme
//
//  Source of truth: docs/BRAND_GUIDE.md §5.
//
//  Two ramps:
//   • Quiet  — SF Pro everywhere in-app, Dynamic Type aware.
//   • Bloom — Fraunces (display, soft optical) on hero surfaces only.
//
//  Fraunces falls back to Georgia if the variable font fails to load
//  (Brand §5.1). We bundle it lazily (see TQ6) — for now, the font extensions
//  silently no-op when the font is missing, falling back to system serif.
//

import SwiftUI

public enum PetaloTypography {

    // MARK: - Quiet ramp (in-app — Brand §5.2)
    //
    // We re-export Apple's text styles so that switching them globally is
    // one file. All scales honor Dynamic Type up to AX5 (Brand §14).

    public enum Quiet {
        public static let largeTitle  = Font.system(.largeTitle,  design: .default, weight: .bold)
        public static let title1      = Font.system(.title,       design: .default, weight: .semibold)
        public static let title2      = Font.system(.title2,      design: .default, weight: .semibold)
        public static let headline    = Font.system(.headline,    design: .default)
        public static let body        = Font.system(.body,        design: .default)
        public static let callout     = Font.system(.callout,     design: .default)
        public static let subheadline = Font.system(.subheadline, design: .default)
        public static let footnote    = Font.system(.footnote,    design: .default)
        public static let caption     = Font.system(.caption,     design: .default)

        /// SF Pro Rounded for chart numerics, count badges, trial countdown (Brand §5.1).
        public static let numerics    = Font.system(.body, design: .rounded).monospacedDigit()
    }

    // MARK: - Bloom ramp (Fraunces — Brand §5.3)
    //
    // Hard-coded sizes are intentional on Bloom surfaces (launch screen,
    // paywall hero) per Brand §5.4 rule 5. Everywhere else, use Quiet.

    public enum Bloom {
        public static func hero(_ size: CGFloat = 36) -> Font {
            fraunces(size: size, weight: .light)
        }

        public static func title(_ size: CGFloat = 28) -> Font {
            fraunces(size: size, weight: .regular)
        }

        public static func quote(_ size: CGFloat = 22) -> Font {
            fraunces(size: size, weight: .regular, italic: true)
        }

        /// SF Pro Text body for Bloom carousel + onboarding body copy (Brand §5.3).
        public static func body(_ size: CGFloat = 18) -> Font {
            .system(size: size, weight: .regular, design: .default)
        }
    }
}

// MARK: - Fraunces loader (graceful fallback)
//
// Fraunces is not bundled yet (Tech §17 TQ6 — bundle vs. fetch).
// Until the font ships, `fraunces(...)` falls back to a soft serif design
// using Apple's built-in serif family. Brand §5.1 fallback is Georgia.
//
// When the font is added:
//   1. Drop `Fraunces[opsz,SOFT,WONK,wght].ttf` into `Resources/Fonts/`.
//   2. Add an `UIAppFonts` entry to Info.plist (or via INFOPLIST_KEY_UIAppFonts).
//   3. Switch `_loadedFontName` to `"Fraunces"`.

private let _loadedFontName: String? = nil

private func fraunces(size: CGFloat, weight: Font.Weight, italic: Bool = false) -> Font {
    if let name = _loadedFontName {
        var font = Font.custom(name, size: size).weight(weight)
        if italic { font = font.italic() }
        return font
    }
    // Fallback: system serif (Georgia-equivalent) — Brand §5.1 rule.
    var font = Font.system(size: size, weight: weight, design: .serif)
    if italic { font = font.italic() }
    return font
}

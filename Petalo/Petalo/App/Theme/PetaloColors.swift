//
//  PetaloColors.swift
//  Petalo — Theme
//
//  Source of truth: docs/BRAND_GUIDE.md §4.
//  Two palettes share neutrals: Bloom (acquisition / hero) + Quiet (in-app).
//  Hex values are the draft per Brand §4.1; relationships are locked.
//
//  Until SwiftGen is wired in, these tokens are defined in code. If/when an
//  Asset Catalog version is added, the call-sites should remain identical.
//

import SwiftUI

/// All Petalo color tokens. Access via `PetaloColors.Bloom.cream`, etc.
/// Never reach for `Color.red` / `.blue` outside this file — see Brand §4.5.
public enum PetaloColors {

    // MARK: - Bloom (acquisition / hero — Brand §4.2)

    public enum Bloom {
        public static let cream      = Color(hex: 0xFAF6F1)
        public static let peach      = Color(hex: 0xF8E1CE)
        public static let dustyRose  = Color(hex: 0xE8B5B0)
        public static let roseDeep   = Color(hex: 0xC58A85)
        public static let sage       = Color(hex: 0x9DAE94)
        public static let sageMist   = Color(hex: 0xC8D3BF)
        public static let gold       = Color(hex: 0xC9A66B)
        public static let ink        = Color(hex: 0x2A1E1A)
        public static let inkSoft    = Color(hex: 0x6B5F58)

        /// Bloom dark mode background — warm near-black, not pure black (Brand §4.4).
        public static let darkBackground = Color(hex: 0x0E0B0A)
        /// Accent in dark mode warms one step for adequate contrast (Brand §4.4).
        public static let accentDark = Color(hex: 0xD89A95)
    }

    // MARK: - Quiet (in-app — Brand §4.3)

    public enum Quiet {
        public static let background          = Color(.systemBackground)
        public static let backgroundSecondary = Color(.secondarySystemBackground)
        public static let label               = Color(.label)
        public static let labelSecondary      = Color(.secondaryLabel)

        public static let accent      = Color(hex: 0xC58A85)
        public static let accentSoft  = Color(hex: 0xE8B5B0)
        public static let sage        = Color(hex: 0x7E9577)
        public static let sageSoft    = Color(hex: 0xC8D3BF)
        public static let warning     = Color(hex: 0xC9A66B)
        /// Reserved for genuinely destructive actions only (Brand §4.5 / §4.3).
        public static let danger      = Color(hex: 0xB5524A)
    }
}

// MARK: - Hex initializer

extension Color {
    /// Builds a `Color` from a 24-bit RGB hex literal (e.g. `0xC58A85`).
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >>  8) & 0xFF) / 255.0
        let b = Double( hex        & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

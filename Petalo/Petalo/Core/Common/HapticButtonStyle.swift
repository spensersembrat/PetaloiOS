//
//  HapticButtonStyle.swift
//  Petalo — Core / Common
//
//  Two shared ButtonStyles:
//   • PetaloPrimaryButtonStyle — Bloom warm CTA used in onboarding + paywall.
//     Fires the `petal_tap` haptic on tap (Tech §6.3 onboarding protocol).
//   • PetaloSecondaryButtonStyle — Bloom tertiary, fires `petal_tap_secondary`.
//
//  Brand §14 — one-handed reach, ≥ 44pt touch target, primary CTAs sit in the
//  bottom 60% of the screen.
//

import SwiftUI

public struct PetaloPrimaryButtonStyle: ButtonStyle {
    /// Reads the current onboarding Bloom mood; defaults to `.cream` outside
    /// any `OnboardingScaffold`, which preserves the legacy rose CTA for
    /// the paywall + Today screens that don't propagate a mood.
    @Environment(\.bloomMood) private var mood

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        let light = mood.prefersLightCTA
        let fillColor:  Color = light ? Color.white            : PetaloColors.Bloom.roseDeep
        let labelColor: Color = light ? PetaloColors.Bloom.ink : PetaloColors.Bloom.cream

        return configuration.label
            .font(.system(.headline, design: .default).weight(.semibold))
            .foregroundStyle(labelColor)
            .frame(maxWidth: .infinity, minHeight: PetaloSpacing.minTouchTarget + 8)
            .padding(.horizontal, PetaloSpacing.lg)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(fillColor)
                    .shadow(color: .black.opacity(light ? 0.12 : 0.0), radius: 14, x: 0, y: 6)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .opacity(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.12), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, isPressed in
                if isPressed { HapticEngine.shared.fire(.petalTap) }
            }
    }
}

public struct PetaloSecondaryButtonStyle: ButtonStyle {
    @Environment(\.bloomMood) private var mood

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, design: .default))
            .foregroundStyle(mood.inkSoft)
            .frame(maxWidth: .infinity, minHeight: PetaloSpacing.minTouchTarget)
            .opacity(configuration.isPressed ? 0.6 : 1.0)
            .animation(.easeInOut(duration: 0.12), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, isPressed in
                if isPressed { HapticEngine.shared.fire(.petalTapSecondary) }
            }
    }
}

extension ButtonStyle where Self == PetaloPrimaryButtonStyle {
    public static var petaloPrimary: PetaloPrimaryButtonStyle { .init() }
}

extension ButtonStyle where Self == PetaloSecondaryButtonStyle {
    public static var petaloSecondary: PetaloSecondaryButtonStyle { .init() }
}

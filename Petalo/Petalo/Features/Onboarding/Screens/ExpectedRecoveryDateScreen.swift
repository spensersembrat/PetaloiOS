//
//  ExpectedRecoveryDateScreen.swift
//  Petalo — Features / Onboarding (v2 flow — NEW)
//
//  The last "earned moment" before the paywall. Puts the projected recovery
//  date at the center of the screen as a big pill, then offers a short
//  benefit-chip strip that previews what life inside Petalo will look like.
//
//  References (mood + layout): `hair return to normal by [date].png` —
//  bright sky-blue + dark gradient + big white date pill + benefit chips
//  underneath. Brand-mapped to midnight-warm with a peach date pill so it
//  reads as warm and assertive, not cold-blue.
//
//  Compresses pages 1 + 2 of the QUITTR reference into a single screen
//  per product spec.
//

import SwiftUI

struct ExpectedRecoveryDateScreen: View {

    let store: OnboardingStore
    let onContinue: () -> Void
    let onBack: () -> Void

    private var curve: PersonalizedRecoveryCurve {
        let profile = UserProfile(
            signupDate: .now,
            weeksPostpartumAtSignup: store.weeksPostpartum,
            factors: Array(store.factors),
            hairTexture: store.hairTexture,
            hairDensity: store.hairDensity,
            baselineShedScore: store.baselineShedScore
        )
        return RecoveryCurveCalculator.curve(for: profile)
    }

    /// We deliberately show a *week*, not a calendar day. A specific date
    /// ("Jul 13, 2026") implies a day-level precision the model doesn't
    /// have and reads as a promise; an absolute postpartum week ("Week 33")
    /// is the honest, encouraging milestone the curve actually projects.
    private var recoveryWeekText: String {
        guard store.weeksPostpartum < curve.regrowthWeek else { return "Already there" }
        return "Week \(curve.regrowthWeek)"
    }

    private var planTitle: String {
        if let name = store.normalizedFirstName {
            return "\(name), we've made you a **custom plan.**"
        }
        return "We've made you a **custom plan.**"
    }

    var body: some View {
        OnboardingScaffold(
            mood: .midnightWarm,
            onBack: onBack,
            progress: nil,
            content: {
                VStack(spacing: PetaloSpacing.lg) {
                    Spacer(minLength: PetaloSpacing.sm)

                    // Tick + heading
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 36, height: 36)
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(BloomMood.midnightWarm.gradient)
                            .foregroundStyle(PetaloColors.Bloom.roseDeep)
                    }
                    .padding(.top, PetaloSpacing.md)

                    Text(EmphasizedText.attributed(planTitle))
                        .font(PetaloTypography.Bloom.title(28))
                        .foregroundStyle(BloomMood.midnightWarm.ink)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PetaloSpacing.sm)

                    Text("Your hair should be back to normal around:")
                        .font(.system(.subheadline, design: .default).weight(.medium))
                        .foregroundStyle(BloomMood.midnightWarm.inkSoft)
                        .padding(.top, PetaloSpacing.sm)

                    weekPill

                    Divider()
                        .background(Color.white.opacity(0.15))
                        .padding(.vertical, PetaloSpacing.md)

                    LaurelStars(starSize: 18)

                    Text("Become the **best version of you** with Petalo.")
                        .font(PetaloTypography.Bloom.title(22))
                        .foregroundStyle(BloomMood.midnightWarm.ink)
                        .multilineTextAlignment(.center)
                        .padding(.top, PetaloSpacing.xs)
                        .padding(.horizontal, PetaloSpacing.sm)

                    Text("Stronger. Healthier. More yourself.")
                        .font(.system(.callout, design: .default))
                        .foregroundStyle(BloomMood.midnightWarm.inkSoft)

                    benefitChipsFlow
                        .padding(.horizontal, PetaloSpacing.xs)
                        .padding(.top, PetaloSpacing.sm)

                    // Generous bottom padding so the chip flow can't slide
                    // under the pinned CTA when the device is shorter than
                    // an iPhone 14 Plus.
                    Spacer(minLength: PetaloSpacing.xxl)
                }
            },
            footer: {
                Button("Continue", action: onContinue)
                    .buttonStyle(.petaloPrimary)
            }
        )
        .onAppear {
            HapticEngine.shared.fire(.weeklyUnlock)
        }
    }

    // MARK: - Week pill

    private var weekPill: some View {
        Text(recoveryWeekText)
            .font(.system(.title2, design: .default).weight(.semibold))
            .foregroundStyle(PetaloColors.Bloom.ink)
            .padding(.horizontal, 32)
            .padding(.vertical, 14)
            .background(
                Capsule()
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.30), radius: 18, x: 0, y: 8)
            )
    }

    // MARK: - Benefit chips

    private var benefitChipsFlow: some View {
        FlowLayout(spacing: 8, lineSpacing: 8) {
            ForEach(benefits, id: \.label) { chip in
                BenefitChip(label: chip.label, symbol: chip.symbol, tint: chip.tint)
            }
        }
    }

    private var benefits: [BenefitChipDescriptor] {
        [
            .init(label: "See your curve", symbol: "chart.line.uptrend.xyaxis", tint: PetaloColors.Bloom.sage),
            .init(label: "Weekly photo", symbol: "camera.fill", tint: PetaloColors.Bloom.dustyRose),
            .init(label: "Shed tracking", symbol: "drop.fill", tint: PetaloColors.Bloom.roseDeep),
            .init(label: "Milestones", symbol: "rosette", tint: PetaloColors.Bloom.gold),
            .init(label: "Bite-sized education", symbol: "book.closed.fill", tint: PetaloColors.Bloom.sage),
            .init(label: "Private by default", symbol: "lock.fill", tint: PetaloColors.Bloom.peach),
        ]
    }
}

// MARK: - Benefit chip

private struct BenefitChipDescriptor {
    let label: String
    let symbol: String
    let tint: Color
}

private struct BenefitChip: View {
    let label: String
    let symbol: String
    let tint: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.white)
            Text(label)
                .font(.system(.caption, design: .default).weight(.medium))
                .foregroundStyle(Color.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(tint.opacity(0.85))
                .overlay(Capsule().stroke(Color.white.opacity(0.15), lineWidth: 1))
        )
    }
}

// FlowLayout extracted to `Core/Common/FlowLayout.swift` so the chip
// wrapping layout can be reused by other features (ShedTileRow).

#Preview {
    ExpectedRecoveryDateScreen(store: OnboardingStore(), onContinue: {}, onBack: {})
}

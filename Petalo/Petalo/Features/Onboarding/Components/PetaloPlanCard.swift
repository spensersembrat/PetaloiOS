//
//  PetaloPlanCard.swift
//  Petalo — Features / Onboarding / Components
//
//  Petalo's version of QUITTR's "wallet card" personal-plan deliverable.
//
//      ┌──────────────────────────────────────┐
//      │  ✿                          [petal]  │   ← top chip + monogram
//      │                                       │
//      │     (warm peach→rose→sage             │
//      │      diagonal gradient wash)          │
//      │                                       │
//      │   Phase                                │
//      │   Peak shedding                       │   ← big phase headline
//      ├──────────────────────────────────────┤
//      │  Name           Stable by             │
//      │  Yours          Week 22               │   ← dark info strip footer
//      └──────────────────────────────────────┘
//
//  Width: 280pt fixed; height: 360pt fixed. Centered with a soft shadow.
//  This is a deliverable artifact — it lands the "we built you a plan"
//  moment after the quiz, paired with `RecoveryCurveCard` underneath.
//

import SwiftUI

struct PetaloPlanCard: View {

    let nameLabel: String
    let phaseLabel: String
    let stableLabel: String
    let monogram: String
    /// When `true`, the card renders with a softer, desaturated gradient and a
    /// "placeholder" feel — used as the bookend opener ("here's your tracked
    /// profile card, now let's build the app around you"). Switches to the
    /// full saturated wash once we actually have the user's answers.
    var isPlaceholder: Bool = false

    var width: CGFloat = 280
    var height: CGFloat = 360

    var body: some View {
        // Pin both segments to explicit heights so they sum to exactly
        // the full card height. Earlier we let `darkStrip` size to
        // its content, but the resulting VStack natural height was
        // ~329pt inside a 360pt frame, which let the VStack center
        // vertically and exposed thin black bands at the top and
        // bottom of the clipped card (May 2026 feedback).
        VStack(spacing: 0) {
            gradientTop
                .frame(height: height * 0.72)
            darkStrip
                .frame(height: height * 0.28)
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.30), radius: 30, x: 0, y: 18)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Your personalized plan. Phase: \(phaseLabel). Stable by \(stableLabel).")
    }

    // MARK: - Parts

    private var gradientTop: some View {
        ZStack(alignment: .topLeading) {
            // 4-stop diagonal — peach → dustyRose → sage at corners. Reads as
            // a warm watercolor wash without the Inferno shader (Tech §4.3).
            // Placeholder variant desaturates so the bookend card reads as
            // "ready to be filled in" not "your final plan".
            LinearGradient(
                stops: gradientStops,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Soft radial highlight top-left to mimic the QUITTR card sheen.
            RadialGradient(
                colors: [Color.white.opacity(0.45), .clear],
                center: .topLeading,
                startRadius: 0,
                endRadius: width * 0.8
            )
            .blendMode(.softLight)

            VStack(alignment: .leading, spacing: 0) {
                topChrome
                Spacer(minLength: 0)
                phaseBlock
            }
            .padding(20)
        }
        // Height is pinned by the parent VStack so the gradient and
        // dark strip sum to the full card height with no gaps.
    }

    private var topChrome: some View {
        HStack {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.85), lineWidth: 1.25)
                    .frame(width: 36, height: 36)
                Text(monogram)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white)
                    .tracking(0.5)
            }
            Spacer()
            // Mini petal stamp — sits where QUITTR put their tiny bookmark.
            PetalMark(size: 20, rotation: .degrees(-8))
                .opacity(0.9)
        }
    }

    private var phaseBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Phase")
                .font(.system(.subheadline, design: .default).weight(.medium))
                .foregroundStyle(Color.white.opacity(0.85))
            Text(phaseLabel)
                .font(PetaloTypography.Bloom.title(28))
                .foregroundStyle(Color.white)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
        }
    }

    private var gradientStops: [Gradient.Stop] {
        if isPlaceholder {
            // Softer wash than the "earned" variant but still recognisably the
            // same artifact — peach → dustyRose → sageMist, ~70% saturation.
            return [
                .init(color: PetaloColors.Bloom.peach.opacity(0.85),      location: 0.00),
                .init(color: PetaloColors.Bloom.dustyRose.opacity(0.55),  location: 0.45),
                .init(color: PetaloColors.Bloom.cream,                    location: 0.70),
                .init(color: PetaloColors.Bloom.sageMist,                 location: 1.00),
            ]
        }
        return [
            .init(color: PetaloColors.Bloom.peach,     location: 0.00),
            .init(color: PetaloColors.Bloom.dustyRose, location: 0.45),
            .init(color: PetaloColors.Bloom.roseDeep,  location: 0.75),
            .init(color: PetaloColors.Bloom.sage,      location: 1.00),
        ]
    }

    private var darkStrip: some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Name")
                    .font(.system(.caption, design: .default))
                    .foregroundStyle(Color.white.opacity(0.6))
                Text(nameLabel)
                    .font(.system(.body, design: .default).weight(.medium))
                    .foregroundStyle(Color.white)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("Stable by")
                    .font(.system(.caption, design: .default))
                    .foregroundStyle(Color.white.opacity(0.6))
                Text(stableLabel)
                    .font(.system(.body, design: .default).weight(.medium))
                    .foregroundStyle(Color.white)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        // CRITICAL — `maxHeight: .infinity` lets the strip expand to
        // the height the parent VStack allocated to it (28% of the
        // card). Without this, the HStack's natural ~70pt content
        // floats vertically centered inside that ~100pt slot, leaking
        // the page canvas through above AND below the dark fill.
        // Content is `.topLeading` anchored so the labels don't drift
        // when the slot grows. (May 2026 bottom-bleed fix.)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(hex: 0x1B1311))
    }
}

#Preview("Plan card") {
    ZStack {
        BloomBackground(.midnightWarm)
        PetaloPlanCard(
            nameLabel: "Yours",
            phaseLabel: "Peak shedding",
            stableLabel: "Week 22",
            monogram: "PTL"
        )
    }
}

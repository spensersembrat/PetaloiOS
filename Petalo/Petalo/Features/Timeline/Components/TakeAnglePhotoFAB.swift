//
//  TakeAnglePhotoFAB.swift
//  Petalo — Features / Timeline / Components
//
//  Sibling of `TakeThisWeekFAB` for the non-front angles (hairline /
//  part / crown). Front photos live on a weekly cadence and so the
//  "this week's" FAB is week-gated; hairline / part / crown can be
//  captured anytime the user wants to add a frame for that angle, so
//  this FAB is *always* visible whenever a non-front angle is
//  selected in the AngleSegmentedControl.
//
//      ╭──────────────────────────╮
//      │  📷  Take hairline       │   ← peach pill, sage glyph
//      ╰──────────────────────────╯
//
//  Why a second FAB instead of reusing TakeThisWeekFAB
//  ---------------------------------------------------
//  Visual hierarchy. The "this week's" FAB is the strongest CTA on
//  the screen (deep-rose gradient) because the weekly front photo is
//  the core ritual. Angle photos are *supplementary* — same shape and
//  rhythm, but a quieter peach fill so the two FABs read as
//  primary / secondary in the rare moments they're both visible.
//  (They are not — only one renders at a time based on selected
//  angle — but a future iteration may show both, and we want the
//  hierarchy already locked in.)
//

import SwiftUI

struct TakeAnglePhotoFAB: View {

    let angle: PhotoAngle
    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticEngine.shared.fire(.petalTap)
            action()
        }) {
            HStack(spacing: 8) {
                Image(systemName: "camera.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(PetaloColors.Bloom.sage)
                Text("Take \(angle.shortNoun)")
                    .font(.system(.subheadline, design: .default).weight(.semibold))
                    .foregroundStyle(PetaloColors.Bloom.roseDeep)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(fabBackground)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Take a \(angle.label.lowercased()) photo")
    }

    /// Soft peach pill — distinct from the rose-gradient "this week's"
    /// FAB so the two read as primary/secondary in the visual
    /// hierarchy even if a future build shows them together.
    private var fabBackground: some View {
        Capsule()
            .fill(PetaloColors.Bloom.peach.opacity(0.95))
            .overlay(
                Capsule().stroke(PetaloColors.Bloom.roseDeep.opacity(0.18), lineWidth: 0.5)
            )
            .shadow(color: PetaloColors.Bloom.peach.opacity(0.35),
                    radius: 14, x: 0, y: 8)
    }
}

// MARK: - PhotoAngle — short noun for CTA labels

private extension PhotoAngle {
    /// Lowercase one-word noun used inside CTAs ("Take hairline").
    /// "Front of head" would read awkwardly in a button, so we keep
    /// the chip label and the CTA noun separate.
    var shortNoun: String {
        switch self {
        case .front:    return "front"
        case .hairline: return "hairline"
        case .part:     return "part"
        case .crown:    return "crown"
        }
    }
}

#Preview {
    ZStack(alignment: .bottomTrailing) {
        PetaloColors.Quiet.background.ignoresSafeArea()
        VStack(spacing: 12) {
            TakeAnglePhotoFAB(angle: .hairline, action: {})
            TakeAnglePhotoFAB(angle: .part,     action: {})
            TakeAnglePhotoFAB(angle: .crown,    action: {})
        }
        .padding(20)
    }
}

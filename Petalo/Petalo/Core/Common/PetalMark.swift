//
//  PetalMark.swift
//  Petalo — Core / Common
//
//  Brand §6.2 — single hand-drawn watercolor petal. **NEVER AI-generated.**
//
//  Until the founder ships the hand-locked asset (Brand §7.4 rule 1 +
//  Checklist P1-3), this view renders a deliberately minimal SwiftUI
//  approximation: a soft rose-into-peach gradient petal shape. The shape is
//  a placeholder so the layouts below are usable end-to-end; it will be
//  replaced with the real asset by dropping `petal_mark.pdf` (or PNG) into
//  Assets.xcassets and switching the implementation here.
//
//  RULE (Tech §11.1): the petal mark is hand-locked. Any PR that adds a new
//  app-icon variant, splash variant, or section-divider mark must use the
//  canonical asset from /Resources/PetalMark/.
//

import SwiftUI

public struct PetalMark: View {
    public let size: CGFloat
    public let rotation: Angle

    public init(size: CGFloat = 96, rotation: Angle = .degrees(6)) {
        self.size = size
        self.rotation = rotation
    }

    public var body: some View {
        PetalShape()
            .fill(
                LinearGradient(
                    colors: [PetaloColors.Bloom.dustyRose, PetaloColors.Bloom.peach],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                PetalShape()
                    .stroke(PetaloColors.Bloom.roseDeep.opacity(0.35), lineWidth: 1.0)
            )
            .frame(width: size, height: size)
            .rotationEffect(rotation)
            .accessibilityHidden(true)
    }
}

/// Loose, hand-placed feel via a single asymmetric petal Bézier. Brand §6.2
/// says the mark "may rotate ≤ 8° between uses for a hand-placed feel; never
/// spun, never bouncing."
private struct PetalShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let tip = CGPoint(x: w * 0.50, y: h * 0.08)
        let base = CGPoint(x: w * 0.50, y: h * 0.92)
        let leftMid = CGPoint(x: w * 0.10, y: h * 0.55)
        let rightMid = CGPoint(x: w * 0.90, y: h * 0.45)

        path.move(to: tip)
        path.addCurve(to: base,
                      control1: rightMid,
                      control2: CGPoint(x: w * 0.78, y: h * 0.88))
        path.addCurve(to: tip,
                      control1: CGPoint(x: w * 0.22, y: h * 0.88),
                      control2: leftMid)
        path.closeSubpath()
        return path
    }
}

#Preview {
    VStack(spacing: 24) {
        PetalMark(size: 120)
        PetalMark(size: 64, rotation: .degrees(-4))
        PetalMark(size: 32, rotation: .degrees(0))
    }
    .padding()
    .background(PetaloColors.Bloom.cream)
}

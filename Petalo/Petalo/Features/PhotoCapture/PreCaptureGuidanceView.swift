//
//  PreCaptureGuidanceView.swift
//  Petalo — Features / PhotoCapture (S-PH-01)
//
//  Brand-aligned framing instructions before the camera comes up.
//

import SwiftUI

struct PreCaptureGuidanceView: View {

    let angle: PhotoAngle
    let onStart: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: PetaloSpacing.lg) {
            Spacer()

            // Placeholder silhouette — replace with hand-drawn vector per
            // Brand §7.5 (photo capture angle silhouettes).
            angleSilhouette
                .frame(width: 140, height: 140)
                .foregroundStyle(PetaloColors.Quiet.sage)

            Text(headline)
                .font(PetaloTypography.Quiet.title2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, PetaloSpacing.lg)

            Text("Center your part along the line. Natural light if you can.")
                .font(PetaloTypography.Quiet.body)
                .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, PetaloSpacing.lg)

            Spacer()

            VStack(spacing: PetaloSpacing.md) {
                Button {
                    onStart()
                } label: {
                    Text("Start")
                }
                .buttonStyle(.petaloPrimary)

                Button {
                    onCancel()
                } label: {
                    Text("Not now")
                }
                .buttonStyle(.petaloSecondary)
            }
            .padding(.horizontal, PetaloSpacing.lg)
            .padding(.bottom, PetaloSpacing.xl)
        }
        .background(PetaloColors.Quiet.background.ignoresSafeArea())
    }

    private var headline: String {
        switch angle {
        case .front:    return "Front of head"
        case .hairline: return "Hairline"
        case .part:     return "Part"
        case .crown:    return "Crown"
        }
    }

    @ViewBuilder
    private var angleSilhouette: some View {
        switch angle {
        case .front:    Image(systemName: "person")
        case .hairline: Image(systemName: "person")
        case .part:     Image(systemName: "rectangle.split.2x1")
        case .crown:    Image(systemName: "circle.dotted")
        }
    }
}

#Preview {
    PreCaptureGuidanceView(angle: .front, onStart: {}, onCancel: {})
}

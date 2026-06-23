//
//  FirstPhotoCaptureScreen.swift
//  Petalo — Features / Onboarding (S-OB-12)
//
//  Flows §4.2: Bloom-tinted variant of F-PHOTO. Only the front-of-head shot
//  is required during onboarding.
//

import SwiftUI

struct FirstPhotoCaptureScreen: View {

    let onCaptured: (UIImage) -> Void
    let onCancel: () -> Void

    @State private var step: Step = .guidance
    @State private var captured: UIImage?

    enum Step { case guidance, capture, preview }

    var body: some View {
        ZStack {
            switch step {
            case .guidance:
                PreCaptureGuidanceView(
                    angle: .front,
                    onStart: { step = .capture },
                    onCancel: { onCancel() }
                )
                .overlay(alignment: .top) {
                    // Onboarding overlay copy (Flows §4.2 S-OB-12).
                    Text("Front of your head, hair parted naturally. Take your time.")
                        .font(PetaloTypography.Bloom.body(16))
                        .foregroundStyle(PetaloColors.Bloom.inkSoft)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PetaloSpacing.lg)
                        .padding(.top, PetaloSpacing.xl)
                }
            case .capture:
                CaptureView(
                    angle: .front,
                    onCaptured: { image in
                        captured = image
                        step = .preview
                    },
                    onCancel: { onCancel() }
                )
            case .preview:
                if let captured {
                    PreviewView(
                        image: captured,
                        onUse: { onCaptured(captured) },
                        onRetake: { step = .capture }
                    )
                } else {
                    ProgressView()
                }
            }
        }
    }
}

#Preview {
    FirstPhotoCaptureScreen(onCaptured: { _ in }, onCancel: {})
}

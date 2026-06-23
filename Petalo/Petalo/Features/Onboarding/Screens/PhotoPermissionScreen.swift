//
//  PhotoPermissionScreen.swift
//  Petalo — Features / Onboarding (S-OB-11)
//
//  AVCaptureDevice.requestAccess(for: .video). We NEVER request Photo Library
//  access (Tech §10, Brand commitment).
//

import SwiftUI
import AVFoundation

struct PhotoPermissionScreen: View {

    let onAuthorized: () -> Void
    let onDenied: () -> Void
    let onBack: () -> Void

    var body: some View {
        InfoScreen(
            mood: .peach,
            title: "Quick camera permission.",
            body: "We use the camera to capture your weekly photo. **Nothing leaves your iPhone.**",
            primaryTitle: "Allow camera access",
            primaryAction: request,
            onBack: onBack,
            progress: nil,
            onAppearAnalytics: .permissionCameraRequested,
            hero: {
                ZStack {
                    PetalArrangement(layout: .single, size: 180)
                    Image(systemName: "camera.fill")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(PetaloColors.Bloom.cream)
                        .offset(y: 4)
                }
            }
        )
    }

    private func request() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            AnalyticsService.shared.track(.permissionCameraResult(granted: true))
            onAuthorized()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                Task { @MainActor in
                    AnalyticsService.shared.track(.permissionCameraResult(granted: granted))
                    granted ? onAuthorized() : onDenied()
                }
            }
        default:
            AnalyticsService.shared.track(.permissionCameraResult(granted: false))
            onDenied()
        }
    }
}

#Preview {
    PhotoPermissionScreen(onAuthorized: {}, onDenied: {}, onBack: {})
}

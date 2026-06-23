//
//  PhotoCaptureCoordinator.swift
//  Petalo — Features / PhotoCapture
//
//  In-app F-PHOTO presenter (Flows §7). Presented as a sheet from:
//   • Today's WeekPhotoCardLarge "Take it" button
//   • Timeline's TakeThisWeekFAB
//   • (later) Photo angle continuation, Milestone reveal CTA
//
//  Owns the entire S-PH-01 → S-PH-05 sequence inside one sheet so the
//  presenter doesn't have to know about the camera state machine:
//
//      Permission gate
//          │
//          ├─ notDetermined ─► system AVCapture prompt ─┐
//          ├─ authorized ─────────────────────────────► PreCaptureGuidanceView
//          └─ denied / restricted ────────────────────► DeniedView (Open Settings)
//                                                       │
//                                                  PreCaptureGuidanceView
//                                                       │
//                                                  CaptureView
//                                                       │
//                                                  PreviewView
//                                                       │
//                                                  saves PhotoAsset
//                                                       │
//                                                  PhotoDoneView
//
//  Persistence: `imageData` is annotated `@Attribute(.externalStorage)` so
//  SwiftData spills the bytes to disk under the app container (Tech §3.3).
//  We JPEG-encode at 0.92 quality and strip EXIF before save (Checklist P2-2).
//

import SwiftUI
import SwiftData
import AVFoundation
import UIKit

struct PhotoCaptureCoordinator: View {

    /// The week this capture should be filed under. Caller computes it from
    /// `RecoveryCurveCalculator.currentRecoveryWeek(for:)`.
    let week: Int
    /// Which angle we're capturing. Today defaults to `.front`; multi-angle
    /// chaining is wired in a follow-up.
    var angle: PhotoAngle = .front
    /// Called after the capture is committed to SwiftData. Sheet dismisses
    /// itself before invoking — the presenter does *not* need to dismiss.
    var onSaved: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var step: Step
    @State private var capturedImage: UIImage?

    init(week: Int, angle: PhotoAngle = .front, onSaved: (() -> Void)? = nil) {
        self.week = week
        self.angle = angle
        self.onSaved = onSaved
        // Pre-resolve the permission state so we don't flash the guidance
        // screen for a half-second before bouncing to the system prompt.
        let initial: Step
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:              initial = .guidance
        case .denied, .restricted:     initial = .denied
        case .notDetermined:           initial = .requestingPermission
        @unknown default:              initial = .denied
        }
        #if DEBUG
        // -PetaloAutoStartCapture → skip the guidance step when already
        // authorized so we can visually verify CaptureView's frame overlay
        // in one launch.
        if initial == .guidance,
           CommandLine.arguments.contains("-PetaloAutoStartCapture") {
            self._step = State(initialValue: .capture)
            return
        }
        #endif
        self._step = State(initialValue: initial)
    }

    enum Step { case requestingPermission, denied, guidance, capture, preview, done }

    var body: some View {
        ZStack {
            switch step {
            case .requestingPermission:
                permissionRequestView
            case .denied:
                deniedView
            case .guidance:
                PreCaptureGuidanceView(
                    angle: angle,
                    onStart: { step = .capture },
                    onCancel: { dismiss() }
                )
            case .capture:
                CaptureView(
                    angle: angle,
                    onCaptured: { image in
                        capturedImage = image
                        step = .preview
                    },
                    onCancel: { dismiss() }
                )
            case .preview:
                if let captured = capturedImage {
                    PreviewView(
                        image: captured,
                        onUse: { handleUse(image: captured) },
                        onRetake: {
                            capturedImage = nil
                            step = .capture
                        }
                    )
                } else {
                    ProgressView()
                }
            case .done:
                PhotoDoneView(
                    week: week,
                    onSeeTimeline: {
                        dismiss()
                        onSaved?()
                    },
                    onDone: {
                        dismiss()
                        onSaved?()
                    }
                )
            }
        }
        .preferredColorScheme(.light)
        .interactiveDismissDisabled(step == .capture || step == .preview)
    }

    // MARK: - Permission states

    /// Shown for a single frame while the system AVCapture prompt is up.
    private var permissionRequestView: some View {
        VStack(spacing: PetaloSpacing.lg) {
            ProgressView()
                .tint(PetaloColors.Quiet.accent)
            Text("Asking iOS for camera access…")
                .font(.system(.subheadline, design: .default))
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(PetaloColors.Bloom.cream.ignoresSafeArea())
        .task {
            AnalyticsService.shared.track(.permissionCameraRequested)
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            AnalyticsService.shared.track(.permissionCameraResult(granted: granted))
            await MainActor.run {
                step = granted ? .guidance : .denied
            }
        }
    }

    /// Calm error sheet per Flows §7.4 — *"Camera permission denied: show a
    /// Quiet sheet with one CTA 'Open Settings'."*
    private var deniedView: some View {
        VStack(spacing: PetaloSpacing.lg) {
            Spacer()
            PetalMark(size: 80, rotation: .degrees(-4)).opacity(0.75)
            VStack(spacing: PetaloSpacing.sm) {
                Text("Camera access is off.")
                    .font(PetaloTypography.Bloom.title(24))
                    .foregroundStyle(PetaloColors.Bloom.ink)
                    .multilineTextAlignment(.center)
                Text("Petalo only uses the camera for your weekly photo. Nothing leaves your iPhone. Turn it on in Settings to keep going.")
                    .font(.system(.body, design: .default))
                    .foregroundStyle(PetaloColors.Bloom.inkSoft)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, PetaloSpacing.lg)
            }
            Spacer()
            VStack(spacing: PetaloSpacing.sm) {
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Text("Open Settings")
                }
                .buttonStyle(.petaloPrimary)

                Button {
                    dismiss()
                } label: {
                    Text("Not now")
                }
                .buttonStyle(.petaloSecondary)
            }
            .padding(.horizontal, PetaloSpacing.md)
            .padding(.bottom, PetaloSpacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(PetaloColors.Bloom.cream.ignoresSafeArea())
    }

    // MARK: - Commit to SwiftData

    private func handleUse(image: UIImage) {
        let jpegData = encodeStrippingEXIF(image: image) ?? Data()
        guard !jpegData.isEmpty else {
            AnalyticsService.shared.capture(error: CaptureError.noPhotoData)
            dismiss()
            return
        }

        // Demote any previous "primary" photo for this (week, angle) so the
        // newest capture is what Timeline highlights as "latest".
        let descriptor = FetchDescriptor<PhotoAsset>()
        if let all = try? modelContext.fetch(descriptor) {
            for existing in all where existing.week == week && existing.angle == angle {
                existing.isPrimaryForWeekAngle = false
            }
        }

        let asset = PhotoAsset(
            week: week,
            angle: angle,
            captureDate: .now,
            isPrimaryForWeekAngle: true,
            imageData: jpegData
        )
        modelContext.insert(asset)
        try? modelContext.save()

        HapticEngine.shared.fire(.weeklyUnlock)
        AnalyticsService.shared.track(.photoKept(angle: angle))
        AnalyticsService.shared.track(.photoSessionCompleted(anglesCount: 1))

        step = .done
    }

    /// JPEG-encode the captured image stripping EXIF (Checklist P2-2). The
    /// front-camera image needs to be unmirrored too so the saved bytes
    /// match what the user previewed.
    private func encodeStrippingEXIF(image: UIImage) -> Data? {
        // Re-render through a context so we drop GPS / device metadata and
        // bake the user-visible orientation into the pixels.
        let normalized = normalizedOrientation(image)
        return normalized.jpegData(compressionQuality: 0.92)
    }

    private func normalizedOrientation(_ image: UIImage) -> UIImage {
        if image.imageOrientation == .up { return image }
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = image.scale
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: image.size, format: format)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
    }
}

// MARK: - Preview

#Preview("Coordinator (guidance default)") {
    PhotoCaptureCoordinator(week: 16, angle: .front)
        .modelContainer(PersistenceController.makeInMemoryContainer())
}

//
//  CaptureView.swift
//  Petalo — Features / PhotoCapture (S-PH-02)
//
//  Brand §11 + Flows §7.2. Silent shutter. Sage frame overlay at 40%, never
//  red, never shake. Captured image fades up over 400ms.
//

import SwiftUI
import AVFoundation

struct CaptureView: View {

    let angle: PhotoAngle
    let onCaptured: (UIImage) -> Void
    let onCancel: () -> Void

    @StateObject private var camera = CameraController()
    @State private var flashOverlay: Double = 0
    @State private var isCapturing = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            CameraPreviewLayer(session: camera.session)
                .ignoresSafeArea()

            // Sage outline (40% opacity, Brand §11). Overlay sizes the head
            // ellipse as a fraction of the full canvas so no extra padding
            // is needed — see SageFrameOverlay below for the geometry.
            SageFrameOverlay(angle: angle)

            // Soft full-bleed flash for the capture confirmation fade
            Color.white
                .ignoresSafeArea()
                .opacity(flashOverlay)
                .allowsHitTesting(false)

            VStack {
                Text(helperCopy)
                    .font(PetaloTypography.Quiet.body)
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(.top, PetaloSpacing.xl)

                Spacer()

                bottomBar
                    .padding(.bottom, PetaloSpacing.xl)
            }
        }
        .task {
            await camera.configure(initialFront: angle.defaultCameraIsFront)
            AnalyticsService.shared.track(.photoCaptureStarted(angle: angle))
        }
        .onDisappear { camera.stop() }
    }

    // MARK: - Bottom bar

    private var bottomBar: some View {
        HStack {
            Button("Cancel") { onCancel() }
                .foregroundStyle(.white)
                .frame(minWidth: 80, minHeight: 44)

            Spacer()

            Button(action: shutterTapped) {
                Circle()
                    .fill(PetaloColors.Quiet.accent)
                    .frame(width: 72, height: 72)
                    .overlay(
                        Circle().stroke(.white, lineWidth: 3).padding(4)
                    )
            }
            .accessibilityLabel("Take photo")
            .disabled(isCapturing)

            Spacer()

            Button {
                HapticEngine.shared.fire(.petalTapSecondary)
                camera.flipCamera()
            } label: {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel("Switch camera")
        }
        .padding(.horizontal, PetaloSpacing.lg)
    }

    private var helperCopy: String {
        switch angle {
        case .front:    return "Front of your head, hair parted naturally."
        case .hairline: return "Frame your hairline along the line."
        case .part:     return "Show your part — soft, natural light helps."
        case .crown:    return "Tilt your head so the crown faces the camera."
        }
    }

    // MARK: - Capture

    private func shutterTapped() {
        guard !isCapturing else { return }
        isCapturing = true
        HapticEngine.shared.fire(.photoCapture)
        Task {
            do {
                let image = try await camera.capture()
                AnalyticsService.shared.track(.photoCaptured(angle: angle, cameraIsFront: camera.isFrontCamera))
                withAnimation(.easeOut(duration: PetaloMotion.photoFadeDuration)) {
                    flashOverlay = 0.6
                }
                try? await Task.sleep(for: .milliseconds(180))
                withAnimation(.easeOut(duration: PetaloMotion.photoFadeDuration)) {
                    flashOverlay = 0
                }
                onCaptured(image)
            } catch {
                AnalyticsService.shared.capture(error: error)
                isCapturing = false
            }
        }
    }
}

/// Sage 40% outline overlay (Brand §11). One distinct shape per
/// angle so the user can tell at a glance which capture they're
/// about to take — and so the *result* photos are framed
/// consistently across weeks.
///
/// Shape vocabulary
/// ----------------
///   • `.front`    — head-shaped vertical oval, centered.
///   • `.hairline` — wide horizontal arc near the upper third
///                   ("frame your hairline along this curve").
///                   Replaces the earlier "head oval shifted up"
///                   which read identically to `.front` at a glance.
///   • `.part`     — narrow vertical capsule down the centre with
///                   two short scalp-strands flanking it.
///   • `.crown`    — wide horizontal oval at the top (the crown
///                   spirals from above, so this maps to "tilt
///                   forward, fill the oval").
///
/// Sizing: an iPhone at arm's length puts a face/head at roughly
/// 60% of the frame width and 50% of the frame height. All shapes
/// honour that envelope so the user's framing reflex carries over
/// even as the guide changes.
private struct SageFrameOverlay: View {
    let angle: PhotoAngle

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Path { path in
                    switch angle {
                    case .front:
                        path.addEllipse(in: headEllipseRect(in: geo.size, verticalBias: -0.04))

                    case .hairline:
                        // Horizontal arc bridging ~70% of the frame
                        // width, centred just below the upper third.
                        // The arc curves DOWN at the centre (like the
                        // natural widow's-peak / forehead shape) so
                        // the guide reads as "your hairline lives
                        // here" — clearly different from the head
                        // outline used for .front.
                        let arc = hairlineArcPath(in: geo.size)
                        path.addPath(arc)

                    case .part:
                        // Narrow vertical capsule down the centre +
                        // two short flanking strands so the guide
                        // doesn't read as a single lonely line.
                        let head = headEllipseRect(in: geo.size, verticalBias: -0.04)
                        let centerLine = CGRect(
                            x: head.midX - 2,
                            y: head.minY,
                            width: 4,
                            height: head.height * 0.62
                        )
                        path.addRoundedRect(in: centerLine,
                                            cornerSize: CGSize(width: 2, height: 2))
                        // Flanking strands — same length, ~14pt out.
                        for dx in [-14.0, 14.0] as [CGFloat] {
                            let strand = CGRect(
                                x: head.midX + dx - 1,
                                y: head.minY + head.height * 0.06,
                                width: 2,
                                height: head.height * 0.48
                            )
                            path.addRoundedRect(in: strand,
                                                cornerSize: CGSize(width: 1, height: 1))
                        }

                    case .crown:
                        path.addEllipse(in: crownEllipseRect(in: geo.size))
                    }
                }
                .stroke(PetaloColors.Quiet.sage.opacity(0.4),
                        style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            }
        }
    }

    /// Head-shaped vertical oval, ~60% wide × ~46% tall, centered with optional
    /// vertical bias (negative = up, positive = down) as a fraction of height.
    private func headEllipseRect(in size: CGSize, verticalBias: CGFloat) -> CGRect {
        let width = size.width * 0.60
        let height = size.height * 0.46
        let x = (size.width - width) / 2
        let y = (size.height - height) / 2 + size.height * verticalBias
        return CGRect(x: x, y: y, width: width, height: height)
    }

    private func crownEllipseRect(in size: CGSize) -> CGRect {
        let width = size.width * 0.70
        let height = size.height * 0.30
        let x = (size.width - width) / 2
        let y = (size.height - height) / 2 - size.height * 0.06
        return CGRect(x: x, y: y, width: width, height: height)
    }

    /// Horizontal hairline arc — left and right ends sit slightly
    /// higher than the centre so the curve drapes naturally where a
    /// hairline crosses the forehead. Quadratic Bezier through the
    /// midpoint gives a smooth single-stroke curve without anchor
    /// twitch.
    private func hairlineArcPath(in size: CGSize) -> Path {
        let width   = size.width * 0.70
        let leftX   = (size.width - width) / 2
        let rightX  = leftX + width
        let endY    = size.height * 0.34   // arc endpoints
        let dipY    = size.height * 0.42   // arc midpoint (drapes down)
        let midX    = size.width / 2

        var path = Path()
        path.move(to: CGPoint(x: leftX, y: endY))
        path.addQuadCurve(
            to: CGPoint(x: rightX, y: endY),
            control: CGPoint(x: midX, y: dipY)
        )
        return path
    }
}

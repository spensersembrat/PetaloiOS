//
//  CameraController.swift
//  Petalo — Features / PhotoCapture
//
//  Lightweight wrapper around AVCaptureSession for the photo capture screen
//  (S-PH-02). Owns the session, the preview layer, the photo output, and the
//  front/back swap. Silent shutter (Brand §11) and EXIF-strip on output
//  (Checklist P2-2).
//

import AVFoundation
import UIKit
import os

@MainActor
public final class CameraController: NSObject, ObservableObject {

    public let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let sessionQueue = DispatchQueue(label: "app.petalo.camera.session")
    private let logger = Logger(subsystem: "app.petalo", category: "camera")

    @Published public private(set) var isFrontCamera: Bool = true
    @Published public private(set) var lastCaptured: UIImage?

    private var captureContinuation: CheckedContinuation<UIImage, Error>?

    // MARK: - Configure

    public func configure(initialFront: Bool = true) async {
        isFrontCamera = initialFront
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            sessionQueue.async {
                self.session.beginConfiguration()
                self.session.sessionPreset = .photo

                self.applyInput(front: initialFront)

                if self.session.canAddOutput(self.output) {
                    self.session.addOutput(self.output)
                    // Must be raised *before* commit; settings.photoQualityPrioritization
                    // can never exceed this cap or the capture is rejected with
                    // "Capturing photo with prioritization higher than
                    // maxPhotoQualityPrioritization is not allowed."
                    self.output.maxPhotoQualityPrioritization = .quality
                }

                self.session.commitConfiguration()
                self.session.startRunning()
                continuation.resume()
            }
        }
    }

    public func stop() {
        sessionQueue.async {
            self.session.stopRunning()
        }
    }

    public func flipCamera() {
        let target = !isFrontCamera
        sessionQueue.async {
            self.session.beginConfiguration()
            self.session.inputs.forEach { self.session.removeInput($0) }
            self.applyInput(front: target)
            self.session.commitConfiguration()
            Task { @MainActor in self.isFrontCamera = target }
        }
    }

    private func applyInput(front: Bool) {
        let position: AVCaptureDevice.Position = front ? .front : .back
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera,
                                                   for: .video,
                                                   position: position)
                ?? AVCaptureDevice.default(for: .video) else {
            logger.error("CameraController: no camera available for \(String(describing: position), privacy: .public)")
            return
        }
        do {
            let input = try AVCaptureDeviceInput(device: device)
            if session.canAddInput(input) {
                session.addInput(input)
            }
        } catch {
            logger.error("CameraController: input error \(error.localizedDescription, privacy: .public)")
        }
    }

    // MARK: - Capture

    /// Silent capture. Returns the UIImage; the JPEG encode + EXIF strip
    /// happens later in `PhotoStore.save(...)`.
    public func capture() async throws -> UIImage {
        try await withCheckedThrowingContinuation { continuation in
            self.captureContinuation = continuation

            // Settings must be built fresh per capture (Apple docs) — reusing
            // an AVCapturePhotoSettings instance is undefined behavior. Explicit
            // JPEG format avoids the iOS-17 HEIC-by-default trap that bites
            // us on simulators and certain device families.
            let format: [String: Any] = [AVVideoCodecKey: AVVideoCodecType.jpeg]
            let settings = self.output.availablePhotoCodecTypes.contains(.jpeg)
                ? AVCapturePhotoSettings(format: format)
                : AVCapturePhotoSettings()
            settings.photoQualityPrioritization = .quality

            // capturePhoto MUST be dispatched on the session queue — calling
            // from a random global queue silently fails on physical devices
            // (the delegate is never invoked, so the continuation hangs and
            // the shutter button does nothing).
            sessionQueue.async {
                guard self.session.isRunning else {
                    Task { @MainActor in
                        self.captureContinuation?.resume(throwing: CaptureError.sessionNotRunning)
                        self.captureContinuation = nil
                    }
                    return
                }
                self.output.capturePhoto(with: settings, delegate: self)
            }
        }
    }
}

extension CameraController: AVCapturePhotoCaptureDelegate {
    nonisolated public func photoOutput(_ output: AVCapturePhotoOutput,
                                        didFinishProcessingPhoto photo: AVCapturePhoto,
                                        error: Error?) {
        Task { @MainActor in
            if let error {
                self.captureContinuation?.resume(throwing: error)
                self.captureContinuation = nil
                return
            }
            guard let data = photo.fileDataRepresentation(),
                  let image = UIImage(data: data) else {
                self.captureContinuation?.resume(throwing: CaptureError.noPhotoData)
                self.captureContinuation = nil
                return
            }
            self.lastCaptured = image
            self.captureContinuation?.resume(returning: image)
            self.captureContinuation = nil
        }
    }
}

public enum CaptureError: Error { case noPhotoData, sessionNotRunning }

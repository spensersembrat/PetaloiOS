//
//  CameraPreviewLayer.swift
//  Petalo — Features / PhotoCapture
//
//  UIViewRepresentable that hosts the AVCaptureVideoPreviewLayer for S-PH-02.
//

import SwiftUI
import AVFoundation

struct CameraPreviewLayer: UIViewRepresentable {

    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.session = session
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {
        uiView.session = session
    }

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

        var videoPreviewLayer: AVCaptureVideoPreviewLayer {
            // swiftlint:disable:next force_cast
            layer as! AVCaptureVideoPreviewLayer
        }

        var session: AVCaptureSession? {
            get { videoPreviewLayer.session }
            set {
                videoPreviewLayer.session = newValue
                videoPreviewLayer.videoGravity = .resizeAspectFill
            }
        }
    }
}

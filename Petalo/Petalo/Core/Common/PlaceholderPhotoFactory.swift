//
//  PlaceholderPhotoFactory.swift
//  Petalo — Core / Common
//
//  Ship-safe generator for the "PETALO PLACEHOLDER" stand-in photos used by:
//
//    • DebugSeeder        — synthetic timeline data behind `-PetaloSkipToTabs`
//    • ExampleTimelineCard — the "See an example" walkthrough on the Timeline
//      tab (visible to ALL users, not gated by DEBUG). Used so a brand-new
//      user can preview Compare + Scrub before they've banked their own
//      photos.
//
//  Why ship-safe (not `#if DEBUG`-gated)
//  ─────────────────────────────────────
//  The example card renders in production. Every placeholder bears an
//  unmistakable "PETALO PLACEHOLDER" wordmark up top so it can't be
//  mistaken for a real photo even if it leaks into a screenshot, ASO,
//  or App Store screenshot grab.
//
//  Output: 600 × 800 portrait JPEG (~80 KB). The phase-mapped wash drifts
//  cooler/sage at later weeks so consecutive thumbs visibly register a
//  "something changed" beat in Compare + Scrubber.
//

import Foundation
import UIKit

@MainActor
enum PlaceholderPhotoFactory {

    /// Renders a single placeholder JPEG for the given recovery week
    /// and angle. Produces stable output for the same `(week, angle)`
    /// pair so the example-card preview tiles match what the user
    /// will see when they tap into Compare / Scrubber.
    static func jpeg(week: Int, angle: PhotoAngle) -> Data {
        let size = CGSize(width: 600, height: 800)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let cg = ctx.cgContext

            // Background — vertical gradient that drifts cooler/sage at later
            // weeks (visible "recovery happening" hint between thumbs).
            let progress = min(1.0, max(0.0, Double(week) / 36.0))
            let top = UIColor(
                hue: CGFloat(0.04 + progress * 0.18),  // rose → pink → mint
                saturation: 0.22,
                brightness: 0.94,
                alpha: 1.0
            )
            let bottom = UIColor(
                hue: CGFloat(0.05 + progress * 0.20),
                saturation: 0.30,
                brightness: 0.78,
                alpha: 1.0
            )
            let colors = [top.cgColor, bottom.cgColor] as CFArray
            let space = CGColorSpaceCreateDeviceRGB()
            let gradient = CGGradient(colorsSpace: space, colors: colors, locations: [0, 1])!
            cg.drawLinearGradient(
                gradient,
                start: .zero,
                end: CGPoint(x: 0, y: size.height),
                options: []
            )

            // Soft "subject" silhouette — a rounded oval up top, suggesting head/shoulders.
            UIColor.white.withAlphaComponent(0.10).setFill()
            let head = CGRect(x: 150, y: 130, width: 300, height: 320)
            UIBezierPath(ovalIn: head).fill()
            let shoulders = UIBezierPath()
            shoulders.move(to: CGPoint(x: 90, y: 470))
            shoulders.addQuadCurve(to: CGPoint(x: 510, y: 470),
                                   controlPoint: CGPoint(x: 300, y: 340))
            shoulders.addLine(to: CGPoint(x: 540, y: 800))
            shoulders.addLine(to: CGPoint(x: 60, y: 800))
            shoulders.close()
            shoulders.fill()

            // "PETALO PLACEHOLDER" wordmark — non-negotiable so a stray
            // screenshot can't ever be mistaken for a real customer photo.
            let placeholder = NSAttributedString(
                string: "PETALO PLACEHOLDER",
                attributes: [
                    .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
                    .foregroundColor: UIColor.white.withAlphaComponent(0.75),
                    .kern: 1.5,
                ]
            )
            let pSize = placeholder.size()
            placeholder.draw(at: CGPoint(x: (size.width - pSize.width) / 2, y: 36))

            // Big week label, lower right corner.
            let weekText = NSAttributedString(
                string: "WK \(week)",
                attributes: [
                    .font: UIFont.systemFont(ofSize: 56, weight: .semibold),
                    .foregroundColor: UIColor.white.withAlphaComponent(0.95),
                    .kern: 1.0,
                ]
            )
            let wSize = weekText.size()
            weekText.draw(at: CGPoint(x: size.width - wSize.width - 28, y: size.height - wSize.height - 36))

            // Small angle chip, lower left.
            let chip = NSAttributedString(
                string: angle.rawValue.uppercased(),
                attributes: [
                    .font: UIFont.systemFont(ofSize: 11, weight: .semibold),
                    .foregroundColor: UIColor.white,
                    .kern: 1.0,
                ]
            )
            let cSize = chip.size()
            let chipRect = CGRect(x: 24, y: size.height - cSize.height - 44,
                                  width: cSize.width + 22, height: cSize.height + 12)
            UIColor.black.withAlphaComponent(0.22).setFill()
            UIBezierPath(roundedRect: chipRect, cornerRadius: chipRect.height / 2).fill()
            chip.draw(at: CGPoint(x: chipRect.minX + 11, y: chipRect.minY + 6))
        }

        return image.jpegData(compressionQuality: 0.85) ?? Data()
    }

    /// Synthetic example timeline — front-angle photos spanning weeks 1, 3,
    /// 6, 9, 12, 16. Spaced so the user feels both density (multiple weeks
    /// to scrub through) and elapsed-time (a meaningful gap between
    /// "earliest" and "latest" for Compare).
    ///
    /// Built once per call. Cache at the call site if you're calling on a
    /// hot path — each photo is a fresh 600×800 JPEG render.
    static func exampleTimeline() -> [PhotoAsset] {
        let weeks = [1, 3, 6, 9, 12, 16]
        let calendar = Calendar.current
        let now = Date.now
        // Anchor the most-recent example photo to "today" and back-date the
        // older ones by week so captureDate ordering is realistic — Scrubber
        // and Compare both sort on this.
        let latestWeek = weeks.last ?? 1
        return weeks.map { week in
            let weeksAgo = latestWeek - week
            let captureDate = calendar.date(byAdding: .day, value: -weeksAgo * 7, to: now) ?? now
            return PhotoAsset(
                week: week,
                angle: .front,
                captureDate: captureDate,
                imageData: jpeg(week: week, angle: .front)
            )
        }
    }
}

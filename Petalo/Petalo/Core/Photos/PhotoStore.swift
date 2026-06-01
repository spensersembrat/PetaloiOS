//
//  PhotoStore.swift
//  Petalo — Core / Photos
//
//  Source of truth: docs/TECHNICAL_ARCHITECTURE.md §3.3 + Flows §7.3.
//
//  Photo lifecycle:
//   1. AVFoundation captures a `UIImage`.
//   2. We strip EXIF (Checklist P2-2 — orientation only kept), encode as
//      JPEG at quality 0.92 (Tech §3.3 — never re-encode after this).
//   3. We persist a `PhotoAsset` whose `@Attribute(.externalStorage)` field
//      lets SwiftData write the bytes to disk under the app container and
//      replicate via CloudKit transparently when sync is on.
//   4. We cache the decoded image in an `NSCache` keyed by the asset's UUID
//      so the timeline grid scrolls without touching disk on every cell.
//
//  Photos NEVER leave the device through Petalo's wires (Tech §2.3).
//

import Foundation
import SwiftData
import UIKit
import os

public protocol PhotoStore: AnyObject {
    func save(image: UIImage, capturedAt: Date, angle: PhotoAngle, week: Int, in context: ModelContext) throws -> PhotoAsset
    func image(for asset: PhotoAsset) -> UIImage?
    func delete(_ asset: PhotoAsset, in context: ModelContext) throws
    func totalBytes(in context: ModelContext) -> Int64
}

public final class LocalPhotoStore: PhotoStore {

    public static let shared = LocalPhotoStore()

    private let cache = NSCache<NSUUID, UIImage>()
    private let logger = Logger(subsystem: "app.petalo", category: "photo")

    private init() {
        // Bounded cache — high-end iPhones can hit memory pressure when the
        // timeline grid pre-warms many cells. 80 MB is enough for a year
        // of weekly front-angle photos and decompresses lazily.
        cache.totalCostLimit = 80 * 1024 * 1024
    }

    // MARK: - Save

    public func save(
        image: UIImage,
        capturedAt: Date,
        angle: PhotoAngle,
        week: Int,
        in context: ModelContext
    ) throws -> PhotoAsset {
        guard let jpeg = jpegBytes(image: image) else {
            throw PhotoStoreError.encodeFailed
        }

        // Demote any previous "primary" for the same (week, angle) — Checklist P2-4.
        let weekValue = week
        let angleRaw = angle.rawValue
        let fetch = FetchDescriptor<PhotoAsset>(
            predicate: #Predicate { existing in
                existing.week == weekValue
                    && existing.angleRaw == angleRaw
                    && existing.isPrimaryForWeekAngle == true
            }
        )
        if let stale = try? context.fetch(fetch) {
            for previous in stale {
                previous.isPrimaryForWeekAngle = false
            }
        }

        let asset = PhotoAsset(
            week: week,
            angle: angle,
            captureDate: capturedAt,
            isPrimaryForWeekAngle: true,
            imageData: jpeg
        )
        context.insert(asset)
        try context.save()

        cache.setObject(image, forKey: asset.id as NSUUID, cost: jpeg.count)
        logger.info("PhotoStore: saved asset \(asset.id, privacy: .public) (\(jpeg.count) bytes)")
        return asset
    }

    // MARK: - Load

    public func image(for asset: PhotoAsset) -> UIImage? {
        if let cached = cache.object(forKey: asset.id as NSUUID) {
            return cached
        }
        guard let decoded = UIImage(data: asset.imageData) else { return nil }
        cache.setObject(decoded, forKey: asset.id as NSUUID, cost: asset.imageData.count)
        return decoded
    }

    // MARK: - Delete

    public func delete(_ asset: PhotoAsset, in context: ModelContext) throws {
        cache.removeObject(forKey: asset.id as NSUUID)
        context.delete(asset)
        try context.save()
    }

    // MARK: - Footprint

    public func totalBytes(in context: ModelContext) -> Int64 {
        let descriptor = FetchDescriptor<PhotoAsset>()
        let assets = (try? context.fetch(descriptor)) ?? []
        return assets.reduce(Int64(0)) { $0 + Int64($1.imageData.count) }
    }

    // MARK: - Helpers

    /// Encodes the image as JPEG quality 0.92 (Tech §3.3) AFTER stripping EXIF
    /// metadata except orientation (Checklist P2-2). We do this by round-tripping
    /// through a `CGImage` so the resulting CFData has no source EXIF dictionary.
    private func jpegBytes(image: UIImage) -> Data? {
        let normalized = image.normalizedOrientation()
        return normalized.jpegData(compressionQuality: 0.92)
    }
}

public enum PhotoStoreError: LocalizedError {
    case encodeFailed

    public var errorDescription: String? {
        switch self {
        case .encodeFailed: return "Petalo couldn't save that photo. Try again in a sec."
        }
    }
}

// MARK: - UIImage normalization

private extension UIImage {
    /// Re-renders the image with `.up` orientation so the JPEG bytes carry
    /// no orientation EXIF (Checklist P2-2 — we keep orientation visually
    /// correct, not as metadata).
    func normalizedOrientation() -> UIImage {
        guard imageOrientation != .up else { return self }
        let renderer = UIGraphicsImageRenderer(size: size, format: imageRendererFormat)
        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: size))
        }
    }
}

//
//  PhotoAsset.swift
//  Petalo — Domain
//
//  Weekly photo. Storage strategy is documented in
//  docs/TECHNICAL_ARCHITECTURE.md §3.3:
//
//   • `imageData` is annotated with `@Attribute(.externalStorage)` — SwiftData
//     writes the bytes to disk under the app container, keeps the model row
//     small, AND (critically) replicates them through CloudKit as a `CKAsset`
//     when iCloud sync is enabled. This means turning iCloud sync on later
//     auto-replicates existing photos with zero migration code.
//   • JPEG quality is 0.92. The bytes here are exactly what the camera
//     produced (with EXIF stripped per Checklist P2-2) — we never re-encode.
//
//  Photos are private to the user's iPhone (and the user's iCloud, if
//  enabled). They never leave the device through Petalo's wires.
//

import Foundation
import SwiftData

@Model
public final class PhotoAsset {

    /// Stable UUID; used as the in-memory cache key.
    @Attribute(.unique)
    public var id: UUID

    /// Week-of-recovery this photo belongs to. 1-indexed from the user's
    /// signup date (Checklist P2-4 — never from birth date, too clinical).
    public var week: Int

    public var angleRaw: String

    /// When the photo was taken.
    public var captureDate: Date

    /// Marks the most-recent photo for (week, angle) as the timeline primary
    /// (Checklist P2-4 — multiple photos per week/angle allowed).
    public var isPrimaryForWeekAngle: Bool

    /// Optional user note (S-TL-03).
    public var note: String?

    /// The bytes. External-storage attribute keeps the SQLite row small AND
    /// gets us CloudKit `CKAsset` replication for free when sync is on.
    @Attribute(.externalStorage)
    public var imageData: Data

    public init(
        id: UUID = UUID(),
        week: Int,
        angle: PhotoAngle,
        captureDate: Date,
        isPrimaryForWeekAngle: Bool = true,
        note: String? = nil,
        imageData: Data
    ) {
        self.id = id
        self.week = week
        self.angleRaw = angle.rawValue
        self.captureDate = captureDate
        self.isPrimaryForWeekAngle = isPrimaryForWeekAngle
        self.note = note
        self.imageData = imageData
    }

    public var angle: PhotoAngle {
        get { PhotoAngle(rawValue: angleRaw) ?? .front }
        set { angleRaw = newValue.rawValue }
    }
}

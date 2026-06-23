//
//  ScreenshotPhotoLoader.swift
//  Petalo — Core / Persistence
//
//  DEBUG-only. Loads real, founder-supplied photos that ship in the app
//  bundle so the Timeline / Compare / Scrubber surfaces can be pre-populated
//  for App Store screenshots WITHOUT walking the camera capture flow.
//
//  How to use
//  ──────────
//  Drop image files into `Petalo/ScreenshotPhotos/` (any location under the
//  Petalo app target works — Xcode's synchronized group flattens loose
//  resources into the bundle root at build time). Name each file:
//
//      tl-<angle>-<week>.<ext>
//
//  where <angle> is one of: front, hairline, part, crown   (defaults to
//  front if omitted), and <week> is the recovery week the photo represents.
//  The week is BOTH the sort key (within an angle) and the displayed week,
//  so you control the spread of each angle's arc purely by the filenames:
//
//      tl-front-16.jpg                       ← single "current" front shot
//      tl-hairline-01.png  tl-hairline-16.png ← scalp before → after
//
//  Photos are grouped by angle; within each angle the newest week is
//  anchored to "today" and earlier weeks are back-dated one week per step,
//  so Compare / Scrubber read as believable arcs. JPG, JPEG, PNG, and
//  HEIC/HEIF are all accepted.
//
//  When no `tl-` images are bundled, `DebugSeeder` falls back to the
//  synthetic "PETALO PLACEHOLDER" renderer, so nothing breaks if the folder
//  is empty.
//
//  ⚠️ These are demo assets. Keep them OUT of the production App Store binary
//  — delete the contents of `ScreenshotPhotos/` before archiving for release,
//  otherwise they add dead weight to the shipped bundle.
//

#if DEBUG

import Foundation

enum ScreenshotPhotoLoader {

    /// Only bundle resources whose filename starts with this are treated as
    /// timeline screenshot photos. Scopes the scan so we never sweep up the
    /// app icon, launch logo, or other bundled imagery — important because
    /// loose resources are flattened into the bundle root at build time.
    static let filenamePrefix = "tl-"

    private static let imageExtensions = ["jpg", "jpeg", "png", "heic", "heif"]

    struct LoadedPhoto {
        let angle: PhotoAngle
        /// Recovery week parsed from the filename (caption + ordering).
        let week: Int
        let data: Data
    }

    /// Timeline screenshot photos discovered in the app bundle. Returns an
    /// empty array when none are bundled. Caller groups by angle and anchors
    /// dates; ordering within an angle is by `week`.
    static func bundledPhotos() -> [LoadedPhoto] {
        // Scan both the bundle root (synchronized group → resources are
        // flattened) AND a `ScreenshotPhotos/` subdirectory (in case the
        // folder ever ships as a blue folder reference, which preserves
        // structure). Dedup by filename so we never double-count.
        var urls: [URL] = []
        for ext in imageExtensions {
            urls += Bundle.main.urls(forResourcesWithExtension: ext, subdirectory: nil) ?? []
            urls += Bundle.main.urls(forResourcesWithExtension: ext, subdirectory: "ScreenshotPhotos") ?? []
        }
        var seen = Set<String>()
        urls = urls.filter { seen.insert($0.lastPathComponent.lowercased()).inserted }

        let matches = urls.filter {
            $0.lastPathComponent.lowercased().hasPrefix(filenamePrefix)
        }

        #if DEBUG
        print("📸 [ScreenshotPhotoLoader] bundle=\(Bundle.main.bundlePath)")
        print("📸 [ScreenshotPhotoLoader] image urls found=\(urls.count), tl- matches=\(matches.count)")
        for m in matches { print("📸   match → \(m.lastPathComponent)") }
        #endif

        return matches.enumerated().compactMap { index, url in
            guard let data = try? Data(contentsOf: url), !data.isEmpty else { return nil }
            let tokens = url.deletingPathExtension()
                .lastPathComponent
                .lowercased()
                .split(separator: "-")
                .map(String.init)
            let angle = tokens.compactMap { PhotoAngle(rawValue: $0) }.first ?? .front
            // Fall back to positional ordering if no number is in the name.
            let week = tokens.compactMap(weekNumber(from:)).first ?? (index + 1)
            return LoadedPhoto(angle: angle, week: week, data: data)
        }
    }

    /// First contiguous run of digits in a token → the recovery week.
    /// "16" → 16, "wk04" → 4, "front" → nil.
    private static func weekNumber(from token: String) -> Int? {
        var digits = ""
        for ch in token {
            if ch.isNumber {
                digits.append(ch)
            } else if !digits.isEmpty {
                break
            }
        }
        return Int(digits)
    }
}

#endif

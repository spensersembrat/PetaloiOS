//
//  DebugSeeder.swift
//  Petalo — Core / Persistence
//
//  DEBUG-only data seeder for the `-PetaloSkipToTabs` launch path.
//  Generates a realistic-shaped data set so we can verify Timeline,
//  Compare, and Today against actual photos + shed logs without having
//  to walk through 16 onboarding screens + the camera flow.
//
//  SHIPS NOTHING. Every entry point is guarded by `#if DEBUG`. The synthetic
//  JPEGs are explicitly tagged "PETALO PLACEHOLDER" so they are unmistakable
//  if they ever leak into a screenshot used for marketing.
//

#if DEBUG

import Foundation
import SwiftData
import UIKit
import SwiftUI

@MainActor
enum DebugSeeder {

    /// Idempotent — only seeds if the corresponding entity is empty.
    static func seed(in context: ModelContext, profile: UserProfile) {
        seedShedLogs(in: context, profile: profile)
        seedPhotos(in: context, profile: profile)
    }

    /// Screenshot mode entrypoint — independent of `-PetaloSkipToTabs`.
    /// When real `tl-*` photos are bundled under `ScreenshotPhotos/`, (re)seed
    /// the timeline from them on every DEBUG launch so App Store screenshots
    /// are reproducible even for an entitled user who lands straight on Today
    /// (the launch arg is dropped when the app is relaunched by tapping its
    /// icon). No-op when no bundled photos are present, so ordinary debug runs
    /// are untouched.
    static func seedScreenshotPhotosIfPresent(in context: ModelContext) {
        guard !ScreenshotPhotoLoader.bundledPhotos().isEmpty else {
            print("🌱 [DebugSeeder] screenshot seed skipped — no bundled tl- photos")
            return
        }
        let profile: UserProfile
        if let existing = try? context.fetch(FetchDescriptor<UserProfile>()).first {
            profile = existing
        } else {
            let signup = Calendar.current.date(byAdding: .weekOfYear, value: -10, to: AppClock.now) ?? AppClock.now
            profile = UserProfile(
                firstName: "Spenser",
                signupDate: signup,
                weeksPostpartumAtSignup: 6,
                factors: [],
                hairTexture: .wavy,
                hairDensity: .medium,
                baselineShedScore: 3
            )
            context.insert(profile)
            try? context.save()
        }
        seedPhotos(in: context, profile: profile)
    }

    // MARK: - Shed logs

    private static func seedShedLogs(in context: ModelContext, profile: UserProfile) {
        let existing = try? context.fetch(FetchDescriptor<ShedLog>())
        guard (existing?.isEmpty ?? true) else { return }

        let calendar = Calendar.current
        // Anchor seeded logs to the virtual "today" so a QA session
        // that parked the clock +4 weeks into the future seeds data
        // ending at virtual today, not real today (which would leave
        // the chart and the picker out of sync).
        let today = calendar.startOfDay(for: AppClock.now)
        // ~80 days of logs. Real users won't log daily, so we punch ~25% holes
        // so the chart looks honest and the gap-handling code gets exercised.
        let dayCount = 80
        var rng = SeededRandom(seed: 42)
        for offset in 0..<dayCount {
            guard rng.nextDouble() > 0.25 else { continue }
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            // Shape: rises toward peak (around offset 40), then eases.
            let progress = 1.0 - Double(offset) / Double(dayCount)
            let bell = max(0.0, 1.0 - pow((progress - 0.55) * 2.2, 2))
            let shed = max(1, min(5, Int(2 + bell * 3 + rng.nextDouble() * 0.5)))
            // Binary symptoms co-vary with shedding severity (heavier
            // shed days are more likely to have stress/sleep flags),
            // with independent noise so the chips don't all flip on
            // the same day.
            let stress = (rng.nextDouble() < (0.2 + bell * 0.6))
            let sleep  = (rng.nextDouble() < (0.15 + bell * 0.5))
            let itch   = (rng.nextDouble() < (0.2 + bell * 0.4))
            context.insert(ShedLog(
                date: date,
                value: shed,
                itchActive: itch,
                stressActive: stress,
                sleepIssuesActive: sleep
            ))
        }
        try? context.save()
    }

    // MARK: - Photos

    private static func seedPhotos(in context: ModelContext, profile: UserProfile) {
        let now = AppClock.now
        let calendar = Calendar.current

        // Seed ONLY from real, founder-supplied photos bundled under
        // `ScreenshotPhotos/` (used to stage App Store screenshots). When the
        // newest set is present we (re)seed from it on every debug launch,
        // clearing any previously-seeded photos first so swapping the images
        // and re-running refreshes the timeline without deleting the app.
        //
        // When NO real photos are bundled this is a deliberate no-op — we no
        // longer generate the synthetic "PETALO PLACEHOLDER" set, so a debug
        // build never shows stand-in photos in the timeline grid. (The
        // production `ExampleTimelineCard` still uses `PlaceholderPhotoFactory`
        // for its on-demand, never-persisted preview — that's unaffected.)
        let bundled = ScreenshotPhotoLoader.bundledPhotos()
        guard !bundled.isEmpty else { return }

        if let existing = try? context.fetch(FetchDescriptor<PhotoAsset>()) {
            for photo in existing { context.delete(photo) }
        }
        for (angle, photos) in Dictionary(grouping: bundled, by: \.angle) {
            let sorted = photos.sorted { $0.week < $1.week }
            let latestWeek = sorted.last?.week ?? 1
            for photo in sorted {
                let weeksAgo = max(0, latestWeek - photo.week)
                let captureDate = calendar.date(byAdding: .day, value: -weeksAgo * 7, to: now) ?? now
                context.insert(PhotoAsset(
                    week: photo.week,
                    angle: angle,
                    captureDate: captureDate,
                    imageData: photo.data
                ))
            }
        }
        try? context.save()
    }
}

// MARK: - Seeded RNG for stable previews

private struct SeededRandom {
    private var state: UInt64
    init(seed: UInt64) { self.state = seed | 1 }

    mutating func nextDouble() -> Double {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return Double(state % 10_000) / 10_000.0
    }
}

#endif

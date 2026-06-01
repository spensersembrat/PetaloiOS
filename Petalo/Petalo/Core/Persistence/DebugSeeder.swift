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
        let existing = try? context.fetch(FetchDescriptor<PhotoAsset>())
        guard (existing?.isEmpty ?? true) else { return }

        // We have ~10 weeks since signup (per AppRouter debug profile).
        // Seed weeks 1...10 front-angle, plus a couple of hairline samples
        // to exercise the angle picker. Anchor on AppClock.now so seeded
        // captureDates end at virtual today.
        let now = AppClock.now
        let calendar = Calendar.current
        let currentWeek = profile.weeksPostpartumAtSignup +
            max(0, (calendar.dateComponents([.day], from: profile.signupDate, to: now).day ?? 0) / 7)

        let frontWeeks = Array(stride(from: max(1, currentWeek - 8), through: currentWeek, by: 1))
        for week in frontWeeks {
            let weeksAgo = currentWeek - week
            guard let captureDate = calendar.date(byAdding: .day, value: -weeksAgo * 7, to: now) else { continue }
            let data = PlaceholderPhotoFactory.jpeg(week: week, angle: .front)
            context.insert(PhotoAsset(
                week: week,
                angle: .front,
                captureDate: captureDate,
                imageData: data
            ))
        }

        // Two hairline samples (weeks currentWeek-4 and currentWeek-2).
        for offset in [4, 2] where currentWeek - offset >= 1 {
            let week = currentWeek - offset
            guard let captureDate = calendar.date(byAdding: .day, value: -offset * 7, to: now) else { continue }
            let data = PlaceholderPhotoFactory.jpeg(week: week, angle: .hairline)
            context.insert(PhotoAsset(
                week: week,
                angle: .hairline,
                captureDate: captureDate,
                imageData: data
            ))
        }

        try? context.save()
    }

    // The synthetic JPEG generator lives in `PlaceholderPhotoFactory`
    // (Core/Common) so both DebugSeeder (debug only) and the production
    // `ExampleTimelineCard` can share a single renderer + wordmark.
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

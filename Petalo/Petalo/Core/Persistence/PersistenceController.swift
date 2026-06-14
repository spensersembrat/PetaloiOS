//
//  PersistenceController.swift
//  Petalo — Core / Persistence
//
//  Source of truth: docs/TECHNICAL_ARCHITECTURE.md §2.3 (local-first contract)
//                  + §3.2 (sync model) + §16.6 (iCloud sync lifecycle).
//
//  Two configurations: in-memory (for previews + tests) and on-disk. The
//  on-disk container is wrapped so we can swap it at runtime when the user
//  toggles iCloud sync — the toggle re-creates the container with `.private`
//  vs. `.none` cloudKitDatabase, and the App Router shows a one-screen
//  "we're moving your data" notice (Tech §3.2).
//
//  CloudKit container identifier: `iCloud.com.sorallc.petalo` (matches the
//  com.sorallc.petalo bundle ID under the SORA LLC team). Xcode auto-registers
//  it under the team via automatic signing the first time the iCloud
//  capability is built. Until registered, iCloud sync fails silently (fine).
//

import Foundation
import SwiftData

@MainActor
public final class PersistenceController {

    public static let shared = PersistenceController()

    /// The CloudKit container ID Tech §3.2 declares. Founder owns registration
    /// (Checklist P1-2) — until that's done, .private storage will return errors
    /// the moment we try to write, hence the opt-in gate.
    public static let cloudContainerID = "iCloud.com.sorallc.petalo"

    public private(set) var container: ModelContainer

    // MARK: - Schema

    /// The single shared schema. Adding a new `@Model` type? Add it here.
    public static let schema = Schema([
        UserProfile.self,
        ShedLog.self,
        PhotoAsset.self,
        Milestone.self,
        PaywallSession.self,
    ])

    // MARK: - Init

    private init() {
        self.container = Self.buildContainer(iCloudSyncEnabled: false)
    }

    /// Re-creates the container with or without CloudKit sync. Called from
    /// Settings → Privacy & data → "Sync to your iCloud" (Tech §3.2).
    /// The caller is responsible for the one-screen "we're moving your data"
    /// notice while this completes.
    public func setICloudSync(enabled: Bool) {
        container = Self.buildContainer(iCloudSyncEnabled: enabled)
    }

    // MARK: - Builders

    private static func buildContainer(iCloudSyncEnabled: Bool) -> ModelContainer {
        let config: ModelConfiguration
        if iCloudSyncEnabled {
            // Tech §3.2 — user's *private* CloudKit DB. Petalo never holds a key.
            config = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                cloudKitDatabase: .private(cloudContainerID)
            )
        } else {
            config = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                cloudKitDatabase: .none
            )
        }

        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            // Local-first contract is load-bearing — if SwiftData fails to come up
            // we cannot operate. Crashing here is correct in DEBUG; in RELEASE
            // we'd want a Sentry breadcrumb + a single calm error screen, which
            // is wired separately.
            fatalError("Petalo: failed to build ModelContainer — \(error)")
        }
    }

    // MARK: - Preview / test container

    /// An in-memory container for SwiftUI previews and unit tests. Safe to
    /// mutate freely; nothing persists.
    public static func makeInMemoryContainer() -> ModelContainer {
        let config = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true,
            cloudKitDatabase: .none
        )
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Petalo: failed to build in-memory ModelContainer — \(error)")
        }
    }
}

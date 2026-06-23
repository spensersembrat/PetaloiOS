//
//  AnalyticsService.swift
//  Petalo — Core / Analytics
//
//  Source of truth: docs/TECHNICAL_ARCHITECTURE.md §8.
//
//  Two destinations:
//   • TelemetryDeck — privacy-first product analytics. Events aggregate on
//     device. No per-user timelines on the server. (Tech §8.2)
//   • Sentry        — crashes + perf transactions + breadcrumbs.
//                     `tracesSampleRate = 0.10`, crashes 100%. (Tech §8.1)
//
//  Identifier: one-way hashed install UUID (Tech §8.1 / §16.1) — never
//  Apple ID, never IDFA, never email.
//
//  KEYS REQUIRED — `TelemetryDeckAppID` + `SentryDSN` in Info.plist
//  (injected from .xcconfig). Until they land, configure() is a no-op.
//

import Foundation
import CryptoKit
import TelemetryDeck
import Sentry
import os
import Defaults

@MainActor
public final class AnalyticsService {

    public static let shared = AnalyticsService()

    private let logger = Logger(subsystem: "app.petalo", category: "analytics")
    private var telemetryConfigured = false
    private var sentryConfigured = false

    private init() {}

    // MARK: - Configure

    public func configure() {
        configureTelemetryDeck()
        configureSentry()
    }

    private func configureTelemetryDeck() {
        guard let appID = Bundle.main.object(forInfoDictionaryKey: "TelemetryDeckAppID") as? String,
              !appID.isEmpty, appID != "PLACEHOLDER"
        else {
            logger.notice("AnalyticsService: TelemetryDeck app ID missing; skipping.")
            return
        }
        let config = TelemetryDeck.Config(appID: appID)
        config.defaultUser = anonymousUserID()
        TelemetryDeck.initialize(config: config)
        telemetryConfigured = true
    }

    private func configureSentry() {
        guard let dsn = Bundle.main.object(forInfoDictionaryKey: "SentryDSN") as? String,
              !dsn.isEmpty, dsn != "PLACEHOLDER"
        else {
            logger.notice("AnalyticsService: Sentry DSN missing; skipping.")
            return
        }
        SentrySDK.start { options in
            options.dsn = dsn
            options.tracesSampleRate = 0.10
            options.attachStacktrace = true
            // Tech §8.1 breadcrumb hygiene: strip anything that smells like a
            // photo filename, an email, or an iCloud token before sending.
            options.beforeSend = { event in
                if let message = event.message?.formatted,
                   Self.containsSensitivePattern(message) {
                    return nil
                }
                return event
            }
        }
        SentrySDK.setUser(User(userId: anonymousUserID()))
        sentryConfigured = true
    }

    // MARK: - Event

    public func track(_ event: AnalyticsEvent) {
        logger.debug("analytics: \(event.name, privacy: .public) \(event.payload.description, privacy: .public)")

        // Tech §8.1 — every analytics event also drops a Sentry
        // breadcrumb so a future crash report carries the user-journey
        // trail for free. PII-safe by construction: event names are
        // a closed enum (AnalyticsEvent) and payloads are scrubbed
        // through `containsSensitivePattern` before being attached.
        autoBreadcrumb(for: event)

        guard telemetryConfigured else { return }
        TelemetryDeck.signal(event.name, parameters: event.payload)
    }

    /// Fan an analytics event out to Sentry as a breadcrumb. Never
    /// attaches a payload value that trips the PII guard.
    private func autoBreadcrumb(for event: AnalyticsEvent) {
        guard sentryConfigured else { return }

        let crumb = Breadcrumb()
        crumb.message = event.name
        crumb.category = "analytics"
        crumb.level = .info

        let safePayload = event.payload.filter { _, value in
            !Self.containsSensitivePattern(String(describing: value))
        }
        if !safePayload.isEmpty {
            crumb.data = safePayload
        }
        SentrySDK.addBreadcrumb(crumb)
    }

    // MARK: - Crash + breadcrumb

    public func breadcrumb(_ message: String, category: String = "app") {
        guard sentryConfigured else { return }
        guard !Self.containsSensitivePattern(message) else { return }

        let crumb = Breadcrumb()
        crumb.message = message
        crumb.category = category
        crumb.level = .info
        SentrySDK.addBreadcrumb(crumb)
    }

    public func capture(error: Error) {
        guard sentryConfigured else { return }
        SentrySDK.capture(error: error)
    }

    // MARK: - Anonymous identity (Tech §8.1)

    /// Returns the hashed install UUID. Stable across launches on the same
    /// install; regenerates on reinstall (which is the intended privacy
    /// behavior per Tech §16.1).
    private func anonymousUserID() -> String {
        if !Defaults[.installHashID].isEmpty {
            return Defaults[.installHashID]
        }
        let raw = UUID().uuidString
        let digest = SHA256.hash(data: Data(raw.utf8))
        let hex = digest.map { String(format: "%02x", $0) }.joined()
        Defaults[.installHashID] = hex
        return hex
    }

    // MARK: - PII guard

    /// Tech §8.1 `beforeSend` hook: strips photo filename patterns, mailto, iCloud tokens.
    nonisolated static func containsSensitivePattern(_ text: String) -> Bool {
        // wk{n}- photo filename, mailto:, anything containing "iCloud."
        if text.range(of: #"wk\d+-"#, options: .regularExpression) != nil { return true }
        if text.lowercased().contains("mailto:") { return true }
        if text.contains("iCloud.") { return true }
        return false
    }
}

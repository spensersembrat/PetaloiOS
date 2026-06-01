//
//  HapticEngine.swift
//  Petalo — Core / Haptics
//
//  Source of truth: docs/TECHNICAL_ARCHITECTURE.md §6.
//
//  All haptics MUST flow through this singleton so we can globally disable
//  them from Settings → Display → "Reduce haptics" and so an audit is one
//  file. No `.error`, no `.warning` — anywhere. Ever. (Brand §10, Tech §6.4.)
//
//  Engine lifecycle (Tech §6.4):
//   • Lazy start on first use.
//   • Restart on `stoppedHandler`.
//   • Battery cost negligible — the engine stays warm during a session.
//
//  Hardware fallback (Tech §6.5):
//   • `petal_tap` → `.soft` impact
//   • `petal_tap_secondary` → `.selection`
//   • everything else → `.selection` (least intrusive)
//

import Foundation
import CoreHaptics
import UIKit
import os
import Defaults

@MainActor
public final class HapticEngine {

    public static let shared = HapticEngine()

    private let logger = Logger(subsystem: "app.petalo", category: "haptics")
    private var engine: CHHapticEngine?
    private var supportsCoreHaptics: Bool {
        CHHapticEngine.capabilitiesForHardware().supportsHaptics
    }

    private init() {}

    // MARK: - Public

    /// Plays the named brand pattern, or silently no-ops if haptics are
    /// disabled, the hardware can't, or the AHAP file is missing.
    /// Audit: every haptic in the app routes through this method.
    public func fire(_ pattern: HapticPattern) {
        guard !Defaults[.reduceHapticsEnabled] else { return }

        guard supportsCoreHaptics else {
            playHardwareFallback(for: pattern)
            return
        }

        do {
            try startEngineIfNeeded()
            // Programmatic patterns (the v2 additions) construct their
            // CHHapticEvents inline; AHAP-backed patterns load their
            // events from the bundled file. Same public API for both.
            let chPattern: CHHapticPattern
            if let events = pattern.programmaticEvents {
                chPattern = try CHHapticPattern(events: events, parameters: [])
            } else {
                chPattern = try loadPattern(named: pattern.rawValue)
            }
            let player = try engine?.makePlayer(with: chPattern)
            try player?.start(atTime: 0)
        } catch {
            logger.error("HapticEngine: failed to play \(pattern.rawValue, privacy: .public). \(error.localizedDescription, privacy: .public)")
            playHardwareFallback(for: pattern)
        }
    }

    /// System `.selection` feedback — used by the picker wheel in S-OB-03.
    /// Per Tech §6.3 onboarding protocol — wheel value change is system
    /// `.selection`, not a Petalo pattern.
    public func selection() {
        guard !Defaults[.reduceHapticsEnabled] else { return }
        UISelectionFeedbackGenerator().selectionChanged()
    }

    // MARK: - Engine lifecycle

    private func startEngineIfNeeded() throws {
        if engine != nil { return }
        let engine = try CHHapticEngine()
        engine.isAutoShutdownEnabled = true
        engine.stoppedHandler = { [weak self] reason in
            self?.logger.notice("HapticEngine stopped — \(String(describing: reason), privacy: .public). Will restart on demand.")
            self?.engine = nil
        }
        engine.resetHandler = { [weak self] in
            self?.logger.notice("HapticEngine reset — restarting.")
            try? self?.engine?.start()
        }
        try engine.start()
        self.engine = engine
    }

    // MARK: - Pattern loading

    private func loadPattern(named name: String) throws -> CHHapticPattern {
        guard let url = Bundle.main.url(forResource: name, withExtension: "ahap"),
              let data = try? Data(contentsOf: url),
              let json = try JSONSerialization.jsonObject(with: data) as? [CHHapticPattern.Key.RawValue: Any]
        else {
            throw HapticEngineError.missingPatternFile(name)
        }
        let keyed = Dictionary(uniqueKeysWithValues: json.map { (CHHapticPattern.Key(rawValue: $0.key), $0.value) })
        return try CHHapticPattern(dictionary: keyed)
    }

    // MARK: - Fallback

    private func playHardwareFallback(for pattern: HapticPattern) {
        // Tech §6.5 — graceful degradation, signature is lost but nothing breaks.
        switch pattern {
        case .petalTap, .photoCapture, .petalBloom, .weeklyUnlock,
             .gentleComplete, .softInhale, .streakIgnite, .heartbeat,
             .loadingPayoff:
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        case .petalTapSecondary, .shedTick, .pillTick, .paywallWarn,
             .cascadeTick:
            UISelectionFeedbackGenerator().selectionChanged()
        case .pillSelect:
            // Slightly heftier than .selection so the option toggle
            // feels deliberate on non-Taptic hardware.
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .commitmentSeal:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
    }
}

enum HapticEngineError: LocalizedError {
    case missingPatternFile(String)

    var errorDescription: String? {
        switch self {
        case .missingPatternFile(let name):
            return "Missing AHAP pattern: \(name).ahap"
        }
    }
}

// MARK: - Defaults key

extension Defaults.Keys {
    /// Settings → Display → "Reduce haptics" (Tech §6.4).
    public static let reduceHapticsEnabled = Key<Bool>("petalo.haptics.reduce", default: false)
}

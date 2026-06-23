//
//  PaywallSession.swift
//  Petalo — Domain
//
//  Tech §3.1. One row per paywall presentation. Drives A/B analysis of
//  paywall position (Concept §7) without ever leaving the device beyond
//  aggregate TelemetryDeck events.
//

import Foundation
import SwiftData

@Model
public final class PaywallSession {

    @Attribute(.unique)
    public var id: UUID

    public var presentedAt: Date

    public var positionRaw: String
    /// The Superwall variant name. Free-form because Superwall remote-config owns it.
    public var variant: String?
    public var outcomeRaw: String

    public init(
        id: UUID = UUID(),
        presentedAt: Date = .now,
        position: PaywallPosition,
        variant: String? = nil,
        outcome: PaywallOutcome = .viewed
    ) {
        self.id = id
        self.presentedAt = presentedAt
        self.positionRaw = position.rawValue
        self.variant = variant
        self.outcomeRaw = outcome.rawValue
    }

    public var position: PaywallPosition {
        get { PaywallPosition(rawValue: positionRaw) ?? .postFirstPhoto }
        set { positionRaw = newValue.rawValue }
    }

    public var outcome: PaywallOutcome {
        get { PaywallOutcome(rawValue: outcomeRaw) ?? .viewed }
        set { outcomeRaw = newValue.rawValue }
    }
}

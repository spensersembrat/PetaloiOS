//
//  Milestone.swift
//  Petalo — Domain
//
//  Tech §3.1 + Flows §9.1. Six milestones, detected heuristically on
//  (weeksSinceBirth + photoCount). No CV in v1 (Flows Q3 / Concept §10).
//

import Foundation
import SwiftData

@Model
public final class Milestone {

    @Attribute(.unique)
    public var idRaw: String

    public var unlockedAt: Date?
    public var viewedAt: Date?
    public var comparedFromMilestone: Bool

    public init(
        id: MilestoneID,
        unlockedAt: Date? = nil,
        viewedAt: Date? = nil,
        comparedFromMilestone: Bool = false
    ) {
        self.idRaw = id.rawValue
        self.unlockedAt = unlockedAt
        self.viewedAt = viewedAt
        self.comparedFromMilestone = comparedFromMilestone
    }

    public var id: MilestoneID {
        MilestoneID(rawValue: idRaw) ?? .m1FirstPhoto
    }
}

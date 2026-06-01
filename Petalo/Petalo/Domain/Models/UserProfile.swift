//
//  UserProfile.swift
//  Petalo — Domain
//
//  Source of truth: docs/TECHNICAL_ARCHITECTURE.md §3.1.
//  Singleton row per device — represents the local user (no Petalo account, Tech §16.1).
//

import Foundation
import SwiftData

@Model
public final class UserProfile {

    // MARK: - Identity / lifecycle

    /// User's first name as entered in onboarding S-OB-02 (Name step).
    /// Optional — older installs and skip-friendly UX. When present, it
    /// powers personalized headlines (Plan Made, Recovery Date, Today's
    /// "Good morning, …" greeting). Stored verbatim, never broadcast in
    /// analytics (Tech §8.3 — no PII).
    public var firstName: String?

    /// Date the user completed onboarding. Anchors week-1 numbering (Checklist P2-4).
    public var signupDate: Date

    /// Weeks postpartum at onboarding (S-OB-03). 0...104.
    public var weeksPostpartumAtSignup: Int

    // MARK: - Quiz answers (S-OB-04 / 05 / 06)

    /// Stored as a comma-separated list of `Factor.rawValue` because SwiftData's
    /// array-of-enum support is fragile across migrations. Use `factors`/`setFactors`.
    @Attribute(originalName: "factorsRaw")
    public var factorsRaw: String

    public var hairTextureRaw: String?
    public var hairDensityRaw: String?

    /// Baseline 1...5 self-assessment from S-OB-06.
    public var baselineShedScore: Int

    // MARK: - Preferences

    public var calmModeEnabled: Bool
    /// Comma-separated `PhotoAngle.rawValue` list — the angles she opts into.
    /// Defaults to `["front"]` per Flows §7.2 + P2-2.
    public var preferredPhotoAnglesRaw: String

    // MARK: - Onboarding v2 — extended quiz answers (Prayer-Lock pass)
    //
    // All comma-encoded for SwiftData migration safety. Property-level
    // defaults are MANDATORY here, not optional: when SwiftData
    // (especially the CloudKit-backed configuration) migrates an
    // existing store onto a schema that gained new non-optional
    // properties, it needs a default to backfill the existing row.
    // Without these defaults the container fails to load with
    // `loadIssueModelContainer`. Mirrored back in payoff screens
    // (PlanMadeScreen, ExpectedRecoveryDate) and used by
    // `CommitmentCopy` to vary in-app phrasing.

    public var affectingFactorsRaw: String = ""
    public var goalsRaw: String = ""
    public var strugglesRaw: String = ""
    /// One of CommitmentLevel.rawValue. Nil before S-OB-K2 is answered.
    public var commitmentLevelRaw: String?

    // MARK: - Init

    public init(
        firstName: String? = nil,
        signupDate: Date = .now,
        weeksPostpartumAtSignup: Int = 16,
        factors: [Factor] = [],
        hairTexture: HairTexture? = nil,
        hairDensity: HairDensity? = nil,
        baselineShedScore: Int = 3,
        calmModeEnabled: Bool = false,
        preferredPhotoAngles: [PhotoAngle] = [.front],
        affectingFactors: [AffectingFactor] = [],
        goals: [Goal] = [],
        struggles: [Struggle] = [],
        commitmentLevel: CommitmentLevel? = nil
    ) {
        self.firstName = firstName
        self.signupDate = signupDate
        self.weeksPostpartumAtSignup = weeksPostpartumAtSignup
        self.factorsRaw = factors.map(\.rawValue).joined(separator: ",")
        self.hairTextureRaw = hairTexture?.rawValue
        self.hairDensityRaw = hairDensity?.rawValue
        self.baselineShedScore = baselineShedScore
        self.calmModeEnabled = calmModeEnabled
        self.preferredPhotoAnglesRaw = preferredPhotoAngles.map(\.rawValue).joined(separator: ",")
        self.affectingFactorsRaw = affectingFactors.map(\.rawValue).joined(separator: ",")
        self.goalsRaw = goals.map(\.rawValue).joined(separator: ",")
        self.strugglesRaw = struggles.map(\.rawValue).joined(separator: ",")
        self.commitmentLevelRaw = commitmentLevel?.rawValue
    }

    // MARK: - Convenience accessors

    public var factors: [Factor] {
        get { factorsRaw.split(separator: ",").compactMap { Factor(rawValue: String($0)) } }
        set { factorsRaw = newValue.map(\.rawValue).joined(separator: ",") }
    }

    public var hairTexture: HairTexture? {
        get { hairTextureRaw.flatMap(HairTexture.init(rawValue:)) }
        set { hairTextureRaw = newValue?.rawValue }
    }

    public var hairDensity: HairDensity? {
        get { hairDensityRaw.flatMap(HairDensity.init(rawValue:)) }
        set { hairDensityRaw = newValue?.rawValue }
    }

    public var preferredPhotoAngles: [PhotoAngle] {
        get { preferredPhotoAnglesRaw.split(separator: ",").compactMap { PhotoAngle(rawValue: String($0)) } }
        set { preferredPhotoAnglesRaw = newValue.map(\.rawValue).joined(separator: ",") }
    }

    public var affectingFactors: [AffectingFactor] {
        get { affectingFactorsRaw.split(separator: ",").compactMap { AffectingFactor(rawValue: String($0)) } }
        set { affectingFactorsRaw = newValue.map(\.rawValue).joined(separator: ",") }
    }

    public var goals: [Goal] {
        get { goalsRaw.split(separator: ",").compactMap { Goal(rawValue: String($0)) } }
        set { goalsRaw = newValue.map(\.rawValue).joined(separator: ",") }
    }

    public var struggles: [Struggle] {
        get { strugglesRaw.split(separator: ",").compactMap { Struggle(rawValue: String($0)) } }
        set { strugglesRaw = newValue.map(\.rawValue).joined(separator: ",") }
    }

    public var commitmentLevel: CommitmentLevel? {
        get { commitmentLevelRaw.flatMap(CommitmentLevel.init(rawValue:)) }
        set { commitmentLevelRaw = newValue?.rawValue }
    }
}

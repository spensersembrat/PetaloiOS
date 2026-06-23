//
//  Enums.swift
//  Petalo — Domain
//
//  Shared domain enums. Codable so they round-trip cleanly through SwiftData.
//

import Foundation

// MARK: - Onboarding inputs (Flows §4)

/// Contributing factors the user can self-identify (S-OB-04, Flows §4.2 + Checklist P0-1).
public enum Factor: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case breastfeeding
    case troubleSleeping
    case highStress
    case ironOrVitaminDLow
    case thyroid
    case secondOrLaterBaby

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .breastfeeding:       return "Breastfeeding"
        case .troubleSleeping:     return "Trouble sleeping"
        case .highStress:          return "High stress"
        case .ironOrVitaminDLow:   return "Iron or Vitamin D low in past labs"
        case .thyroid:             return "Thyroid condition (current or past)"
        case .secondOrLaterBaby:   return "Second-or-later baby"
        }
    }
}

public enum HairTexture: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case straight, wavy, curly, coily

    public var id: String { rawValue }
    public var label: String { rawValue.capitalized }
}

public enum HairDensity: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case fine, medium, thick

    public var id: String { rawValue }
    public var label: String { rawValue.capitalized }
}

// MARK: - Photo capture (Flows §7 + Checklist P2-2)

public enum PhotoAngle: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case front, hairline, part, crown

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .front:    return "Front of head"
        case .hairline: return "Hairline"
        case .part:     return "Part"
        case .crown:    return "Crown"
        }
    }

    /// Default camera for this angle (Checklist P2-2).
    public var defaultCameraIsFront: Bool {
        switch self {
        case .front, .part: return true
        case .hairline, .crown: return false
        }
    }
}

// MARK: - Milestones (Flows §9.1)

public enum MilestoneID: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case m1FirstPhoto
    case m2OneWeekDown
    case m3MonthOfYou
    case m4PastThePeak
    case m5SlowingDown
    case m6ComingBack

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .m1FirstPhoto:    return "You started."
        case .m2OneWeekDown:   return "One week down."
        case .m3MonthOfYou:    return "A month of you."
        case .m4PastThePeak:   return "You're past the peak."
        case .m5SlowingDown:   return "It's slowing down."
        case .m6ComingBack:    return "It's coming back."
        }
    }
}

// MARK: - Paywall (Tech §3.1 PaywallSession + Tech §7.3)

public enum PaywallPosition: String, Codable, Hashable, Sendable {
    case postQuiz
    case postFirstPhoto
    case softKillRelaunch
    case resubscribe
}

public enum PaywallOutcome: String, Codable, Hashable, Sendable {
    case viewed
    case dismissed
    case trialStarted
    case purchased
    case restored
}

// MARK: - Onboarding v2 quiz extensions (Prayer-Lock-modeled flow)
//
// Three new multi-select quiz axes added in the v2 pass to extract more
// emotional and behavioural signal early. Persisted on UserProfile so we
// can mirror them back in plan/payoff screens and cohort analytics.

/// How shedding is affecting the user emotionally right now. Asked
/// post-weeks-postpartum to extract vulnerability before the rest of the
/// quiz. None required.
public enum AffectingFactor: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case avoidingMirrors
    case hidingFromPartner
    case worriedItWontStop
    case cryingInTheShower
    case justCuriousAboutTimeline
    case other

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .avoidingMirrors:           return "Avoiding mirrors"
        case .hidingFromPartner:         return "Hiding it from my partner"
        case .worriedItWontStop:         return "Worried it won't stop"
        case .cryingInTheShower:         return "Crying in the shower"
        case .justCuriousAboutTimeline:  return "Just curious about timeline"
        case .other:                     return "Something else"
        }
    }
}

/// Goals the user wants Petalo to help with. Mirrored in PlanMadeScreen
/// so the plan summary reflects the user's own stated outcomes.
public enum Goal: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case proofRegrowing
    case planIcanFollow
    case stopCatastrophizing
    case comparePhotos
    case understandNormal

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .proofRegrowing:        return "Proof my hair is regrowing"
        case .planIcanFollow:        return "A plan I can follow"
        case .stopCatastrophizing:   return "To stop catastrophizing"
        case .comparePhotos:         return "Compare photos over time"
        case .understandNormal:      return "Understand what's normal"
        }
    }
}

/// Friction the user has run into before. Used to pre-empt churn copy
/// and to A/B reminder cadence per cohort.
public enum Struggle: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case neverThoughtTo
    case forgotEveryWeek
    case feltVain
    case didntKnowWhat
    case feltTooBig

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .neverThoughtTo:    return "Never thought to start"
        case .forgotEveryWeek:   return "Forgot every week"
        case .feltVain:          return "Photos felt vain"
        case .didntKnowWhat:     return "Didn't know what to look for"
        case .feltTooBig:        return "Felt bigger than I could see alone"
        }
    }
}

/// The user's self-declared commitment level. Drives in-app copy
/// variants (greetings, milestone CTAs, miss-day nudges) via
/// `CommitmentCopy`. Not gating; everyone gets the full app.
public enum CommitmentLevel: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    /// Most enthusiastic. App speaks in change/transformation language.
    case seeChange
    /// Measured. App speaks in trial language.
    case fourWeeks
    /// Fully committed. App speaks in plan language.
    case twelveWeeks

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .seeChange:    return "I want to see real change"
        case .fourWeeks:    return "I'm willing to try for 4 weeks"
        case .twelveWeeks:  return "I'm here for the full 12 weeks"
        }
    }

    public var shortLabel: String {
        switch self {
        case .seeChange:    return "Change"
        case .fourWeeks:    return "4 weeks"
        case .twelveWeeks:  return "12 weeks"
        }
    }
}

// MARK: - Optional daily-log context (S-LOG-02)

public enum SleepRating: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case well, okay, rough
    public var id: String { rawValue }
}

public enum StressRating: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case calm, manageable, high
    public var id: String { rawValue }
}

public enum MoodRating: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case good, neutral, low
    public var id: String { rawValue }
}

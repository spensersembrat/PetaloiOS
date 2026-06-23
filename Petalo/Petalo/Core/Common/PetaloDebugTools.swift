//
//  PetaloDebugTools.swift
//  Petalo — Core / Common
//
//  Master switch for in-app debug affordances (skip-to-paywall, skip
//  paywall, Settings → Time travel). Kept off by default so day-to-day
//  debug runs and TestFlight builds stay clean. Flip `showsInAppControls`
//  to `true` locally when you need the shortcuts back.
//

import Foundation

enum PetaloDebugTools {

    #if DEBUG
    /// When false (default), all visible debug UI is hidden even in DEBUG builds.
    static let showsInAppControls = false
    #else
    static let showsInAppControls = false
    #endif
}

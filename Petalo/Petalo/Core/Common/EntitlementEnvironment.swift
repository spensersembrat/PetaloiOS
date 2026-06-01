//
//  EntitlementEnvironment.swift
//  Petalo — Core / Common
//
//  Tech §7.4 — every SwiftUI view that reads entitlement should do so via
//  `@Environment(\.hasActiveEntitlement)`. That way previews can override it
//  easily and tests can ship a constant.
//

import SwiftUI

private struct HasActiveEntitlementKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

public extension EnvironmentValues {
    var hasActiveEntitlement: Bool {
        get { self[HasActiveEntitlementKey.self] }
        set { self[HasActiveEntitlementKey.self] = newValue }
    }
}

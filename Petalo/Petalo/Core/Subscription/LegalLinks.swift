//
//  LegalLinks.swift
//  Petalo — Core / Subscription
//
//  Single source of truth for the Privacy Policy + Terms of Service URLs
//  the paywall (and any other surface that needs them) renders. Apple's
//  App Store Review Guidelines §3.1.2(a) require auto-renewable
//  subscription UI to include a *functional* link to both — TestFlight
//  builds with placeholder/missing links are a common rejection cause.
//
//  Implementation notes
//  --------------------
//  • URLs live here (not inline at call sites) so a domain change is a
//    single-file edit, and so they can be A/B'd or remote-configured
//    later without hunting through view files.
//  • In DEBUG, the Sentry breadcrumb on `open(_:)` makes it obvious
//    in the device log when a legal link is tapped — useful when QA
//    tests the paywall and wants to verify the right URL fires.
//  • Privacy + Terms are published on the brand site
//    (soracreatives.com/petalo/*.html) and link out from the paywall
//    footer + Settings. Update the hosts below if the legal pages move.
//

import Foundation
import UIKit

enum LegalLinks {

    /// Privacy Policy — Apple App Store Review §3.1.2(a) requirement.
    static let privacyPolicy: URL = {
        URL(string: "https://soracreatives.com/petalo/privacy.html")!
    }()

    /// Terms of Service / EULA — Apple App Store Review §3.1.2(a)
    /// requirement. If the founder hasn't published a custom EULA,
    /// Apple's standard EULA at
    /// https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
    /// is also acceptable; updating the URL here is a one-line change.
    static let termsOfService: URL = {
        URL(string: "https://soracreatives.com/petalo/terms.html")!
    }()

    /// Marketing / support landing page. Linked from paywall footer
    /// + Settings → About so the user always has a way out of the app
    /// into a human-readable explanation of what they bought.
    static let support: URL = {
        URL(string: "https://petalo.app/support")!
    }()

    // MARK: - Opening

    /// Open one of the legal URLs in the system browser. Routes through
    /// `UIApplication.open(_:)` so the user lands in Safari with the
    /// back-to-Petalo affordance, rather than an in-app SafariViewController
    /// (which would steal navigation focus from the paywall).
    @MainActor
    static func open(_ url: URL) {
        AnalyticsService.shared.breadcrumb(
            "Legal link tapped: \(url.host ?? url.absoluteString)",
            category: "legal"
        )
        UIApplication.shared.open(url)
    }
}

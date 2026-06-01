//
//  EmphasizedText.swift
//  Petalo — Core / Common
//
//  Tiny Markdown-ish helper for the QUITTR-style mixed-weight body lines:
//
//      "Most women in your situation start to see **regrowth around month 6–8**."
//
//  Renders `**bold**` spans in `.semibold` while leaving the rest of the
//  string at the base weight. Built on SwiftUI AttributedString so it stays
//  Dynamic-Type aware and accessible.
//
//  Use it everywhere an onboarding screen needs to put weight on a single
//  phrase. Anything fancier (links, multiple emphasis levels) should still
//  use `.init(markdown:)` directly.
//

import SwiftUI

enum EmphasizedText {

    /// Builds an AttributedString from a string with `**bold**` spans.
    /// Body weight = `.regular`, bold span weight = `.semibold` (Brand §5).
    static func attributed(_ source: String) -> AttributedString {
        // Swift's built-in markdown parser handles `**bold**` and tags those
        // runs with `inlinePresentationIntent: .stronglyEmphasized`. SwiftUI's
        // `Text(_:)` honors that intent against whatever host font is set via
        // `.font(...)` — so we deliberately do NOT set a per-run font here.
        // That keeps Fraunces titles and SF Pro body copy bold-on-their-own
        // ramp instead of collapsing to system body.
        if let parsed = try? AttributedString(
            markdown: source,
            options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        ) {
            return parsed
        }
        return AttributedString(source)
    }
}

/// Convenience: `EmphasizedBody("Most stabilize **around month 6–8**.")`
/// Same call site as `Text`, picks up surrounding `.font` / `.foregroundStyle`.
struct EmphasizedBody: View {
    let source: String
    init(_ source: String) { self.source = source }

    var body: some View {
        Text(EmphasizedText.attributed(source))
    }
}

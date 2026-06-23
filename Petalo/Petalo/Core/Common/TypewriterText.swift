//
//  TypewriterText.swift
//  Petalo — Core / Common
//
//  Single-shot typewriter-style reveal for one emotional line per
//  onboarding screen. **Use sparingly.** A typewriter on every body of
//  copy gets annoying fast; reserved for screens where the words
//  themselves are the moment (HonestPrimerScreen, the "we hear you"
//  beat). Brand §11 — words are the brand, the motion should serve the
//  words, not the other way around.
//
//  Renders the markdown-with-bold through EmphasizedText so the same
//  source string we use everywhere else continues to honour `**bold**`
//  emphasis as the characters arrive.
//
//  Animation: 32ms per visible character (≈ 31 cps). Faster than
//  cinematic typewriters (which feel slow on a phone) but slow enough
//  that the eye registers the cadence.
//
//  Accessibility:
//   • The animation is skipped under Reduce Motion.
//   • VoiceOver reads the full string immediately — we never hide
//     characters from the accessibility tree.
//
//  Haptics:
//   • A `petalTapSecondary` (intensity 0.30) transient fires when
//     each *new word* begins. Originally we used `cascadeTick`
//     (0.22) but feedback was that the per-word pulse barely
//     registered against the screen-fade ambience; bumping to the
//     secondary-tap level still sits below the primary button tap
//     (0.45) so the action hierarchy stays legible, but is clearly
//     felt as the line composes itself.
//   • Per-word, not per-character: at 31 cps a per-character tick
//     would saturate the haptic engine and read as a buzz, not a
//     typewriter. The wrist gets a clean pulse every 4–6 characters.
//   • Skipped under Reduce Motion alongside the visual reveal.
//

import SwiftUI

public struct TypewriterText: View {

    /// Markdown-with-bold source. We typewrite the underlying plain
    /// characters but render the *visible* prefix via EmphasizedText so
    /// the bold styling lands the moment each bold range completes.
    public let source: String
    public let font: Font
    public let color: Color
    public let multilineAlignment: TextAlignment
    /// Seconds-per-character. Defaults to 0.032 (31 cps).
    public let charDelay: Double
    /// Pause before typing starts. Lets the screen settle in.
    public let leadingDelay: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var visibleCount: Int = 0

    public init(
        _ source: String,
        font: Font,
        color: Color,
        multilineAlignment: TextAlignment = .center,
        charDelay: Double = 0.032,
        leadingDelay: Double = 0.18
    ) {
        self.source = source
        self.font = font
        self.color = color
        self.multilineAlignment = multilineAlignment
        self.charDelay = charDelay
        self.leadingDelay = leadingDelay
    }

    public var body: some View {
        // We slice on a stable Array(source) so multibyte characters
        // (which Petalo's copy avoids, but a translator might add) get
        // counted as units, not as UTF-16 code units.
        let chars = Array(source)
        let count = min(visibleCount, chars.count)
        let visibleSlice = String(chars.prefix(count))

        Text(EmphasizedText.attributed(visibleSlice))
            .font(font)
            .foregroundStyle(color)
            .multilineTextAlignment(multilineAlignment)
            .accessibilityLabel(source) // VO reads the full line
            .task { await reveal(totalCount: chars.count) }
    }

    private func reveal(totalCount: Int) async {
        if reduceMotion {
            visibleCount = totalCount
            return
        }
        let chars = Array(source)
        try? await Task.sleep(nanoseconds: UInt64(leadingDelay * 1_000_000_000))
        for i in 1...totalCount {
            visibleCount = i
            // Word-onset detection: fire a tick the moment we render
            // the first character of a new word. The "first character"
            // condition is `i == 1` OR the previous character was a
            // word-separating whitespace. This naturally also fires on
            // the FIRST word so the user gets immediate haptic
            // confirmation that something is happening.
            let isFirstChar = (i == 1)
            let isWordStart: Bool
            if isFirstChar {
                isWordStart = !chars[0].isWhitespace
            } else {
                let prev = chars[i - 2]
                let curr = chars[i - 1]
                isWordStart = prev.isWhitespace && !curr.isWhitespace
            }
            if isWordStart {
                HapticEngine.shared.fire(.petalTapSecondary)
            }
            try? await Task.sleep(nanoseconds: UInt64(charDelay * 1_000_000_000))
        }
    }
}

//
//  CardEntrance.swift
//  Petalo — Core / Common
//
//  Subtle cascade-in for cards on the main tab surfaces (Today,
//  Timeline, Learn, Recovery). Tuned distinctly from the onboarding
//  `staggeredAppear`:
//
//   • **No haptic.** Tab views are passive surfaces — the user
//     opened the tab to look at content, not to be felt by it.
//     Per-card haptics on every tab switch would read as buzz.
//   • **Calmer spring** (response 0.55, damping 0.92) — the cards
//     should "settle" into place, not bounce.
//   • **Slightly larger offset** (14pt) — adds a felt downward
//     drift so the eye knows the card is *arriving*, not just
//     resolving from a placeholder.
//   • **50ms step** — onboarding uses 70ms because each row is its
//     own beat. Tab views show 4–8 cards at once; at 70ms the last
//     card would land 560ms after the first, which reads as slow.
//     50ms × 6 cards = 300ms total cascade, which is the sweet
//     spot for "the screen is alive but not preening."
//   • **Stagger capped at 6.** Anything beyond #6 lands at the
//     same time as #6, so a long Learn list doesn't make the user
//     wait for card #12 to crawl in. The effect's purpose is to
//     greet, not to gate.
//
//  Usage:
//
//      VStack {
//          HeroCard().cardEntrance(index: 0)
//          MetricsCard().cardEntrance(index: 1)
//          NudgeCard().cardEntrance(index: 2)
//      }
//

import SwiftUI

public enum CardEntranceTiming {
    public static let stepInterval: TimeInterval = 0.05
    public static let springResponse: Double = 0.55
    public static let springDamping: Double = 0.92
    public static let offsetY: CGFloat = 14
    /// Hard cap on the stagger ladder. Beyond this, every card lands
    /// at the same moment as card #(cap), so long lists greet the
    /// user in ~300ms regardless of how many items they have.
    public static let maxStaggerIndex: Int = 6
}

private struct CardEntranceModifier: ViewModifier {
    let index: Int

    @State private var visible = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : CardEntranceTiming.offsetY)
            .onAppear {
                // Reduce Motion: skip the cascade entirely; the cards
                // appear at full opacity with no drift. Honors the
                // system setting without us having to gate the call
                // sites individually.
                if reduceMotion {
                    visible = true
                    return
                }
                let cappedIndex = min(index, CardEntranceTiming.maxStaggerIndex)
                let delay = Double(cappedIndex) * CardEntranceTiming.stepInterval
                withAnimation(
                    .spring(
                        response: CardEntranceTiming.springResponse,
                        dampingFraction: CardEntranceTiming.springDamping
                    )
                    .delay(delay)
                ) {
                    visible = true
                }
            }
    }
}

public extension View {
    /// Cascades this card into view with a ~50ms-per-index delay, a
    /// gentle settle from 14pt below, and full opacity fade-up.
    /// Honors Reduce Motion (skips the cascade).
    ///
    /// Use for the top-level cards of a tab surface so the first
    /// impression on tab open is "alive, settling" rather than
    /// "snapped open." Do not nest or apply to grids of cells —
    /// the cascade is meant for 3–8 hero cards, not 30 photo tiles.
    func cardEntrance(index: Int) -> some View {
        modifier(CardEntranceModifier(index: index))
    }
}

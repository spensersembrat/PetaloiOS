//
//  StaggeredAppear.swift
//  Petalo — Core / Common
//
//  Shared "cascade reveal" infrastructure for lists of options on
//  onboarding screens (pills, chips, checkpoint rows, testimonial cards).
//
//  Why this exists:
//   • Almost every onboarding multi-select screen shows all its options
//     in a single snap. Staggering them by 60–80ms makes the screen feel
//     alive without changing the layout.
//   • Pairing each row's appearance with a tiny `cascadeTick` haptic
//     turns the visual stagger into a felt one — Prayer-Lock-style
//     "the screen is dealing me cards."
//   • Centralising the timing curve here means we can re-tune the
//     entire app's onboarding cadence from one place if A/B tests
//     suggest it should be faster/slower.
//
//  Usage:
//
//      VStack {
//          ForEach(items.indexed(), id: \.element.id) { idx, item in
//              Row(item: item)
//                  .staggeredAppear(index: idx)
//          }
//      }
//

import SwiftUI

// MARK: - Cascade timing knobs

public enum CascadeTiming {
    /// Time between consecutive rows. 70ms is the sweet spot — fast
    /// enough that 6 rows complete in ~420ms (still feels instant on
    /// load), slow enough that each row's appearance reads as its own
    /// micro-beat.
    public static let stepInterval: TimeInterval = 0.07
    /// Spring response for each row's slide-up. Slower than the default
    /// .interactiveSpring (which feels too snappy for this) but faster
    /// than .smooth (which feels too languid).
    public static let springResponse: Double = 0.45
    public static let springDamping: Double = 0.88
    /// Vertical offset at the "hidden" end of the animation.
    public static let offsetY: CGFloat = 12
    /// Max rows we fire haptics for. Beyond this we go silent so a long
    /// list doesn't turn into a buzz storm.
    public static let maxHapticRows: Int = 8
}

// MARK: - Modifier

private struct StaggeredAppearModifier: ViewModifier {
    let index: Int
    /// When true, fires `cascadeTick` per-row as the cascade plays.
    /// Off for the very-first appearance on screens that already do
    /// their own heroic haptic (so we don't double-trigger).
    let fireHaptic: Bool

    @State private var visible = false

    func body(content: Content) -> some View {
        content
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : CascadeTiming.offsetY)
            .onAppear {
                let delay = Double(index) * CascadeTiming.stepInterval
                withAnimation(
                    .spring(response: CascadeTiming.springResponse,
                            dampingFraction: CascadeTiming.springDamping)
                    .delay(delay)
                ) {
                    visible = true
                }
                if fireHaptic && index < CascadeTiming.maxHapticRows {
                    // Each row's haptic fires AT the start of its own
                    // animation, not synchronously with the others —
                    // that's how the cascade gets felt as a sequence.
                    Task { @MainActor in
                        try? await Task.sleep(
                            nanoseconds: UInt64(delay * 1_000_000_000)
                        )
                        HapticEngine.shared.fire(.cascadeTick)
                    }
                }
            }
    }
}

public extension View {
    /// Fades + slides this view in with a per-index delay so a list of
    /// rows cascades on appear. Optionally fires a `cascadeTick` haptic
    /// at the start of each row's animation.
    ///
    /// - Parameters:
    ///   - index: Zero-based position in the cascade.
    ///   - fireHaptic: Defaults true. Pass false when the parent
    ///     screen already plays a heroic haptic on appear (so the
    ///     cascade ticks don't compete with it).
    func staggeredAppear(index: Int, fireHaptic: Bool = true) -> some View {
        modifier(StaggeredAppearModifier(index: index, fireHaptic: fireHaptic))
    }
}

//
//  FlowLayout.swift
//  Petalo — Core / Common
//
//  iOS 16+ `Layout`-based wrapping HStack. Used everywhere we have a
//  variable-width row of chips/pills that should gracefully wrap at
//  large Dynamic Type or on narrow screens instead of truncating or
//  pushing content off-screen (BenefitChips on ExpectedRecoveryDateScreen,
//  the binary-symptom chips on ShedTileRow, etc.).
//
//  Single source of truth for the layout — previously inlined as a
//  `private struct` in ExpectedRecoveryDateScreen; lifted here so any
//  feature can reuse it without re-implementing the same algorithm.
//

import SwiftUI

/// Lays subviews left-to-right and wraps to a new row when the current
/// row would overflow the proposed width. Mirrors a CSS-flex `wrap`
/// container with consistent inter-item and inter-row spacing.
struct FlowLayout: Layout {

    /// Horizontal gap between items in a row.
    var spacing: CGFloat = 8

    /// Vertical gap between rows.
    var lineSpacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var size = CGSize.zero
        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if rowWidth + s.width > maxWidth, rowWidth > 0 {
                size.width = max(size.width, rowWidth - spacing)
                size.height += rowHeight + lineSpacing
                rowWidth = 0
                rowHeight = 0
            }
            rowWidth += s.width + spacing
            rowHeight = max(rowHeight, s.height)
        }
        size.width = max(size.width, rowWidth - spacing)
        size.height += rowHeight
        return size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + lineSpacing
                rowHeight = 0
            }
            v.place(
                at: CGPoint(x: x, y: y),
                anchor: .topLeading,
                proposal: .init(width: s.width, height: s.height)
            )
            x += s.width + spacing
            rowHeight = max(rowHeight, s.height)
        }
    }
}

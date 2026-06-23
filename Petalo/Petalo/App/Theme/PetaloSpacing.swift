//
//  PetaloSpacing.swift
//  Petalo — Theme
//
//  Source of truth: docs/BRAND_GUIDE.md §14 (one-handed reach) +
//  docs/FLOWS_AND_SCREENS.md §2.3 (primary actions in bottom 60%).
//

import SwiftUI

public enum PetaloSpacing {
    /// 4pt grid baseline.
    public static let unit: CGFloat = 4

    public static let xxs: CGFloat = 4
    public static let xs:  CGFloat = 8
    public static let sm:  CGFloat = 12
    public static let md:  CGFloat = 16
    public static let lg:  CGFloat = 24
    public static let xl:  CGFloat = 32
    public static let xxl: CGFloat = 48

    /// Default horizontal screen inset.
    public static let screenHorizontal: CGFloat = 24
    /// Standard card corner radius (Brand §7.3 — soft 16pt for user photos).
    public static let cardCorner: CGFloat = 16
    /// Touch target floor per HIG.
    public static let minTouchTarget: CGFloat = 44
}

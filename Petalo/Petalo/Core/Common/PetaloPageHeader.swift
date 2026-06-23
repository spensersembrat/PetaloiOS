//
//  PetaloPageHeader.swift
//  Petalo — Core / Common
//
//  Shared in-page header for the main tabs (Today, Timeline, Learn).
//
//  Replaces the system large-title navigation bar so we can:
//   • Render the title in Fraunces (Bloom) instead of the stock SF Pro.
//   • Sit a trailing control (the Settings gear on Today) *inline* with
//     the title rather than floating in the bar above it.
//   • Keep the title close to the top of the screen — the system large
//     title reserves a tall band of empty space we don't want.
//

import SwiftUI

struct PetaloPageHeader<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: () -> Trailing

    init(_ title: String, @ViewBuilder trailing: @escaping () -> Trailing) {
        self.title = title
        self.trailing = trailing
    }

    var body: some View {
        HStack(alignment: .center, spacing: PetaloSpacing.md) {
            Text(title)
                .font(PetaloTypography.Bloom.title(34))
                .foregroundStyle(PetaloColors.Bloom.ink)
            Spacer(minLength: 0)
            trailing()
        }
        .padding(.horizontal, PetaloSpacing.screenHorizontal)
        .padding(.top, PetaloSpacing.sm)
        .padding(.bottom, PetaloSpacing.xs)
    }
}

extension PetaloPageHeader where Trailing == EmptyView {
    init(_ title: String) {
        self.init(title, trailing: { EmptyView() })
    }
}

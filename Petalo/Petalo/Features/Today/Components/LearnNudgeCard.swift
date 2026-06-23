//
//  LearnNudgeCard.swift
//  Petalo — Features / Today / Components
//
//  The "one short read for you" surface on Today (Flows §10, card 6).
//
//  Pulls a real `LearnModule` from `LearnLibrary.all` via the daily
//  rotation (`LearnLibrary.dailyHighlight(for:)`). Tapping the card pushes
//  the same `LearnArticleView` that the Learn tab uses — so Today doubles
//  as a daily highlight surface for the Learn library, not a parallel copy.
//
//  Visual model
//  ------------
//  V1 of this card was a tall block with a section-tinted eyebrow + title
//  + teaser + meta row. V2 (this file) trims it down to match the new
//  Learn library row aesthetic (IMG_6152) — small "A SHORT READ FOR YOU"
//  eyebrow, then the same compact `LearnModuleRow` underneath. The card
//  on Today now visibly previews what the Learn tab will look like, which
//  reinforces the "tap to read more like this" affordance.
//
//      A SHORT READ FOR YOU
//      ┌──────────────────────────────────────────────┐
//      │ [icon]  UNDERSTANDING · 3 MIN READ           │
//      │         The hormone story                 →  │
//      └──────────────────────────────────────────────┘
//

import SwiftUI

struct LearnNudgeCard: View {

    /// Today's highlighted module from the Learn library.
    let module: LearnModule

    var body: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            eyebrow
            LearnModuleRow(module: module)
        }
        .contentShape(Rectangle())
    }

    /// "A SHORT READ FOR YOU" — keeps the daily-highlight intent on
    /// Today without rebuilding a parallel card shape. The row card
    /// underneath carries everything else.
    private var eyebrow: some View {
        HStack(spacing: 6) {
            Image(systemName: "sparkle")
                .font(.system(size: 10, weight: .semibold, design: .default))
                .foregroundStyle(PetaloColors.Quiet.accent)
            Text("A SHORT READ FOR YOU")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(0.8)
                .foregroundStyle(PetaloColors.Quiet.accent)
            Spacer()
        }
        .padding(.leading, 4)
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        VStack(spacing: PetaloSpacing.lg) {
            LearnNudgeCard(module: LearnLibrary.all[0])
            LearnNudgeCard(module: LearnLibrary.all[5])
            LearnNudgeCard(module: LearnLibrary.all[8])
        }
        .padding(PetaloSpacing.screenHorizontal)
    }
}

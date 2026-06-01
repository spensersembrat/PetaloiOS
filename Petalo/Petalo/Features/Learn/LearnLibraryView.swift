//
//  LearnLibraryView.swift
//  Petalo — Features / Learn (S-LRN-01)
//
//  The Learn tab landing surface. Two-phase redesign:
//   1. (v1) full-bleed gradient cards — one per module, dramatic but heavy.
//   2. (v2, this file) compact row-style cards — leading section-tinted
//      icon tile, uppercase eyebrow + read-time, bold title, trailing
//      chevron. Mirrors the reference design (IMG_6152) where each entry
//      is a tight list row, not a magazine tile. Reads as "a library of
//      articles to choose from" rather than "twelve loud invitations."
//
//  Layout:
//   • Cream page background with subtle peach + sage halos (matches Today /
//     Timeline so the tab feels native to the app, not a separate website).
//   • Per section: small dotted header + a stack of compact row cards.
//   • An "Important" cream-tinted disclaimer card pinned at the bottom of
//     the scroll — keeps the medical-info caveat visible without using a
//     red banner (Brand §3.1 — calm, never alarmist).
//   • Tapping a card navigates to `LearnArticleView` for that module.
//

import SwiftUI

struct LearnLibraryView: View {

    var body: some View {
        ScrollView {
            // Cascade-in granularity is the *section block*, not the
            // individual row card. A Learn library with 4 sections × 3
            // articles each = 12 row cards; staggering all 12 would
            // make the bottom rows arrive ~600ms late. Section-level
            // cascade (≤4 sections) keeps the entrance under 300ms
            // and reads as "library settling in" rather than "rows
            // populating one at a time."
            VStack(alignment: .leading, spacing: PetaloSpacing.xl) {
                introBlock
                    .cardEntrance(index: 0)
                ForEach(Array(LearnSection.allCases.enumerated()), id: \.element.id) { idx, section in
                    sectionBlock(section)
                        .cardEntrance(index: idx + 1)
                }
                ImportantNoteCard()
                    .cardEntrance(index: LearnSection.allCases.count + 1)
                footerSpacer
            }
            .padding(.horizontal, PetaloSpacing.screenHorizontal)
            .padding(.vertical, PetaloSpacing.lg)
        }
        .scrollIndicators(.hidden)
        .background(pageBackground.ignoresSafeArea())
        .navigationTitle("Learn")
        .navigationBarTitleDisplayMode(.large)
        .navigationDestination(for: LearnModule.self) { module in
            LearnArticleView(module: module)
        }
        .onAppear { AnalyticsService.shared.track(.learnLibraryViewed) }
    }

    // MARK: - Page background

    private var pageBackground: some View {
        ZStack {
            PetaloColors.Quiet.background
            RadialGradient(
                colors: [PetaloColors.Bloom.peach.opacity(0.40), .clear],
                center: .init(x: 0.5, y: 0.05),
                startRadius: 0,
                endRadius: 360
            )
            RadialGradient(
                colors: [PetaloColors.Bloom.sageMist.opacity(0.25), .clear],
                center: .init(x: 0.1, y: 1.0),
                startRadius: 0,
                endRadius: 380
            )
        }
    }

    // MARK: - Intro

    /// One quiet subtitle line under the navigation title. Sets the
    /// page's posture — "evidence-based, calm" — before the row cards
    /// begin. Mirrors the reference's "Evidence-based info, no scary
    /// stuff." voice.
    private var introBlock: some View {
        Text("Evidence-based reading. Calm, short, and sourced.")
            .font(PetaloTypography.Bloom.body(15))
            .foregroundStyle(PetaloColors.Bloom.inkSoft)
            .padding(.top, PetaloSpacing.xs)
    }

    // MARK: - Section block

    @ViewBuilder
    private func sectionBlock(_ section: LearnSection) -> some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            sectionHeader(section)
            VStack(spacing: PetaloSpacing.sm) {
                ForEach(LearnLibrary.grouped(by: section)) { module in
                    NavigationLink(value: module) {
                        LearnModuleRow(module: module)
                    }
                    .buttonStyle(.plain)
                    .simultaneousGesture(TapGesture().onEnded {
                        HapticEngine.shared.fire(.petalTapSecondary)
                        AnalyticsService.shared.track(.learnModuleOpened(moduleID: module.id))
                    })
                }
            }
        }
    }

    /// Section header: small section-tinted dot + Fraunces title. The
    /// dot is the only chrome that distinguishes one section from the
    /// next — the row cards underneath now carry the section identity
    /// via their leading icon tile tint.
    @ViewBuilder
    private func sectionHeader(_ section: LearnSection) -> some View {
        HStack(spacing: PetaloSpacing.sm) {
            Circle()
                .fill(section.palette.accent)
                .frame(width: 8, height: 8)
            Text(section.rawValue)
                .font(PetaloTypography.Bloom.title(22))
                .foregroundStyle(PetaloColors.Quiet.label)
            Spacer()
        }
        .padding(.top, PetaloSpacing.xs)
    }

    private var footerSpacer: some View {
        Color.clear.frame(height: 32)
    }
}

// MARK: - Row card

/// Compact list-row card representing one Learn module. Single-row
/// composition: leading icon tile (section-tinted soft fill + SF
/// Symbol), text stack (eyebrow + read-time uppercase, then bold
/// title), trailing chevron. Drawn on the secondary background with
/// a hairline border + tiny shadow so it reads as "tappable card" on
/// the warm page background without looking heavy.
///
/// Why a struct (not just inline): keeps the row's chrome reusable for
/// preview snapshots and any future "featured" / "saved" surface that
/// wants the same row aesthetic without re-rendering the library.
struct LearnModuleRow: View {

    let module: LearnModule

    var body: some View {
        HStack(alignment: .center, spacing: PetaloSpacing.md) {
            iconTile
            VStack(alignment: .leading, spacing: 4) {
                eyebrowLine
                Text(module.title)
                    .font(PetaloTypography.Bloom.title(18))
                    .foregroundStyle(PetaloColors.Quiet.label)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: PetaloSpacing.xs)
            chevron
        }
        .padding(PetaloSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(module.section.rawValue). \(module.title). \(module.readTime).")
        .accessibilityAddTraits(.isButton)
    }

    // MARK: - Parts

    /// 52pt rounded square with a soft section-tinted fill and the
    /// section SF Symbol in the section's accent. The pale fill keeps
    /// the row visually quiet so the title carries the page; the
    /// accent on the glyph is the only saturated color in the row.
    private var iconTile: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(module.palette.accent.opacity(0.16))
            Image(systemName: module.section.symbolName)
                .font(.system(size: 18, weight: .semibold, design: .default))
                .foregroundStyle(module.palette.accent)
        }
        .frame(width: 52, height: 52)
    }

    private var eyebrowLine: some View {
        HStack(spacing: 6) {
            Text(module.section.rowEyebrow)
                .foregroundStyle(PetaloColors.Quiet.labelSecondary)
            Text("·")
                .foregroundStyle(PetaloColors.Quiet.labelSecondary.opacity(0.6))
            Text(module.readTime.uppercased())
                .foregroundStyle(PetaloColors.Quiet.labelSecondary)
        }
        .font(.system(size: 10, weight: .semibold, design: .default))
        .tracking(0.9)
        .lineLimit(1)
        .minimumScaleFactor(0.85)
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 13, weight: .semibold, design: .default))
            .foregroundStyle(PetaloColors.Quiet.labelSecondary.opacity(0.7))
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(PetaloColors.Quiet.backgroundSecondary)
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(PetaloColors.Bloom.peach.opacity(0.28), lineWidth: 0.5)
            )
            .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.05),
                    radius: 10, x: 0, y: 4)
    }
}

// MARK: - Important note

/// Calm peach-cream disclaimer card pinned at the bottom of the
/// library. Mirrors the reference's "Important" card — no red, no
/// warning glyph, just a soft block of text that clarifies the
/// app's role without alarming. Brand §3.1 — expert-friend voice,
/// never alarmist.
private struct ImportantNoteCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Important")
                .font(PetaloTypography.Bloom.title(18))
                .foregroundStyle(PetaloColors.Bloom.ink)
            Text("Petalo shares general, evidence-based information. It isn't medical advice. For anything specific to you, your dermatologist is the right call.")
                .font(.system(.subheadline, design: .default))
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(PetaloSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(PetaloColors.Bloom.peach.opacity(0.28))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(PetaloColors.Bloom.peach.opacity(0.45), lineWidth: 0.5)
                )
        )
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Preview

#Preview("Library — all sections") {
    NavigationStack { LearnLibraryView() }
}

#Preview("Single row — Iron + your hair") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        LearnModuleRow(module: LearnLibrary.whatHelps[0])
            .padding(PetaloSpacing.screenHorizontal)
    }
}

#Preview("Single row — Red flags") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        LearnModuleRow(module: LearnLibrary.whenToSeeADerm[0])
            .padding(PetaloSpacing.screenHorizontal)
    }
}

#Preview("Important note") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        ImportantNoteCard()
            .padding(PetaloSpacing.screenHorizontal)
    }
}

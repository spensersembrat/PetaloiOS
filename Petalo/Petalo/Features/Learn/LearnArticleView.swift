//
//  LearnArticleView.swift
//  Petalo — Features / Learn (S-LRN-02)
//
//  Article reader for a single LearnModule. Three stacked regions:
//
//   1. Hero — section-tinted gradient card with the eyebrow + title +
//      read-time chip. Matches the library card's visual identity so the
//      transition reads as a continuation of the same surface.
//   2. Body — clean readable column of optional subheadings + paragraphs
//      rendered against the cream page background so reading isn't fighting
//      a gradient.
//   3. Sources — bottom-anchored "Sources" block with each citation rendered
//      as a tappable row (opens canonical URL in Safari when present).
//      Always present, even for single-source articles, because Petalo's
//      brand promise is "evidence-led, never marketing-led" (Brand §3.2).
//

import SwiftUI

struct LearnArticleView: View {

    let module: LearnModule

    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Hero is rendered EDGE-TO-EDGE AND extends behind the status
                // bar + nav bar so the gradient is the first thing you see
                // when the article opens. Body + sources resume the standard
                // horizontal inset so reading still feels framed.
                hero

                VStack(alignment: .leading, spacing: PetaloSpacing.xl) {
                    bodyColumn
                    sourcesBlock
                    Color.clear.frame(height: PetaloSpacing.lg)
                }
                .padding(.horizontal, PetaloSpacing.screenHorizontal)
                .padding(.top, PetaloSpacing.xl)
                .padding(.bottom, PetaloSpacing.xl)
            }
        }
        .scrollIndicators(.hidden)
        // ScrollView itself ignores the top safe area so the hero's gradient
        // truly fills behind the status bar / nav bar. The hero's
        // GeometryReader reads the inset and pads content accordingly so
        // eyebrow + title stay below the status bar text.
        .ignoresSafeArea(edges: .top)
        .background(pageBackground.ignoresSafeArea())
        // Let iOS automatically pick between a transparent scroll-edge
        // appearance (so the hero gradient is the top of the page) and a
        // materialized backdrop once the body scrolls under the nav bar
        // (so the status bar text doesn't disappear into paragraphs).
        .toolbarBackground(.automatic, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { AnalyticsService.shared.track(.learnModuleViewed(moduleID: module.id)) }
    }

    // MARK: - Page background

    /// Clean cream. The hero gradient now bleeds to the device edges, so a
    /// section-tinted page halo (which the previous card-style hero relied
    /// on) would just compete with the hero. The bottom-half of the page
    /// stays calm cream so reading the body + sources is restful.
    private var pageBackground: some View {
        PetaloColors.Quiet.background
    }

    // MARK: - Hero (full-bleed, magazine-cover)
    //
    // Composition:
    //
    //   ┌─────────────────────────────────────┐  ← extends behind status bar
    //   │  (status bar safe area, gradient)   │
    //   │                                ✿    │  ← oversized petal bouquet,
    //   │                            ✿        │     bleeds off top-right
    //   │                                     │
    //   │                                     │
    //   │  WHAT'S HAPPENING       3 MIN READ  │  ← eyebrow row
    //   │  ─────                              │  ← editorial hairline rule
    //   │                                     │
    //   │  The                                │  ← bottom-anchored
    //   │  hormone                            │     hero title (Fraunces)
    //   │  story                              │
    //   │                                     │
    //   │  Why this is happening — in three   │  ← teaser
    //   │  short ideas.                       │
    //   └─────────────────────────────────────┘  ← HARD edge into cream body

    /// Total visual height of the hero region *including* the safe-area
    /// inset. Read by GeometryReader at render time. ~52% of an iPhone 14
    /// Plus screen, which gives the title room to breathe like a cover.
    private static let heroVisualHeight: CGFloat = 460

    private var hero: some View {
        GeometryReader { geo in
            let topInset = geo.safeAreaInsets.top
            ZStack(alignment: .bottomLeading) {
                heroGradient
                heroAtmosphere
                heroPetalDecoration(topInset: topInset)
                heroContent(topInset: topInset)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .frame(height: Self.heroVisualHeight)
        .ignoresSafeArea(edges: .top)
    }

    /// Layered gradient — linear base + secondary darker radial in the
    /// bottom-left to anchor the title. Gives the hero atmospheric depth
    /// instead of reading flat.
    private var heroGradient: some View {
        ZStack {
            LinearGradient(
                colors: module.palette.gradient,
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
            // Lift highlight in the top-right (sun-from-the-corner feel).
            RadialGradient(
                colors: [Color.white.opacity(0.32), .clear],
                center: .topTrailing,
                startRadius: 0,
                endRadius: 360
            )
            .blendMode(.softLight)
            // Subtle deeper accent in the bottom-left where the title sits
            // so the eye is drawn to the type, not the decoration.
            RadialGradient(
                colors: [module.palette.accent.opacity(0.30), .clear],
                center: .bottomLeading,
                startRadius: 0,
                endRadius: 320
            )
            .blendMode(.multiply)
        }
    }

    /// Faint hand-drawn "specks" overlay — a few translucent petals scattered
    /// across the upper hero for botanical texture beyond the main decoration.
    private var heroAtmosphere: some View {
        ZStack {
            PetalMark(size: 22, rotation: .degrees(34))
                .opacity(0.12)
                .offset(x: -90, y: -120)
            PetalMark(size: 16, rotation: .degrees(-12))
                .opacity(0.16)
                .offset(x: 30, y: -160)
            PetalMark(size: 14, rotation: .degrees(64))
                .opacity(0.10)
                .offset(x: -150, y: -40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .allowsHitTesting(false)
    }

    /// Oversized PetalArrangement anchored to the top-right of the hero,
    /// allowed to bleed slightly off the right edge. This is the single
    /// most "Petalo" piece of art on the page — without it, the hero is
    /// just a gradient with type.
    @ViewBuilder
    private func heroPetalDecoration(topInset: CGFloat) -> some View {
        PetalArrangement(layout: .bouquet, tint: module.palette.accent, size: 240)
            .opacity(0.28)
            .rotationEffect(.degrees(18))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            .padding(.top, topInset + 8)
            .offset(x: 60)  // small right-edge bleed
            .allowsHitTesting(false)
    }

    @ViewBuilder
    private func heroContent(topInset: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.md) {
            // Eyebrow row near the bottom (NOT top) so the hero reads as a
            // magazine cover: kicker + rule + headline.
            HStack(spacing: 8) {
                Text(module.section.eyebrow)
                    .font(.system(size: 11, weight: .semibold, design: .default))
                    .tracking(1.2)
                    .foregroundStyle(module.palette.inkSoft)
                Spacer()
                Text(module.readTime.uppercased())
                    .font(.system(size: 10, weight: .semibold, design: .default))
                    .tracking(1.1)
                    .foregroundStyle(module.palette.inkSoft)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule().fill(module.palette.ink.opacity(0.10))
                    )
            }

            // Editorial hairline rule between eyebrow and title — a small
            // detail that signals "this was designed", not "this is a card."
            Rectangle()
                .fill(module.palette.ink.opacity(0.20))
                .frame(width: 56, height: 1)

            Text(module.title)
                .font(PetaloTypography.Bloom.hero(46))
                .foregroundStyle(module.palette.ink)
                .lineSpacing(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Text(module.teaser)
                .font(PetaloTypography.Bloom.body(17))
                .foregroundStyle(module.palette.inkSoft)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, PetaloSpacing.screenHorizontal)
        .padding(.bottom, PetaloSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Body

    private var bodyColumn: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.lg) {
            ForEach(Array(module.body.enumerated()), id: \.offset) { _, section in
                VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
                    if let heading = section.heading {
                        Text(heading)
                            .font(PetaloTypography.Bloom.title(20))
                            .foregroundStyle(PetaloColors.Quiet.label)
                    }
                    VStack(alignment: .leading, spacing: PetaloSpacing.md) {
                        ForEach(Array(section.paragraphs.enumerated()), id: \.offset) { _, p in
                            Text(p)
                                .font(PetaloTypography.Bloom.body(17))
                                .foregroundStyle(PetaloColors.Bloom.ink.opacity(0.86))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Sources

    private var sourcesBlock: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.md) {
            HStack(spacing: 8) {
                Image(systemName: "doc.text.magnifyingglass")
                    .font(.system(size: 14, weight: .semibold, design: .default))
                    .foregroundStyle(module.palette.accent)
                Text("SOURCES")
                    .font(.system(size: 11, weight: .semibold, design: .default))
                    .tracking(1.2)
                    .foregroundStyle(module.palette.accent)
                Spacer()
            }

            VStack(spacing: PetaloSpacing.sm) {
                ForEach(module.sources) { source in
                    SourceCitationRow(source: source) {
                        if let url = source.url {
                            AnalyticsService.shared.track(.learnSourceOpened(moduleID: module.id))
                            openURL(url)
                        }
                    }
                }
            }

            footnote
        }
        .padding(PetaloSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PetaloColors.Quiet.backgroundSecondary)
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(module.palette.accent.opacity(0.18), lineWidth: 0.5)
                )
        )
    }

    private var footnote: some View {
        Text("Citations are summaries of public research. Petalo isn't medical advice — for individual questions, talk to a clinician you trust.")
            .font(.footnote)
            .foregroundStyle(PetaloColors.Quiet.labelSecondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, PetaloSpacing.xs)
    }
}

// MARK: - Source row

/// Single citation row. Author + year on one line, italicized title underneath,
/// publication in small caps. Tappable only when the source has a URL.
private struct SourceCitationRow: View {

    let source: LearnSource
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: PetaloSpacing.md) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(source.authors)
                            .font(.system(.subheadline, design: .default).weight(.semibold))
                            .foregroundStyle(PetaloColors.Quiet.label)
                        Text("·")
                            .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                        Text(String(source.year))
                            .font(.system(.subheadline, design: .default))
                            .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                    }
                    Text(source.title)
                        .font(.system(.subheadline, design: .default).italic())
                        .foregroundStyle(PetaloColors.Quiet.label)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(source.publication.uppercased())
                        .font(.system(size: 10, weight: .semibold, design: .default))
                        .tracking(1.0)
                        .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                }
                Spacer(minLength: 8)
                if source.url != nil {
                    Image(systemName: "arrow.up.right.square")
                        .font(.system(size: 14, weight: .medium, design: .default))
                        .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                        .padding(.top, 2)
                }
            }
            .padding(.vertical, PetaloSpacing.sm)
            .padding(.horizontal, PetaloSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(PetaloColors.Bloom.cream)
            )
        }
        .buttonStyle(.plain)
        .disabled(source.url == nil)
        .contentShape(Rectangle())
    }
}

// MARK: - Preview

#Preview("Article — Hormone story (peach)") {
    NavigationStack { LearnArticleView(module: LearnLibrary.whatsHappening[0]) }
}

#Preview("Article — Iron + your hair (sage)") {
    NavigationStack { LearnArticleView(module: LearnLibrary.whatHelps[0]) }
}

#Preview("Article — Marketing vs evidence (rose)") {
    NavigationStack { LearnArticleView(module: LearnLibrary.marketingVsEvidence[0]) }
}

#Preview("Article — When to see a derm (gold)") {
    NavigationStack { LearnArticleView(module: LearnLibrary.whenToSeeADerm[0]) }
}

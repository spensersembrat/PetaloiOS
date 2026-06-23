//
//  ExampleTimelineCard.swift
//  Petalo — Features / Timeline / Components
//
//  Dismissible "See an example" card for the Timeline tab. Shown to
//  every new user (Brand §16.5: one-shot, never re-prompted) so they
//  can preview what Compare and the Timeline scrubber feel like
//  *before* they've banked their own weeks of photos.
//
//      ┌─────────────────────────────────────────────────┐
//      │ SEE AN EXAMPLE                            [✕]   │  ← eyebrow + dismiss
//      │ Try Compare and Timeline with sample photos     │  ← headline
//      │ Get a feel for what these tools look like once  │  ← body
//      │ you've taken a few weeks of photos.             │
//      │                                                 │
//      │ ┌─────────────────┐  ┌─────────────────┐       │
//      │ │ [wk1]    [wk16] │  │ [▮▮▮▮▮▮]        │       │  ← preview tiles
//      │ │ See Compare     │  │ See Timeline     │       │
//      │ └─────────────────┘  └─────────────────┘       │
//      └─────────────────────────────────────────────────┘
//
//  Why this exists vs. PhotoToolsCard
//  ──────────────────────────────────
//   • PhotoToolsCard launches Compare / Scrub on the user's *own* photos
//     and only appears once they have ≥ 2 photos.
//   • ExampleTimelineCard launches the same surfaces on *synthetic*
//     placeholder photos so the feature is sellable before the user has
//     enough material to use it. Both can co-exist briefly (≥2 photos
//     AND example not yet dismissed) — having the example below the
//     real launcher reads naturally as "and here's what these would
//     look like with more weeks."
//
//  Dismissal is persisted in `Defaults.Keys.timelineExampleDismissed`
//  and never re-prompted automatically. Debug → Time Travel exposes a
//  Reset button for QA.
//

import SwiftUI

struct ExampleTimelineCard: View {

    let onSeeCompare: () -> Void
    let onSeeTimeline: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            header

            Text("Try Compare and Timeline with sample photos.")
                .font(PetaloTypography.Bloom.title(18))
                .foregroundStyle(PetaloColors.Quiet.label)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .minimumScaleFactor(0.9)

            Text("Get a feel for these tools before you've built up a few weeks of your own.")
                .font(.system(.footnote, design: .default))
                .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: PetaloSpacing.sm) {
                CompareDemoTile(action: onSeeCompare)
                TimelineDemoTile(action: onSeeTimeline)
            }
            .padding(.top, PetaloSpacing.xs)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(PetaloSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .top) {
            Text("SEE AN EXAMPLE")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(0.8)
                .foregroundStyle(PetaloColors.Quiet.accent)
            Spacer()
            Button {
                HapticEngine.shared.fire(.petalTapSecondary)
                onDismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                    .frame(width: 28, height: 28)
                    .background(
                        Circle().fill(PetaloColors.Bloom.cream.opacity(0.65))
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dismiss the See an example card")
        }
    }

    // MARK: - Background

    /// Slightly warmer wash than `PhotoToolsCard.tileBackground` so the
    /// example card reads as a sibling-but-secondary surface to the real
    /// tool launcher when both are visible.
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        PetaloColors.Bloom.cream.opacity(0.75),
                        PetaloColors.Bloom.peach.opacity(0.32),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(PetaloColors.Bloom.peach.opacity(0.45), lineWidth: 0.5)
            )
            .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.05), radius: 10, x: 0, y: 4)
    }
}

// MARK: - Compare demo tile

private struct CompareDemoTile: View {

    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticEngine.shared.fire(.petalTapSecondary)
            action()
        }) {
            VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
                preview
                Spacer(minLength: PetaloSpacing.xs)
                copy
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(PetaloSpacing.md)
            .background(tileBackground)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("See an example of the Compare tool")
    }

    private var preview: some View {
        VStack(spacing: 6) {
            previewSlab(week: 1, tint: PetaloColors.Bloom.peach)
            previewSlab(week: 16, tint: PetaloColors.Bloom.roseDeep.opacity(0.72))
        }
        .frame(maxWidth: .infinity)
    }

    /// Mini placeholder thumb echoing what the real Compare viewer
    /// shows — peach for "before", roseDeep for "after", with a WK pill.
    private func previewSlab(week: Int, tint: Color) -> some View {
        ZStack(alignment: .bottomTrailing) {
            tint
                .overlay(PetalMark(size: 18, rotation: .degrees(-6)).opacity(0.5))
                .frame(height: 42)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Color.white.opacity(0.55), lineWidth: 0.5)
                )

            Text("WK \(week)")
                .font(.system(size: 8, weight: .semibold, design: .default))
                .tracking(0.5)
                .foregroundStyle(Color.white)
                .padding(.horizontal, 4)
                .padding(.vertical, 2)
                .background(Capsule().fill(Color.black.opacity(0.42)))
                .padding(4)
        }
    }

    private var copy: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("See Compare")
                .font(.system(.subheadline, design: .default).weight(.semibold))
                .foregroundStyle(PetaloColors.Bloom.ink)
            Text("Two weeks side by side")
                .font(.system(.caption, design: .default))
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
                .lineLimit(2, reservesSpace: true)
        }
    }

    private var tileBackground: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Color.white.opacity(0.75))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(PetaloColors.Bloom.peach.opacity(0.45), lineWidth: 0.5)
            )
            .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.06), radius: 6, x: 0, y: 3)
    }
}

// MARK: - Timeline demo tile

private struct TimelineDemoTile: View {

    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticEngine.shared.fire(.petalTapSecondary)
            action()
        }) {
            VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
                preview
                Spacer(minLength: PetaloSpacing.xs)
                copy
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(PetaloSpacing.md)
            .background(tileBackground)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("See an example of the Timeline scrubber")
    }

    /// Mini filmstrip + scrub rail — same visual grammar the real
    /// TimelineScrubberView uses, just shrunk.
    private var preview: some View {
        VStack(spacing: 8) {
            HStack(spacing: 3) {
                ForEach(filmstripTints.indices, id: \.self) { i in
                    filmstripTints[i]
                        .overlay(PetalMark(size: 8, rotation: .degrees(-6)).opacity(0.4))
                        .frame(height: 36)
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .stroke(Color.white.opacity(0.45), lineWidth: 0.5)
                        )
                        .frame(maxWidth: .infinity)
                }
            }
            miniRail
        }
    }

    private var miniRail: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(PetaloColors.Bloom.peach.opacity(0.30))
                    .frame(height: 3)
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [PetaloColors.Bloom.peach, PetaloColors.Quiet.accent],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * 0.72, height: 3)
                Circle()
                    .fill(Color.white)
                    .frame(width: 10, height: 10)
                    .overlay(
                        Circle().stroke(PetaloColors.Quiet.accent, lineWidth: 1.5)
                    )
                    .shadow(color: .black.opacity(0.14), radius: 2, x: 0, y: 1)
                    .offset(x: geo.size.width * 0.72 - 5)
            }
            .frame(maxHeight: .infinity, alignment: .center)
        }
        .frame(height: 12)
    }

    private var copy: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("See Timeline")
                .font(.system(.subheadline, design: .default).weight(.semibold))
                .foregroundStyle(PetaloColors.Bloom.ink)
            Text("Scrub week by week")
                .font(.system(.caption, design: .default))
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
                .lineLimit(2, reservesSpace: true)
        }
    }

    private var filmstripTints: [Color] {
        [
            PetaloColors.Bloom.cream,
            PetaloColors.Bloom.peach.opacity(0.55),
            PetaloColors.Bloom.peach,
            PetaloColors.Bloom.dustyRose,
            PetaloColors.Bloom.roseDeep.opacity(0.78),
            PetaloColors.Bloom.roseDeep,
        ]
    }

    private var tileBackground: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Color.white.opacity(0.75))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(PetaloColors.Bloom.sageMist.opacity(0.55), lineWidth: 0.5)
            )
            .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.06), radius: 6, x: 0, y: 3)
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        ExampleTimelineCard(
            onSeeCompare: {},
            onSeeTimeline: {},
            onDismiss: {}
        )
        .padding(PetaloSpacing.screenHorizontal)
    }
}

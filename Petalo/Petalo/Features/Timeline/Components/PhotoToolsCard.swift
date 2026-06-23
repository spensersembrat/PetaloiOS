//
//  PhotoToolsCard.swift
//  Petalo — Features / Timeline / Components
//
//  Side-by-side demo card that surfaces F-COMPARE (Compare two weeks) and
//  S-TL-SCRUB (Scrub your timeline) as explicit, tappable tiles rather
//  than burying them in the nav-bar toolbar. Each tile shows a tiny
//  preview of what the feature looks like — Compare renders two stacked
//  mini-photos with week pills, Scrub renders a filmstrip-with-rail
//  miniature — so the user can recognize the feature visually before
//  tapping into it.
//
//      ┌────────────────────────────────────────────┐
//      │ EXPLORE YOUR PROGRESS                      │
//      │ ┌──────────────┐ ┌──────────────┐         │
//      │ │  ┌──┐  Wk 4  │ │ ▣ ▣ ▣ ▣ ▣ ▣  │         │
//      │ │  └──┘        │ │ ──────●───── │         │
//      │ │  ┌──┐  Wk 14 │ │              │         │
//      │ │  └──┘        │ │ Timeline      │         │
//      │ │              │ │ scrub by week │         │
//      │ │ Compare      │ │              │         │
//      │ │ A vs B       │ │              │         │
//      │ └──────────────┘ └──────────────┘         │
//      └────────────────────────────────────────────┘
//
//  Each tile is a full-bleed Button — the entire surface is the tap
//  target. We deliberately don't put a separate "Open" pill inside the
//  tile; the tile IS the pill.
//

import SwiftUI

struct PhotoToolsCard: View {

    let onCompare: () -> Void
    let onScrub: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            Text("EXPLORE YOUR PROGRESS")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(0.8)
                .foregroundStyle(PetaloColors.Quiet.accent)
                .padding(.leading, 4)

            // Top-aligned HStack + `maxHeight: .infinity` on each tile
            // means the taller intrinsic content (Compare's two stacked
            // photos) sets the row height and the shorter one stretches
            // its background to match. Keeps the row visually balanced.
            HStack(spacing: PetaloSpacing.sm) {
                CompareTile(action: onCompare)
                ScrubTile(action: onScrub)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Compare tile

private struct CompareTile: View {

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
        .accessibilityLabel("Compare two weeks side-by-side")
    }

    private var preview: some View {
        VStack(spacing: 6) {
            miniPhoto(week: 4, tint: PetaloColors.Bloom.peach)
            miniPhoto(week: 14, tint: PetaloColors.Bloom.roseDeep.opacity(0.72))
        }
        .frame(maxWidth: .infinity)
    }

    /// Single peach-tinted mini "photo" with a tiny week pill in the
    /// bottom-right — same chrome the real PhotoGridCell uses, just
    /// shrunk. Keeps the visual language consistent.
    private func miniPhoto(week: Int, tint: Color) -> some View {
        ZStack(alignment: .bottomTrailing) {
            tint
                .overlay(PetalMark(size: 18, rotation: .degrees(-6)).opacity(0.5))
                .frame(height: 44)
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
            Text("Compare")
                .font(.system(.headline, design: .default).weight(.semibold))
                .foregroundStyle(PetaloColors.Bloom.ink)
            Text("Two weeks, side by side")
                .font(.system(.footnote, design: .default))
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
                .lineLimit(2, reservesSpace: true)
        }
    }

    private var tileBackground: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(PetaloColors.Quiet.backgroundSecondary)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(PetaloColors.Bloom.peach.opacity(0.35), lineWidth: 0.5)
            )
            .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.06), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Scrub tile

private struct ScrubTile: View {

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
        .accessibilityLabel("Scrub through your timeline week by week")
    }

    private var preview: some View {
        VStack(spacing: 8) {
            // Filmstrip: 6 tiny tinted "photos" that gradient from cream
            // (oldest) → roseDeep (latest), echoing the recovery curve.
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

    /// Mini scrub rail that mirrors the real TimelineScrubberView's rail:
    /// gradient-filled portion, white knob, faded peach tail.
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
            Text("Timeline")
                .font(.system(.headline, design: .default).weight(.semibold))
                .foregroundStyle(PetaloColors.Bloom.ink)
            Text("Scrub week by week")
                .font(.system(.footnote, design: .default))
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
                .lineLimit(2, reservesSpace: true)
        }
    }

    /// Six-stop gradient across the filmstrip — cream → peach → roseDeep
    /// echoes the recovery curve so the strip itself "tells the story."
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
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(PetaloColors.Quiet.backgroundSecondary)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(PetaloColors.Bloom.sageMist.opacity(0.45), lineWidth: 0.5)
            )
            .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.06), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        PhotoToolsCard(onCompare: {}, onScrub: {})
            .padding(PetaloSpacing.screenHorizontal)
    }
}

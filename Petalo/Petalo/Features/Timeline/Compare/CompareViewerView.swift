//
//  CompareViewerView.swift
//  Petalo — Features / Timeline / Compare (S-CMP-02)
//
//  *"The image is the hero; the UI disappears."* (Brand §11)
//
//  Side-by-side comparison of two photos the user chose in the picker.
//  Two photos stacked vertically, equal height, edge-to-edge. Date
//  captions in the inside corners (top-photo bottom-left, bottom-photo
//  top-right) so the eye reads them as a single comparison rather than
//  two cards.
//
//  Gestures (intentionally narrow):
//   • Pinch-zoom — shared between both photos so they scale at the same
//     rate. Detail comparison only works when both halves are matched.
//   • Pan when zoomed — single-finger drag moves the (shared) viewport.
//     Disabled at 1× to keep the surface still when there's nothing to
//     pan to.
//   • Opens already zoomed at 1.6× — Compare exists to scrutinize
//     hairline/part/crown detail, so we skip the "two thumbnails" beat
//     and land slightly zoomed.
//
//  What's deliberately NOT here: horizontal scrub-swipe to walk through
//  weeks. That interaction belonged to the (separate) timeline scrubber
//  — keeping the two surfaces' input models distinct is the whole reason
//  TimelineScrubberView exists.
//
//      ┌──────────────────────────────────────────┐  ← top photo (FROM)
//      │                                          │
//      │                                          │
//      │ Wk 2 · Apr 6                             │  ← inside-corner caption
//      ├──────────────────────────────────────────┤  ← thin sage hairline
//      │                                          │
//      │                                          │  ← bottom photo (TO)
//      │                              Wk 14 · now │
//      └──────────────────────────────────────────┘
//

import SwiftUI

struct CompareViewerView: View {

    let from: PhotoAsset
    let to: PhotoAsset

    @Environment(\.dismiss) private var dismiss

    /// Magnification on first appear. Tuned at 1.6× — enough to feel like
    /// a detail view, not so much that the head clips.
    private static let initialZoom: CGFloat = 1.6
    private static let minZoom: CGFloat = 1.0
    private static let maxZoom: CGFloat = 4.0

    // Shared zoom + pan state. Applied to BOTH photos so the user
    // compares the same magnification on the same spot.
    @State private var zoom: CGFloat = Self.initialZoom
    @State private var pinchAnchor: CGFloat = Self.initialZoom
    @State private var pan: CGSize = .zero
    @State private var panAnchor: CGSize = .zero

    var body: some View {
        ZStack(alignment: .top) {
            background.ignoresSafeArea()

            GeometryReader { geo in
                let half = geo.size.height / 2

                VStack(spacing: 0) {
                    photoPane(photo: from, height: half, captionAlignment: .bottomLeading)

                    Rectangle()
                        .fill(PetaloColors.Quiet.sage.opacity(0.45))
                        .frame(height: 1)

                    photoPane(photo: to, height: half, captionAlignment: .topTrailing)
                }
            }
            .gesture(zoomGesture)
            .simultaneousGesture(panGesture)

            topChrome
        }
        .statusBarHidden()
        .onAppear {
            AnalyticsService.shared.track(.compareOpened)
            AnalyticsService.shared.track(.compareWeeks(
                fromWeek: from.week,
                toWeek: to.week
            ))
        }
    }

    // MARK: - Background

    /// Cream-shifted background per Flows §11 + Brand §11 — soft warm
    /// field so the photos pop without going to pure white.
    private var background: some View {
        PetaloColors.Bloom.cream
    }

    // MARK: - Top chrome (close + week summary)

    private var topChrome: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(PetaloColors.Bloom.ink)
                    .frame(width: 36, height: 36)
                    .background(
                        Circle().fill(Color.white.opacity(0.85))
                    )
                    .shadow(color: .black.opacity(0.10), radius: 6, x: 0, y: 3)
            }
            Spacer()
            weekSummary
            Spacer()
            // Spacer to balance the close button visually (no share by design).
            Color.clear.frame(width: 36, height: 36)
        }
        .padding(.horizontal, PetaloSpacing.md)
        .padding(.top, PetaloSpacing.md)
    }

    private var weekSummary: some View {
        HStack(spacing: 8) {
            Text("WK \(from.week)")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(0.6)
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
            Image(systemName: "arrow.left.and.right")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
            Text("WK \(to.week)")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(0.6)
                .foregroundStyle(PetaloColors.Quiet.accent)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(
            Capsule().fill(Color.white.opacity(0.85))
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
        )
    }

    // MARK: - Photo pane

    @ViewBuilder
    private func photoPane(photo: PhotoAsset, height: CGFloat, captionAlignment: Alignment) -> some View {
        ZStack(alignment: captionAlignment) {
            Group {
                if let ui = UIImage(data: photo.imageData) {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFill()
                } else {
                    PetaloColors.Bloom.peach
                        .overlay(PetalMark(size: 60))
                }
            }
            // Shared zoom + pan — both photos transform together so
            // the user is always comparing the same crop at the same
            // magnification.
            .scaleEffect(zoom)
            .offset(pan)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .clipped()

            captionTag(week: photo.week, date: photo.captureDate)
                .padding(16)
        }
    }

    @ViewBuilder
    private func captionTag(week: Int, date: Date) -> some View {
        Text("Wk \(week) · \(Self.captionDate.string(from: date))")
            .font(.system(size: 11, weight: .semibold, design: .default))
            .tracking(0.4)
            .foregroundStyle(Color.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(Color.black.opacity(0.45))
            )
    }

    private static let captionDate: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f
    }()

    // MARK: - Gestures

    /// Pinch to zoom. Clamped to [1.0, 4.0] so the user can't zoom out
    /// past "natural" (which would leave letterboxing) or in past where
    /// the bitmap turns to mush. Snaps pan back to centre when fully
    /// zoomed out — otherwise the photo could end up off-axis with no
    /// affordance to recover.
    private var zoomGesture: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                zoom = min(Self.maxZoom, max(Self.minZoom, pinchAnchor * value.magnification))
            }
            .onEnded { _ in
                pinchAnchor = zoom
                if zoom <= Self.minZoom + 0.01 {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                        pan = .zero
                        panAnchor = .zero
                    }
                }
            }
    }

    /// Single-finger drag to pan — only active when zoomed in. At 1× the
    /// gesture is a no-op so the surface stays calm and doesn't fight
    /// the system back-swipe.
    private var panGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard zoom > Self.minZoom + 0.05 else { return }
                pan = CGSize(
                    width:  panAnchor.width  + value.translation.width,
                    height: panAnchor.height + value.translation.height
                )
            }
            .onEnded { _ in
                panAnchor = pan
            }
    }
}

// MARK: - Preview

#Preview {
    let calendar = Calendar.current
    let from = PhotoAsset(
        week: 2,
        angle: .front,
        captureDate: calendar.date(byAdding: .weekOfYear, value: -12, to: .now) ?? .now,
        imageData: Data()
    )
    let to = PhotoAsset(
        week: 14,
        angle: .front,
        captureDate: .now,
        imageData: Data()
    )
    return CompareViewerView(from: from, to: to)
}

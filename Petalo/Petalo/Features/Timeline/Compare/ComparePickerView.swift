//
//  ComparePickerView.swift
//  Petalo — Features / Timeline / Compare (S-CMP-01)
//
//  Modal picker that opens F-COMPARE. Two horizontally-scrolling thumbnail
//  rows: "From" (older) and "To" (newer). Defaults: oldest + most recent
//  same-angle photos. Mismatched-angle warning surfaces inline.
//
//  Hierarchy:
//      Compare
//      ──────────────────────────────────────────────
//      [ Front ] [ Hairline ] [ Part ] [ Crown ]   ← angle filter
//      ──────────────────────────────────────────────
//      FROM
//      [ wk1 ] [ wk2 ] [ wk3 ] [ wk4 ] [ wk5 ] …    ← scroll, tap to pick
//
//      TO
//      … [ wk6 ] [ wk7 ] [ wk8 ] [ wk9 ] [ wk10 ]    ← scroll, tap to pick
//
//      ⚠ These are different angles. Pick two of the same angle for a cleaner comparison.
//      [ Compare → ]                                              (primary CTA)
//
//  Angle filter
//  ------------
//  The picker scopes both rails to the selected angle so the user is
//  picking *within* a series (Front weeks 1-12, or Hairline weeks
//  1-5, etc) — not across them, which is what produced the
//  mismatched-angle warning in the first place. We default the
//  filter to the angle that has the richest series (most photos),
//  so a user with 12 Front photos and 2 Hairline photos lands on
//  Front. Angles with zero photos are still selectable so the user
//  can see that "Crown" exists as a concept; the rails just render
//  an empty-state inside that case.
//

import SwiftUI

struct ComparePickerView: View {

    let photos: [PhotoAsset]
    /// Caller is responsible for navigation. We hand back the chosen pair so
    /// the parent can present `CompareViewerView` (or push it into a stack).
    let onCompare: (PhotoAsset, PhotoAsset) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedAngle: PhotoAngle = .front
    @State private var fromID: UUID?
    @State private var toID: UUID?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PetaloSpacing.xl) {
                    angleFilterRow

                    if angleFilteredPhotos.isEmpty {
                        emptyAngleState
                    } else {
                        section(
                            eyebrow: "FROM",
                            subtitle: "Pick an earlier photo.",
                            selectedID: $fromID
                        )
                        section(
                            eyebrow: "TO",
                            subtitle: "And one to compare it against.",
                            selectedID: $toID
                        )

                        if angleMismatch {
                            mismatchWarning
                        }
                    }

                    Color.clear.frame(height: 24)
                }
                .padding(.horizontal, PetaloSpacing.screenHorizontal)
                .padding(.top, PetaloSpacing.md)
            }
            .background(background.ignoresSafeArea())
            .navigationTitle("Compare")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(PetaloColors.Quiet.accent)
                }
            }
            .safeAreaInset(edge: .bottom) {
                bottomCTA
                    .padding(.horizontal, PetaloSpacing.screenHorizontal)
                    .padding(.top, PetaloSpacing.sm)
                    .padding(.bottom, PetaloSpacing.sm)
                    .background(
                        LinearGradient(
                            colors: [.clear, PetaloColors.Bloom.cream.opacity(0.95), PetaloColors.Bloom.cream],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            .onAppear {
                selectedAngle = bestStartingAngle()
                applyDefaultSelection()
            }
            // When the user swaps angle filter, re-seed the from/to
            // pair against the new sub-series so the picker is
            // immediately functional in the new angle.
            .onChange(of: selectedAngle) { _, _ in
                applyDefaultSelection()
            }
        }
    }

    // MARK: - Angle filter row

    /// Reuses the existing `AngleSegmentedControl` from the Timeline
    /// tab — same chip styling, same per-angle counts, so the user's
    /// "I know where I am" reflex carries over from the grid into
    /// the picker.
    private var angleFilterRow: some View {
        AngleSegmentedControl(
            selection: $selectedAngle,
            counts: angleCounts
        )
        .padding(.horizontal, -2) // align scroll content with section padding
    }

    private var emptyAngleState: some View {
        VStack(spacing: PetaloSpacing.sm) {
            PetalMark(size: 56, rotation: .degrees(-4)).opacity(0.7)
            Text("No \(selectedAngle.label.lowercased()) photos yet.")
                .font(.system(.subheadline, design: .default))
                .foregroundStyle(PetaloColors.Quiet.labelSecondary)
            Text("Take a few \(selectedAngle.shortNoun) photos to compare them here.")
                .font(.system(.footnote, design: .default))
                .foregroundStyle(PetaloColors.Quiet.labelSecondary.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PetaloSpacing.xxl)
    }

    // MARK: - Sections

    @ViewBuilder
    private func section(eyebrow: String, subtitle: String, selectedID: Binding<UUID?>) -> some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Text(eyebrow)
                    .font(.system(size: 11, weight: .semibold, design: .default))
                    .tracking(0.8)
                    .foregroundStyle(PetaloColors.Quiet.accent)
                Text(subtitle)
                    .font(.system(.subheadline, design: .default))
                    .foregroundStyle(PetaloColors.Bloom.inkSoft)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: PetaloSpacing.sm) {
                    ForEach(sortedPhotos) { photo in
                        ComparePickerThumb(
                            photo: photo,
                            isSelected: selectedID.wrappedValue == photo.id
                        )
                        .onTapGesture {
                            HapticEngine.shared.fire(.petalTapSecondary)
                            selectedID.wrappedValue = photo.id
                        }
                    }
                }
                .padding(.horizontal, 2)
                .padding(.vertical, 4)
            }
        }
    }

    // MARK: - Angle filter helpers

    /// Photos in the currently-selected angle. Drives both rails and
    /// `sortedPhotos`. Returning a filtered slice means the user's
    /// pick from FROM and the pick from TO are guaranteed to be the
    /// same angle, which is what they almost always want — the
    /// mismatch warning still exists as a backstop for the rare
    /// case of an angle change between selecting FROM and switching
    /// the filter.
    private var angleFilteredPhotos: [PhotoAsset] {
        photos.filter { $0.angle == selectedAngle }
    }

    /// Per-angle count for the segmented control so chips show
    /// "Front 12 / Hairline 2 / Part 0 / Crown 0" — same UX the
    /// Timeline tab uses.
    private var angleCounts: [PhotoAngle: Int] {
        var dict: [PhotoAngle: Int] = [:]
        for angle in PhotoAngle.allCases { dict[angle] = 0 }
        for p in photos { dict[p.angle, default: 0] += 1 }
        return dict
    }

    /// On open, prefer the angle the user has the most material in
    /// (so the picker is immediately useful). Tiebreaker: declared
    /// order in `PhotoAngle.allCases` (front first).
    private func bestStartingAngle() -> PhotoAngle {
        let countsByAngle = angleCounts
        return AngleSegmentedControl.displayedAngles
            .max(by: { (countsByAngle[$0] ?? 0) < (countsByAngle[$1] ?? 0) })
            ?? .front
    }

    // MARK: - Bottom CTA

    private var bottomCTA: some View {
        Button {
            guard let from, let to else { return }
            HapticEngine.shared.fire(.petalTap)
            AnalyticsService.shared.track(.compareWeeks(fromWeek: from.week, toWeek: to.week))
            onCompare(from, to)
        } label: {
            HStack {
                Text("Compare")
                Image(systemName: "arrow.right")
            }
        }
        .buttonStyle(.petaloPrimary)
        .disabled(from == nil || to == nil)
        .opacity(from == nil || to == nil ? 0.55 : 1.0)
    }

    // MARK: - Background

    private var background: some View {
        ZStack {
            PetaloColors.Bloom.cream
            RadialGradient(
                colors: [PetaloColors.Bloom.peach.opacity(0.35), .clear],
                center: .topTrailing,
                startRadius: 0,
                endRadius: 380
            )
        }
    }

    // MARK: - Mismatch warning

    private var mismatchWarning: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(PetaloColors.Bloom.gold)
            Text("These are different angles. Pick two of the same angle for a cleaner comparison.")
                .font(.system(.footnote, design: .default))
                .foregroundStyle(PetaloColors.Bloom.ink)
                .multilineTextAlignment(.leading)
            Spacer()
        }
        .padding(PetaloSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(PetaloColors.Bloom.gold.opacity(0.12))
        )
    }

    // MARK: - Computed

    /// Now scoped to the angle-filtered set so both rails only show
    /// photos from the currently-selected angle. Cross-angle
    /// comparisons aren't useful (the hair geometry is different)
    /// and the existing mismatch warning still catches the rare
    /// edge case where a user changes filter between selections.
    private var sortedPhotos: [PhotoAsset] {
        angleFilteredPhotos.sorted(by: { $0.captureDate < $1.captureDate })
    }

    private var from: PhotoAsset? { photos.first(where: { $0.id == fromID }) }
    private var to: PhotoAsset? { photos.first(where: { $0.id == toID }) }

    private var angleMismatch: Bool {
        guard let from, let to else { return false }
        return from.angle != to.angle
    }

    private func applyDefaultSelection() {
        guard !sortedPhotos.isEmpty else {
            fromID = nil
            toID = nil
            return
        }
        // Spec: oldest + most recent within the currently-selected
        // angle. Since `sortedPhotos` is already angle-filtered,
        // first + last is sufficient.
        fromID = sortedPhotos.first?.id
        toID   = sortedPhotos.last?.id
    }
}

// MARK: - PhotoAngle copy helpers

private extension PhotoAngle {
    /// Lowercase one-word noun used inside body copy ("a few hairline
    /// photos"). Distinct from `label` ("Hairline") which is title-
    /// cased for chip labels.
    var shortNoun: String {
        switch self {
        case .front:    return "front"
        case .hairline: return "hairline"
        case .part:     return "part"
        case .crown:    return "crown"
        }
    }
}

// MARK: - Thumb

private struct ComparePickerThumb: View {
    let photo: PhotoAsset
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 4) {
            Group {
                if let ui = UIImage(data: photo.imageData) {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFill()
                } else {
                    PetaloColors.Bloom.peach
                        .overlay(PetalMark(size: 22))
                }
            }
            .frame(width: 84, height: 112)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(
                        isSelected ? PetaloColors.Quiet.accent
                                   : PetaloColors.Bloom.peach.opacity(0.4),
                        lineWidth: isSelected ? 2.5 : 0.5
                    )
            )
            .shadow(
                color: isSelected ? PetaloColors.Bloom.roseDeep.opacity(0.30) : .clear,
                radius: 10, x: 0, y: 6
            )
            .scaleEffect(isSelected ? 1.04 : 1.0)
            .animation(.spring(response: 0.32, dampingFraction: 0.78), value: isSelected)

            Text("WK \(photo.week)")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(0.4)
                .foregroundStyle(isSelected ? PetaloColors.Quiet.accent : PetaloColors.Bloom.inkSoft)
        }
        .accessibilityLabel("Week \(photo.week), \(photo.angle.label)")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

// MARK: - Preview

#Preview {
    ComparePickerView(photos: previewPhotos(), onCompare: { _, _ in })
}

private func previewPhotos() -> [PhotoAsset] {
    let calendar = Calendar.current
    let now = Date.now
    return (1...8).map { week in
        let date = calendar.date(byAdding: .weekOfYear, value: -(9 - week), to: now) ?? now
        return PhotoAsset(
            week: week,
            angle: .front,
            captureDate: date,
            imageData: Data()
        )
    }
}

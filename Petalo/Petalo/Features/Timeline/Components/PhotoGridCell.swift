//
//  PhotoGridCell.swift
//  Petalo — Features / Timeline / Components
//
//  Single cell in the Timeline photo grid.
//
//      ┌──────────┐
//      │          │
//      │  photo   │   ← 3:4 portrait, rounded 14pt corners
//      │          │
//      │       •  │   ← optional note dot, bottom-right (subtle)
//      ├──────────┤
//      │ WK 14    │   ← caption: week label
//      └──────────┘
//
//  Brand §7.3 — soft 16pt corner, no harsh chrome. The photo itself fills
//  to fit so the user's framing is honored (no auto-crops).
//

import SwiftUI

struct PhotoGridCell: View {

    let photo: PhotoAsset
    /// When `true`, the cell renders a sage outline to indicate it's the
    /// most recent capture in the grid.
    var isLatest: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            thumb
            caption
        }
        .padding(.bottom, 2)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Week \(photo.week), \(photo.angle.label), captured \(captionDate)")
    }

    // MARK: - Thumb

    private var thumb: some View {
        ZStack(alignment: .bottomTrailing) {
            Group {
                if let ui = UIImage(data: photo.imageData) {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFill()
                } else {
                    PetaloColors.Bloom.peach
                        .overlay(PetalMark(size: 28, rotation: .degrees(-6)).opacity(0.6))
                }
            }
            .aspectRatio(3.0/4.0, contentMode: .fill)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        isLatest ? PetaloColors.Quiet.sage.opacity(0.65)
                                 : PetaloColors.Bloom.peach.opacity(0.35),
                        lineWidth: isLatest ? 1.5 : 0.5
                    )
            )
            .shadow(
                color: PetaloColors.Bloom.roseDeep.opacity(isLatest ? 0.18 : 0.06),
                radius: isLatest ? 10 : 5, x: 0, y: 4
            )

            if photo.note?.isEmpty == false {
                noteDot
                    .padding(6)
            }
        }
    }

    private var noteDot: some View {
        Circle()
            .fill(Color.white)
            .frame(width: 16, height: 16)
            .overlay(
                Image(systemName: "text.quote")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(PetaloColors.Bloom.roseDeep)
            )
            .shadow(color: .black.opacity(0.18), radius: 4, x: 0, y: 2)
    }

    // MARK: - Caption

    private var caption: some View {
        HStack(spacing: 5) {
            Text("WK \(photo.week)")
                .font(.system(size: 12, weight: .semibold, design: .default))
                .tracking(0.6)
                .foregroundStyle(isLatest ? PetaloColors.Quiet.sage : PetaloColors.Bloom.inkSoft)
            if isLatest {
                Text("· latest")
                    .font(.system(.caption2, design: .default))
                    .foregroundStyle(PetaloColors.Quiet.sage.opacity(0.85))
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4)
    }

    private var captionDate: String {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f.string(from: photo.captureDate)
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        let photo = PhotoAsset(
            week: 14,
            angle: .front,
            captureDate: .now,
            note: "felt thinner today",
            imageData: Data()
        )
        HStack(spacing: 8) {
            PhotoGridCell(photo: photo)
            PhotoGridCell(photo: photo, isLatest: true)
        }
        .padding(PetaloSpacing.screenHorizontal)
    }
}

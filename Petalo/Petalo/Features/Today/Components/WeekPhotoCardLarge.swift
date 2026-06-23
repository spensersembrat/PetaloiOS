//
//  WeekPhotoCardLarge.swift
//  Petalo — Features / Today / Components
//
//  The single most important retention card on Today (Flows §10 + §7).
//  Wears the same warm card chrome as everything else on Today, but its job
//  is *the photo* — so the visual always reads "tap me to take this week."
//
//  Two states:
//
//    EMPTY                                  CAPTURED
//    ┌────────────────────────┐             ┌────────────────────────┐
//    │ WEEK 16                │             │ WEEK 16 · CAPTURED ✓   │
//    │ Your week 16 photo     │             │ ⟶ See it on timeline   │
//    │ is ready when you are. │             │                        │
//    │                        │             │   [tiny week thumb]    │
//    │ [   Take it   ]        │             │   captured Mon Apr 6   │
//    └────────────────────────┘             └────────────────────────┘
//
//  Spec: Flows §10 / §11. CTA "Take it" launches F-PHOTO; on captured-state
//  the row's primary tap deep-links into Timeline (S-TL-01) scrolled to today.
//

import SwiftUI

struct WeekPhotoCardLarge: View {

    /// The user's current week of recovery (1-indexed, from signup).
    let currentWeek: Int

    /// Latest photo for this week, if one exists. Drives the captured state.
    let latestPhotoThisWeek: PhotoAsset?

    /// Tap of the primary action in *empty* state — caller routes into F-PHOTO.
    let onTakePhoto: () -> Void

    /// Tap of the captured row — caller routes into Timeline scrolled to today.
    let onOpenTimeline: () -> Void

    var body: some View {
        Group {
            if let photo = latestPhotoThisWeek {
                capturedState(photo: photo)
            } else {
                emptyState
            }
        }
        .padding(PetaloSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.lg) {
            header(eyebrow: "WEEK \(currentWeek)", accent: PetaloColors.Quiet.accent)

            HStack(alignment: .top, spacing: PetaloSpacing.md) {
                VStack(alignment: .leading, spacing: PetaloSpacing.xxs) {
                    Text("Your week \(currentWeek) photo is ready when you are.")
                        .font(PetaloTypography.Bloom.title(20))
                        .foregroundStyle(PetaloColors.Quiet.label)
                        .lineLimit(3)
                        .minimumScaleFactor(0.85)
                    Text("Same time, same place. 60 seconds.")
                        .font(.system(.subheadline, design: .default))
                        .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                }
                Spacer(minLength: 8)
                cameraOrb
            }

            Button(action: {
                HapticEngine.shared.fire(.petalTap)
                AnalyticsService.shared.track(.todayCardTapped(cardID: "week_photo_take"))
                onTakePhoto()
            }) {
                Text("Take it")
            }
            .buttonStyle(.petaloPrimary)
        }
    }

    // MARK: - Captured state

    private func capturedState(photo: PhotoAsset) -> some View {
        Button(action: {
            HapticEngine.shared.fire(.petalTapSecondary)
            AnalyticsService.shared.track(.todayCardTapped(cardID: "week_photo_open"))
            onOpenTimeline()
        }) {
            VStack(alignment: .leading, spacing: PetaloSpacing.md) {
                header(eyebrow: "WEEK \(currentWeek) · CAPTURED", accent: PetaloColors.Quiet.sage)

                HStack(alignment: .center, spacing: PetaloSpacing.md) {
                    photoThumb(photo: photo)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("See it on your timeline")
                            .font(PetaloTypography.Bloom.title(20))
                            .foregroundStyle(PetaloColors.Quiet.label)
                            .lineLimit(2)
                            .minimumScaleFactor(0.85)
                        Text("Captured \(captureDateString(photo.captureDate))")
                            .font(.system(.subheadline, design: .default))
                            .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold, design: .default))
                        .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                }
            }
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
    }

    // MARK: - Shared parts

    @ViewBuilder
    private func header(eyebrow: String, accent: Color) -> some View {
        HStack(spacing: 8) {
            Text(eyebrow)
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(0.8)
                .foregroundStyle(accent)
            Spacer()
            PetalMark(size: 18, rotation: .degrees(-6))
                .opacity(0.55)
        }
    }

    private var cameraOrb: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [PetaloColors.Bloom.peach, PetaloColors.Bloom.dustyRose],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 56, height: 56)
                .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.25), radius: 10, x: 0, y: 6)
            Image(systemName: "camera.fill")
                .font(.system(size: 22, weight: .medium, design: .default))
                .foregroundStyle(Color.white)
        }
    }

    @ViewBuilder
    private func photoThumb(photo: PhotoAsset) -> some View {
        if let ui = UIImage(data: photo.imageData) {
            Image(uiImage: ui)
                .resizable()
                .scaledToFill()
                .frame(width: 64, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.white.opacity(0.8), lineWidth: 1)
                )
                .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.20), radius: 6, x: 0, y: 4)
        } else {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(PetaloColors.Bloom.peach)
                .frame(width: 64, height: 80)
                .overlay(PetalMark(size: 28, rotation: .degrees(-8)).opacity(0.7))
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(PetaloColors.Quiet.backgroundSecondary)
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(PetaloColors.Bloom.peach.opacity(0.35), lineWidth: 0.5)
            )
            .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.06),
                    radius: 16, x: 0, y: 6)
    }

    private func captureDateString(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "EEE MMM d"
        return f.string(from: date)
    }
}

// MARK: - Preview

#Preview("Empty · week 16") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        WeekPhotoCardLarge(
            currentWeek: 16,
            latestPhotoThisWeek: nil,
            onTakePhoto: {},
            onOpenTimeline: {}
        )
        .padding(PetaloSpacing.screenHorizontal)
    }
}

#Preview("Captured · week 16") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        WeekPhotoCardLarge(
            currentWeek: 16,
            latestPhotoThisWeek: .init(
                week: 16,
                angle: .front,
                captureDate: .now,
                imageData: Data()
            ),
            onTakePhoto: {},
            onOpenTimeline: {}
        )
        .padding(PetaloSpacing.screenHorizontal)
    }
}

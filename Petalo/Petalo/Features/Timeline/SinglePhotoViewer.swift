//
//  SinglePhotoViewer.swift
//  Petalo — Features / Timeline (S-TL-02)
//
//  Single-photo viewer pushed from a Timeline grid cell tap. The photo is
//  the hero (Brand §11) — chrome stays minimal:
//
//      WK 14 · Front                              [ Compare ]   ← top header
//      ─────────────────────────────────────────────────────
//      ┌───────────────────────────────────────────────────┐
//      │                                                   │
//      │                                                   │
//      │                photo (full bleed)                 │
//      │                                                   │
//      │                                                   │
//      └───────────────────────────────────────────────────┘
//      Captured Mon Apr 6 · 2:14 pm                                ← metadata
//
//      A note to your future self.                                ← editable
//      [ tap to add a quiet note ]
//
//  The "Compare" header action presets this photo as the From or To side
//  depending on whether it's an older or newer photo (older = From).
//

import SwiftUI

struct SinglePhotoViewer: View {

    let photo: PhotoAsset
    /// Caller injects a closure that opens F-COMPARE with this photo
    /// preselected on the appropriate side.
    let onCompareFromHere: () -> Void

    @State private var noteDraft: String
    @State private var isEditingNote: Bool = false
    @FocusState private var noteFocused: Bool

    init(photo: PhotoAsset, onCompareFromHere: @escaping () -> Void) {
        self.photo = photo
        self.onCompareFromHere = onCompareFromHere
        self._noteDraft = State(initialValue: photo.note ?? "")
    }

    var body: some View {
        ScrollView {
            VStack(spacing: PetaloSpacing.lg) {
                heroImage
                metaRow
                noteBlock
                Color.clear.frame(height: 40)
            }
            .padding(.horizontal, PetaloSpacing.screenHorizontal)
            .padding(.top, PetaloSpacing.md)
        }
        .background(pageBackground.ignoresSafeArea())
        .navigationTitle("WK \(photo.week) · \(AngleSegmentedControl.shortLabel(photo.angle))")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    HapticEngine.shared.fire(.petalTapSecondary)
                    onCompareFromHere()
                } label: {
                    Label("Compare", systemImage: "arrow.left.and.right")
                        .labelStyle(.titleOnly)
                        .foregroundStyle(PetaloColors.Quiet.accent)
                }
            }
        }
        .onChange(of: noteFocused) { _, focused in
            isEditingNote = focused
            if !focused { commitNote() }
        }
    }

    // MARK: - Background

    private var pageBackground: some View {
        ZStack {
            PetaloColors.Bloom.cream
            RadialGradient(
                colors: [PetaloColors.Bloom.peach.opacity(0.40), .clear],
                center: .top,
                startRadius: 0,
                endRadius: 380
            )
        }
    }

    // MARK: - Hero

    private var heroImage: some View {
        Group {
            if let ui = UIImage(data: photo.imageData) {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFit()
            } else {
                ZStack {
                    PetaloColors.Bloom.peach
                    PetalMark(size: 80)
                }
                .aspectRatio(3.0/4.0, contentMode: .fit)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.65), lineWidth: 1)
        )
        .shadow(color: PetaloColors.Bloom.roseDeep.opacity(0.20),
                radius: 24, x: 0, y: 16)
    }

    // MARK: - Meta

    private var metaRow: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(photo.angle.label)
                    .font(.system(.subheadline, design: .default).weight(.semibold))
                    .foregroundStyle(PetaloColors.Bloom.ink)
                Text("Captured \(dateString)")
                    .font(.system(.caption, design: .default))
                    .foregroundStyle(PetaloColors.Bloom.inkSoft)
            }
            Spacer()
            Text("WEEK \(photo.week)")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(0.8)
                .foregroundStyle(PetaloColors.Quiet.accent)
        }
    }

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEE MMM d · h:mm a"
        return f.string(from: photo.captureDate)
    }

    // MARK: - Note (S-TL-03 inline)

    private var noteBlock: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.xs) {
            Text("A NOTE TO YOUR FUTURE SELF")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(0.8)
                .foregroundStyle(PetaloColors.Quiet.accent)

            ZStack(alignment: .topLeading) {
                if noteDraft.isEmpty && !noteFocused {
                    Text("tap to add a quiet note…")
                        .font(.system(.body, design: .default))
                        .foregroundStyle(PetaloColors.Bloom.inkSoft.opacity(0.6))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 14)
                }
                TextEditor(text: $noteDraft)
                    .focused($noteFocused)
                    .font(.system(.body, design: .default))
                    .foregroundStyle(PetaloColors.Bloom.ink)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .frame(minHeight: 96)
                    .background(Color.clear)
            }
            .background(noteBackground)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { noteFocused = false }
                        .foregroundStyle(PetaloColors.Quiet.accent)
                }
            }
        }
    }

    private var noteBackground: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(PetaloColors.Quiet.backgroundSecondary)
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(PetaloColors.Bloom.peach.opacity(0.35), lineWidth: 0.5)
            )
    }

    // MARK: - Persist

    private func commitNote() {
        let trimmed = noteDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        photo.note = trimmed.isEmpty ? nil : trimmed
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        SinglePhotoViewer(
            photo: PhotoAsset(
                week: 14,
                angle: .front,
                captureDate: .now,
                note: "felt thinner at the part today",
                imageData: Data()
            ),
            onCompareFromHere: {}
        )
    }
}

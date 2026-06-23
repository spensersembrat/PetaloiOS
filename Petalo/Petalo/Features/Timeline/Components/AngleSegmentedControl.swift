//
//  AngleSegmentedControl.swift
//  Petalo — Features / Timeline / Components
//
//  Custom angle filter — replaces UIKit's segmented control. Renders as a row
//  of pill chips with the selected one wearing the warm accent fill.
//
//      [ Front ] [ Hairline ]
//
//  Spec: Flows §11 S-TL-01. We surface only the two angles that matter for
//  the postpartum recovery story — Front and Hairline. `PhotoAngle` still
//  carries `.part` / `.crown` for the data model, but they're intentionally
//  not offered in the picker. Any angle with zero photos is still selectable
//  so she can see the empty state.
//

import SwiftUI

struct AngleSegmentedControl: View {

    @Binding var selection: PhotoAngle
    /// Per-angle photo counts so we can dim angles that have no captures.
    let counts: [PhotoAngle: Int]

    /// Angles offered in the Timeline picker. Deliberately a curated subset
    /// of `PhotoAngle.allCases` — `.part` / `.crown` remain in the model but
    /// are hidden from the UI.
    static let displayedAngles: [PhotoAngle] = [.front, .hairline]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: PetaloSpacing.xs) {
                ForEach(Self.displayedAngles) { angle in
                    chip(for: angle)
                }
            }
            .padding(.horizontal, 2)
        }
    }

    @ViewBuilder
    private func chip(for angle: PhotoAngle) -> some View {
        let isSelected = selection == angle
        let count = counts[angle] ?? 0
        let isEmpty = count == 0

        Button {
            HapticEngine.shared.fire(.petalTapSecondary)
            withAnimation(.easeOut(duration: 0.18)) { selection = angle }
        } label: {
            HStack(spacing: 6) {
                Text(Self.shortLabel(angle))
                    .font(.system(.subheadline, design: .default).weight(isSelected ? .semibold : .medium))
                    .foregroundStyle(isSelected ? Color.white : PetaloColors.Quiet.label)
                if count > 0 {
                    Text("\(count)")
                        .font(.system(.caption2, design: .rounded).weight(.semibold))
                        .foregroundStyle(isSelected ? Color.white.opacity(0.85) : PetaloColors.Quiet.labelSecondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            Capsule().fill(
                                isSelected ? Color.white.opacity(0.20)
                                           : PetaloColors.Bloom.peach.opacity(0.45)
                            )
                        )
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(background(for: angle, selected: isSelected))
            .opacity(isEmpty && !isSelected ? 0.55 : 1.0)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(angle.label), \(count) photo\(count == 1 ? "" : "s")")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private func background(for angle: PhotoAngle, selected: Bool) -> some View {
        Capsule()
            .fill(selected ? PetaloColors.Quiet.accent : PetaloColors.Quiet.backgroundSecondary)
            .overlay(
                Capsule().stroke(
                    selected ? Color.white.opacity(0.25)
                             : PetaloColors.Bloom.peach.opacity(0.35),
                    lineWidth: 0.5
                )
            )
            .shadow(
                color: selected ? PetaloColors.Bloom.roseDeep.opacity(0.20) : .clear,
                radius: 8, x: 0, y: 4
            )
    }

    /// Brand voice — "Front" not "Front of head" in a chip.
    static func shortLabel(_ angle: PhotoAngle) -> String {
        switch angle {
        case .front:    return "Front"
        case .hairline: return "Hairline"
        case .part:     return "Part"
        case .crown:    return "Crown"
        }
    }
}

// MARK: - Preview

#Preview {
    struct Wrap: View {
        @State private var selection: PhotoAngle = .front
        var body: some View {
            ZStack {
                PetaloColors.Quiet.background.ignoresSafeArea()
                VStack(spacing: 24) {
                    AngleSegmentedControl(
                        selection: $selection,
                        counts: [.front: 9, .hairline: 2]
                    )
                    Text("Selected: \(selection.label)")
                        .font(.subheadline)
                        .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                }
                .padding(PetaloSpacing.screenHorizontal)
            }
        }
    }
    return Wrap()
}

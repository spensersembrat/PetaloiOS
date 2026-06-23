//
//  BaselineScreen.swift
//  Petalo — Features / Onboarding (S-OB-06)
//
//  Visual 1–5 scale. Brand commitment (Concept §5): never ask her to count
//  individual hairs. Petals grow with the value — a watercolor cluster, not
//  a number. Dusty-rose Bloom mood — this is the most emotional ask in the
//  quiz.
//

import SwiftUI

struct BaselineScreen: View {

    @Binding var value: Int
    let onContinue: () -> Void
    let onBack: () -> Void
    let progress: ProgressDots

    var body: some View {
        OnboardingScaffold(
            mood: .dustyRose,
            onBack: onBack,
            progress: progress,
            content: {
                VStack(spacing: PetaloSpacing.md) {
                    Text("How would you describe your shedding right now?")
                        .font(PetaloTypography.Bloom.title(28))
                        .foregroundStyle(BloomMood.dustyRose.ink)
                        .multilineTextAlignment(.center)
                        .padding(.top, PetaloSpacing.lg)
                        .padding(.horizontal, PetaloSpacing.xs)

                    PetalScale(value: $value)
                        .padding(.vertical, PetaloSpacing.md)

                    Text(caption(for: value))
                        .font(PetaloTypography.Bloom.body(17))
                        .foregroundStyle(BloomMood.dustyRose.ink)
                        .multilineTextAlignment(.center)
                        .frame(minHeight: 48)
                        .transition(.opacity)
                        .id(value)
                        .animation(.easeInOut(duration: 0.2), value: value)
                        .padding(.horizontal, PetaloSpacing.md)
                }
            },
            footer: {
                Button("Continue", action: onContinue)
                    .buttonStyle(.petaloPrimary)
            }
        )
    }

    private func caption(for v: Int) -> String {
        switch v {
        case 1: return "Barely any."
        case 2: return "A little. Normal day."
        case 3: return "Noticeable."
        case 4: return "More than usual. Peak shedding territory."
        default: return "A lot. Peak day."
        }
    }
}

/// 5 tappable petal clusters. The selected one is highlighted with a soft
/// halo and reads as a cluster of growing petals, not a numbered tick.
private struct PetalScale: View {

    @Binding var value: Int

    var body: some View {
        HStack(spacing: PetaloSpacing.sm) {
            ForEach(1...5, id: \.self) { tick in
                Button {
                    HapticEngine.shared.fire(.shedTick)
                    value = tick
                } label: {
                    petalCluster(level: tick, selected: value == tick)
                        .frame(width: 56, height: 80)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Level \(tick) of 5")
                .accessibilityAddTraits(value == tick ? .isSelected : [])
            }
        }
    }

    private func petalCluster(level: Int, selected: Bool) -> some View {
        ZStack {
            if selected {
                Circle()
                    .fill(Color.white.opacity(0.25))
                    .frame(width: 64, height: 64)
            }
            VStack(spacing: 2) {
                ZStack {
                    PetalMark(size: 24 + CGFloat(level) * 4, rotation: .degrees(-6))
                    if level >= 3 {
                        PetalMark(size: 18 + CGFloat(level) * 3, rotation: .degrees(22))
                            .offset(x: 10, y: -2)
                            .opacity(0.85)
                    }
                    if level >= 4 {
                        PetalMark(size: 14 + CGFloat(level) * 2, rotation: .degrees(-26))
                            .offset(x: -12, y: 4)
                            .opacity(0.7)
                    }
                }
                Text("\(level)")
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(selected ? Color.white : BloomMood.dustyRose.inkSoft)
            }
        }
    }
}

#Preview {
    @Previewable @State var v = 3
    return BaselineScreen(
        value: $v,
        onContinue: {},
        onBack: {},
        progress: ProgressDots(current: 3, total: 6)
    )
}

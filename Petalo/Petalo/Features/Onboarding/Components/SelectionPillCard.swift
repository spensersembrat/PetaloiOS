//
//  SelectionPillCard.swift
//  Petalo — Features / Onboarding / Components
//
//  The QUITTR-style full-width pill row used for multi-select and single-
//  select on every quiz screen. Icon on the left, label center, check on
//  the right. Selected = tinted with `mood.pillAccent`, unselected = soft
//  `mood.pillIdle` wash with a 1px stroke.
//
//  Two convenience presenters wrap the pill:
//   • `PillMultiSelect`  — bound to a `Set<Item>`
//   • `PillSingleSelect` — bound to an `Item?`
//
//  Each `Item` describes itself through the `PillItem` protocol so screens
//  don't have to repeat (label, icon, tint) configuration.
//

import SwiftUI

/// Anything that knows how to render as a SelectionPillCard.
protocol PillItem: Hashable {
    var pillLabel: String { get }
    var pillSymbol: String { get }
    /// Optional per-item accent. If nil, `mood.pillAccent` is used.
    var pillTint: Color? { get }
}

extension PillItem {
    var pillTint: Color? { nil }
}

// MARK: - Base pill

struct SelectionPillCard: View {

    let title: String
    let symbol: String
    let isSelected: Bool
    let mood: BloomMood
    let accent: Color?

    let action: () -> Void

    init(
        title: String,
        symbol: String,
        isSelected: Bool,
        mood: BloomMood,
        accent: Color? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.symbol = symbol
        self.isSelected = isSelected
        self.mood = mood
        self.accent = accent
        self.action = action
    }

    var body: some View {
        Button {
            // `pillSelect` is intentionally heftier than the previous
            // `petalTapSecondary` — feedback was that selections felt
            // too whispery vs. the visible fill/check change. Still
            // sits BELOW `petalTap` (the primary CTA at the bottom of
            // every screen) so the action hierarchy stays legible.
            HapticEngine.shared.fire(.pillSelect)
            action()
        } label: {
            HStack(spacing: PetaloSpacing.md) {
                iconBubble
                Text(title)
                    .font(.system(.body, design: .default).weight(.medium))
                    .foregroundStyle(textColor)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: PetaloSpacing.sm)
                checkBubble
            }
            .padding(.vertical, PetaloSpacing.sm)
            .padding(.horizontal, PetaloSpacing.md)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background(
                Capsule(style: .continuous)
                    .fill(background)
                    // Lift the pill off the gradient so each option reads as
                    // a distinct, tappable card (stronger on the selected one).
                    .shadow(color: Color.black.opacity(isSelected ? 0.14 : 0.07),
                            radius: isSelected ? 10 : 6,
                            x: 0, y: isSelected ? 4 : 2)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(strokeColor, lineWidth: isSelected ? 0 : 1.5)
            )
            .animation(.easeOut(duration: 0.18), value: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: - Parts

    private var resolvedAccent: Color { accent ?? mood.pillAccent }

    private var iconBubble: some View {
        ZStack {
            Circle()
                .fill(isSelected
                      ? Color.white.opacity(0.25)
                      : resolvedAccent.opacity(mood.prefersLightParticles ? 0.85 : 0.95))
                .frame(width: 36, height: 36)
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(isSelected ? Color.white : PetaloColors.Bloom.cream)
        }
    }

    private var checkBubble: some View {
        ZStack {
            Circle()
                .fill(isSelected ? Color.white : Color.white.opacity(0.001))
                .frame(width: 24, height: 24)
            Circle()
                .stroke(isSelected ? Color.clear : mood.inkSoft.opacity(0.35), lineWidth: 1.5)
                .frame(width: 22, height: 22)
            if isSelected {
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(resolvedAccent)
                    // SF Symbol bounce on each selection. Pairs with the
                    // existing `petalTapSecondary` haptic in `action()`
                    // so the chip both *feels* and *looks* picked.
                    .symbolEffect(.bounce, value: isSelected)
            }
        }
    }

    private var background: Color {
        // Selected fill is pushed more saturated so picked vs. unpicked is
        // unmistakable. Light-particle (dark) moods keep a slightly lower
        // opacity because their accent is the bright peach.
        isSelected ? resolvedAccent.opacity(mood.prefersLightParticles ? 0.62 : 0.92) : mood.pillIdle
    }

    private var strokeColor: Color { mood.pillStroke }

    private var textColor: Color {
        if isSelected { return Color.white }
        // Idle pills sit on a light cream/white wash on every mood EXCEPT
        // midnightWarm (a faint white-on-dark fill that stays dark). So dark
        // ink reads best everywhere else — including dustyRose, whose `ink`
        // token is cream for titles-on-gradient but washes out on the pale
        // pill surface (the "hard to read white text" bug).
        return mood == .midnightWarm ? PetaloColors.Bloom.cream : PetaloColors.Bloom.ink
    }
}

// MARK: - Multi-select presenter

struct PillMultiSelect<Item: PillItem & Identifiable>: View {
    let items: [Item]
    @Binding var selection: Set<Item>
    let mood: BloomMood

    var body: some View {
        VStack(spacing: PetaloSpacing.sm) {
            ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                let on = selection.contains(item)
                SelectionPillCard(
                    title: item.pillLabel,
                    symbol: item.pillSymbol,
                    isSelected: on,
                    mood: mood,
                    accent: item.pillTint
                ) {
                    if on { selection.remove(item) } else { selection.insert(item) }
                }
                // Cascade reveal — each pill fades + slides in with a
                // 70ms stagger and fires a tiny haptic tick. Turns the
                // wall of options into a felt sequence.
                .staggeredAppear(index: idx)
            }
        }
    }
}

// MARK: - Single-select presenter

struct PillSingleSelect<Item: PillItem & Identifiable>: View {
    let items: [Item]
    @Binding var selection: Item?
    let mood: BloomMood

    var body: some View {
        VStack(spacing: PetaloSpacing.sm) {
            ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                let on = selection == item
                SelectionPillCard(
                    title: item.pillLabel,
                    symbol: item.pillSymbol,
                    isSelected: on,
                    mood: mood,
                    accent: item.pillTint
                ) {
                    selection = item
                }
                .staggeredAppear(index: idx)
            }
        }
    }
}

// MARK: - Domain conformances
//
// Lives here so the design-system file is the only place that knows how
// each onboarding enum should look. Tweaking icon/tint = one spot.

extension Factor: PillItem {
    var pillLabel: String { label }
    var pillSymbol: String {
        switch self {
        case .breastfeeding:       return "drop.fill"
        case .troubleSleeping:     return "moon.zzz.fill"
        case .highStress:          return "wind"
        case .ironOrVitaminDLow:   return "leaf.fill"
        case .thyroid:             return "stethoscope"
        case .secondOrLaterBaby:   return "figure.2.and.child.holdinghands"
        }
    }
    var pillTint: Color? {
        switch self {
        case .breastfeeding:       return PetaloColors.Bloom.dustyRose
        case .troubleSleeping:     return PetaloColors.Bloom.sage
        case .highStress:          return PetaloColors.Bloom.gold
        case .ironOrVitaminDLow:   return PetaloColors.Bloom.sage
        case .thyroid:             return PetaloColors.Bloom.roseDeep
        case .secondOrLaterBaby:   return PetaloColors.Bloom.peach
        }
    }
}

extension HairTexture: PillItem {
    var pillLabel: String { label }
    var pillSymbol: String {
        switch self {
        case .straight:  return "line.diagonal"
        case .wavy:      return "wave.3.right"
        case .curly:     return "tornado"
        case .coily:     return "circle.hexagongrid.fill"
        }
    }
}

extension HairDensity: PillItem {
    var pillLabel: String { label }
    var pillSymbol: String {
        switch self {
        case .fine:    return "circle.dotted"
        case .medium:  return "circle.grid.2x2.fill"
        case .thick:   return "circle.grid.3x3.fill"
        }
    }
}

// MARK: - v2 onboarding quiz conformances

extension AffectingFactor: PillItem {
    var pillLabel: String { label }
    var pillSymbol: String {
        switch self {
        case .avoidingMirrors:          return "eye.slash.fill"
        case .hidingFromPartner:        return "person.2.slash.fill"
        case .worriedItWontStop:        return "exclamationmark.bubble.fill"
        case .cryingInTheShower:        return "drop.fill"
        case .justCuriousAboutTimeline: return "calendar"
        case .other:                    return "ellipsis.circle.fill"
        }
    }
    // Intentionally no per-item pillTint. The rainbow tints were hard
    // to read on the dustyRose mood (rose-on-rose blends, multi-colour
    // looked busy). Falling back to nil means every pill inherits the
    // mood's pillAccent, giving the screen a unified high-contrast
    // look that pops against the pink background.
}

extension Goal: PillItem {
    var pillLabel: String { label }
    var pillSymbol: String {
        switch self {
        case .proofRegrowing:      return "chart.line.uptrend.xyaxis"
        case .planIcanFollow:      return "list.bullet.clipboard.fill"
        case .stopCatastrophizing: return "heart.circle.fill"
        case .comparePhotos:       return "rectangle.on.rectangle.angled.fill"
        case .understandNormal:    return "book.fill"
        }
    }
    var pillTint: Color? {
        switch self {
        case .proofRegrowing:      return PetaloColors.Bloom.sage
        case .planIcanFollow:      return PetaloColors.Bloom.peach
        case .stopCatastrophizing: return PetaloColors.Bloom.dustyRose
        case .comparePhotos:       return PetaloColors.Bloom.gold
        case .understandNormal:    return PetaloColors.Bloom.sage
        }
    }
}

extension Struggle: PillItem {
    var pillLabel: String { label }
    var pillSymbol: String {
        switch self {
        case .neverThoughtTo:  return "questionmark.circle.fill"
        case .forgotEveryWeek: return "bell.slash.fill"
        case .feltVain:        return "eyes"
        case .didntKnowWhat:   return "magnifyingglass"
        case .feltTooBig:      return "mountain.2.fill"
        }
    }
    var pillTint: Color? {
        switch self {
        case .neverThoughtTo:  return PetaloColors.Bloom.peach
        case .forgotEveryWeek: return PetaloColors.Bloom.gold
        case .feltVain:        return PetaloColors.Bloom.dustyRose
        case .didntKnowWhat:   return PetaloColors.Bloom.sage
        case .feltTooBig:      return PetaloColors.Bloom.roseDeep
        }
    }
}

extension CommitmentLevel: PillItem {
    var pillLabel: String { label }
    var pillSymbol: String {
        switch self {
        case .seeChange:   return "sparkles"
        case .fourWeeks:   return "calendar.badge.clock"
        case .twelveWeeks: return "checkmark.seal.fill"
        }
    }
    var pillTint: Color? {
        switch self {
        case .seeChange:   return PetaloColors.Bloom.gold
        case .fourWeeks:   return PetaloColors.Bloom.peach
        case .twelveWeeks: return PetaloColors.Bloom.roseDeep
        }
    }
}

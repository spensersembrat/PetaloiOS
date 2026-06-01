//
//  ShedTileRow.swift
//  Petalo — Features / Today / Components
//
//  The daily log surface on Today. One 1–5 scale (shedding, the
//  chart-bearing metric) plus three binary "happening today?" chips:
//
//      ┌─────────────────────────────────────────────────┐
//      │ TODAY'S LOG                                     │
//      │ How was today?                                  │
//      │                                                 │
//      │ SHEDDING                                        │
//      │ [1] [2] [3] [4] [5]                             │
//      │ easy ─── a little ─── a lot                     │
//      │                                                 │
//      │ ANYTHING ELSE GOING ON?                         │
//      │ ⚡ Stress · ✦ Itch · 🌙 Sleep issues             │  ← toggle chips
//      └─────────────────────────────────────────────────┘
//
//  Why mixed types
//  ---------------
//  Shedding stays a scale because we plot it and the curve carries
//  meaning. Stress / itch / sleep get downgraded to binary because
//  "is my stress a 3 today?" is honestly noise — the useful signal is
//  *whether* it's happening so we can later correlate with shedding
//  spikes. Brand §3.1 — honest names; binary chips can't lie.
//
//  Display states
//  --------------
//    • UNLOGGED → full picker (scale + 3 chips, all idle).
//    • LOGGED   → collapsed summary chip: shedding value + each active
//      symptom. "Logged today" = `shedding != nil` (the chart-bearing
//      metric); toggling a binary chip alone doesn't count as logging
//      the day. Re-expands on tap so the user can change anything.
//
//  Flows §6 — voice never guilts; "feel free to update" not "tap to fix".
//

import SwiftUI

struct ShedTileRow: View {

    /// Authoritative ShedLog for today, if one exists. Nil before the
    /// user has tapped anything. The picker reads its current state
    /// from this; writes go through the callbacks.
    let log: ShedLog?

    /// Caller persists the shedding pick (creates the ShedLog row on
    /// first tap of the day, updates `value` otherwise).
    let onShedSelect: (Int) -> Void

    /// Caller flips the appropriate Bool field on today's ShedLog,
    /// creating the row if needed (so the user can toggle a chip
    /// even before they've picked a shedding value).
    let onBinaryToggle: (ShedBinaryMetric) -> Void

    /// Expanded/collapsed UI state. Default mirrors `log?.value`:
    /// shedding unset → expanded, shedding set → collapsed.
    @State private var isExpanded: Bool

    init(
        log: ShedLog?,
        onShedSelect: @escaping (Int) -> Void,
        onBinaryToggle: @escaping (ShedBinaryMetric) -> Void
    ) {
        self.log = log
        self.onShedSelect = onShedSelect
        self.onBinaryToggle = onBinaryToggle
        self._isExpanded = State(initialValue: (log?.value == nil))
    }

    /// Tracks whether the user opened the row this session by tapping
    /// the collapsed summary. We use this (along with `log?.value`) to
    /// decide whether a shed pick should auto-collapse the row. Day-1
    /// behaviour: stay open after picking so the user can also tap
    /// itch / stress / sleep chips without the card snapping shut.
    @State private var openedManually = false

    var body: some View {
        Group {
            if isExpanded {
                expandedContent
            } else {
                collapsedSummary
            }
        }
        .padding(PetaloSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
        .animation(.spring(response: 0.35, dampingFraction: 0.84), value: isExpanded)
        .onChange(of: log?.value) { oldShed, newShed in
            // External reset (day rolled over, debug "Reset today's log",
            // etc.) — re-open the picker so the next pick has somewhere
            // to land. Setting a new value is handled by `autoCollapseIfReady`
            // below so it can ALSO see the binary chips' state.
            if oldShed != nil, newShed == nil {
                isExpanded = true
            }
            autoCollapseIfReady()
        }
        .onChange(of: binaryFingerprint) { _, _ in
            autoCollapseIfReady()
        }
    }

    /// Compact representation of the four binary flags so `.onChange`
    /// fires whenever any of them flips. Concatenating into a string
    /// is cheap and avoids needing a custom Equatable wrapper.
    private var binaryFingerprint: String {
        guard let log else { return "----" }
        return "\(log.itchActive)|\(log.stressActive)|\(log.sleepIssuesActive)|\(log.noneActive)"
    }

    /// Collapse the picker once the user has committed to BOTH a
    /// shedding value AND any binary signal (a symptom OR the
    /// affirmative "None"). Plays a ceremonial haptic on the
    /// transition so it feels like the day is sealed, not just
    /// dismissed. Idempotent — bails if already collapsed.
    private func autoCollapseIfReady() {
        guard isExpanded,
              let log,
              log.value != nil,
              log.hasAnyBinarySignal else { return }
        HapticEngine.shared.fire(.commitmentSeal)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.82)) {
            isExpanded = false
            openedManually = false
        }
    }

    // MARK: - Collapsed summary

    private var collapsedSummary: some View {
        Button {
            HapticEngine.shared.fire(.petalTapSecondary)
            isExpanded = true
        } label: {
            HStack(alignment: .top, spacing: PetaloSpacing.sm) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("LOGGED TODAY")
                        .font(.system(size: 10, weight: .semibold, design: .default))
                        .tracking(0.8)
                        .foregroundStyle(PetaloColors.Quiet.accent)
                    summaryRow
                }
                Spacer(minLength: PetaloSpacing.xs)
                editAffordance
            }
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .accessibilityLabel(accessibilitySummaryLabel)
    }

    /// Tight chevron-in-pill instead of a "Tap to update" caption + icon
    /// column. The verbose label was stealing horizontal room from the
    /// chips, so they squeezed into character-per-line stacks. The card
    /// itself is the tap target — the chevron is enough signal.
    private var editAffordance: some View {
        Image(systemName: "chevron.down")
            .font(.system(size: 11, weight: .semibold, design: .default))
            .foregroundStyle(PetaloColors.Quiet.labelSecondary)
            .frame(width: 28, height: 28)
            .background(
                Circle().fill(PetaloColors.Bloom.cream.opacity(0.55))
            )
            .overlay(
                Circle().stroke(PetaloColors.Bloom.peach.opacity(0.35), lineWidth: 0.5)
            )
            .accessibilityHidden(true)
    }

    /// Shedding chip + a chip per *active* binary symptom only.
    /// Inactive symptoms are deliberately not shown in the summary so
    /// the row stays scannable — the affirmative information is what
    /// matters ("Stress today: yes" not "Stress today: no").
    ///
    /// Uses `FlowLayout` (not `HStack`) so chips wrap to a second line
    /// instead of squeezing — chips are `.fixedSize` atoms; the row
    /// grows vertically before it'll truncate horizontally.
    private var summaryRow: some View {
        FlowLayout(spacing: 8, lineSpacing: 6) {
            if let shed = log?.value {
                shedChip(value: shed)
            }
            ForEach(ShedBinaryMetric.allCases) { metric in
                if log?.isActive(for: metric) == true {
                    binaryChipInline(metric: metric)
                }
            }
        }
    }

    private func shedChip(value: Int) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(ShedTileRow.dotColor(for: value))
                .frame(width: 14, height: 14)
                .overlay(Circle().stroke(Color.white.opacity(0.6), lineWidth: 0.5))
            Text("Shedding \(value)")
                .font(.system(size: 12, weight: .semibold, design: .default))
                .foregroundStyle(PetaloColors.Quiet.label)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule().fill(PetaloColors.Bloom.cream.opacity(0.6))
        )
        .overlay(
            Capsule().stroke(PetaloColors.Bloom.peach.opacity(0.4), lineWidth: 0.5)
        )
        .fixedSize(horizontal: true, vertical: false)
    }

    private func binaryChipInline(metric: ShedBinaryMetric) -> some View {
        HStack(spacing: 4) {
            Image(systemName: metric.symbolName)
                .font(.system(size: 10, weight: .semibold))
            Text(metric.summaryLabel)
                .font(.system(size: 12, weight: .semibold, design: .default))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
        }
        .foregroundStyle(PetaloColors.Bloom.ink)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            // `.none` is a neutral "all clear" signal, not an
            // affirmative symptom — render it in the calm sage family
            // so the user can tell at a glance that "No symptoms"
            // doesn't belong to the rose-tinted symptom group.
            Capsule().fill(metric == .none
                           ? PetaloColors.Bloom.sageMist.opacity(0.55)
                           : PetaloColors.Bloom.dustyRose.opacity(0.35))
        )
        .fixedSize(horizontal: true, vertical: false)
    }

    private var accessibilitySummaryLabel: String {
        var parts: [String] = []
        if let shed = log?.value {
            parts.append("Shedding \(shed) of 5")
        }
        for metric in ShedBinaryMetric.allCases where log?.isActive(for: metric) == true {
            if metric == .none {
                parts.append("No symptoms today")
            } else {
                parts.append("\(metric.label) today")
            }
        }
        if parts.isEmpty { parts.append("Nothing logged yet") }
        return parts.joined(separator: ", ") + ". Tap to update."
    }

    // MARK: - Expanded picker

    @ViewBuilder
    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.lg) {
            header
            shedScaleRow
            binaryChipSection
            doneRow
        }
    }

    /// Done button that lets the user explicitly collapse the row to its
    /// summary state. Only enabled once shedding is set (the row's
    /// minimum required field for a meaningful daily entry). Replaces
    /// the previous auto-collapse-on-pick behavior so that picking a
    /// shedding number doesn't snatch the binary chips out from under
    /// the user's finger.
    @ViewBuilder
    private var doneRow: some View {
        let hasShed = log?.value != nil
        HStack {
            Spacer()
            Button {
                HapticEngine.shared.fire(.gentleComplete)
                withAnimation(.spring(response: 0.35, dampingFraction: 0.84)) {
                    isExpanded = false
                    openedManually = false
                }
            } label: {
                HStack(spacing: 4) {
                    Text(hasShed ? "Done" : "Pick a shedding level")
                        .font(.system(.footnote, design: .default).weight(.semibold))
                    if hasShed {
                        Image(systemName: "chevron.up")
                            .font(.system(size: 10, weight: .semibold))
                    }
                }
                .foregroundStyle(hasShed
                                 ? PetaloColors.Bloom.roseDeep
                                 : PetaloColors.Quiet.labelSecondary)
                .padding(.horizontal, PetaloSpacing.md)
                .padding(.vertical, 8)
                .background(
                    Capsule().fill(hasShed
                                   ? PetaloColors.Bloom.cream.opacity(0.7)
                                   : Color.clear)
                )
                .overlay(
                    Capsule().stroke(hasShed
                                     ? PetaloColors.Bloom.roseDeep.opacity(0.25)
                                     : Color.clear, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .disabled(!hasShed)
        }
        .padding(.top, 4)
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(eyebrow.uppercased())
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(0.8)
                .foregroundStyle(PetaloColors.Quiet.accent)
            Text(headline)
                .font(PetaloTypography.Bloom.title(22))
                .foregroundStyle(PetaloColors.Quiet.label)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
        }
    }

    private var eyebrow: String {
        log?.value == nil ? "Today's log" : "Updating today"
    }

    private var headline: String {
        log?.value == nil ? "How was today?" : "Update anything you like."
    }

    // MARK: - Shedding (1...5 scale row)

    private var shedScaleRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("SHEDDING")
                .font(.system(size: 10, weight: .semibold, design: .default))
                .tracking(0.7)
                .foregroundStyle(PetaloColors.Quiet.accent)

            HStack(spacing: PetaloSpacing.xs) {
                ForEach(1...5, id: \.self) { value in
                    SheddingPillButton(
                        value: value,
                        isSelected: log?.value == value,
                        action: { onShedSelect(value) }
                    )
                }
            }

            HStack {
                Text("easy")
                Spacer()
                Text("a little")
                Spacer()
                Text("a lot")
            }
            .font(.system(size: 10, design: .default).weight(.medium))
            .foregroundStyle(PetaloColors.Quiet.labelSecondary)
            .padding(.horizontal, 4)
        }
    }

    // MARK: - Binary chips section

    private var binaryChipSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ANYTHING ELSE GOING ON?")
                .font(.system(size: 10, weight: .semibold, design: .default))
                .tracking(0.7)
                .foregroundStyle(PetaloColors.Quiet.accent)

            FlowChips(
                metrics: ShedBinaryMetric.allCases,
                isActive: { log?.isActive(for: $0) ?? false },
                onTap: { metric in
                    HapticEngine.shared.fire(.shedTick)
                    onBinaryToggle(metric)
                }
            )
        }
    }

    // MARK: - Card background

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

    // MARK: - Static helpers shared with collapsed dot rendering

    static func label(for value: Int) -> String {
        switch value {
        case 1: return "Easy day"
        case 2: return "A little"
        case 3: return "Noticeable"
        case 4: return "Heavy"
        case 5: return "A lot"
        default: return "—"
        }
    }

    /// Severity → colour. Sage (mild) → roseDeep (heavy).
    static func dotColor(for value: Int) -> Color {
        switch value {
        case 1: return PetaloColors.Bloom.sageMist
        case 2: return PetaloColors.Bloom.peach
        case 3: return PetaloColors.Bloom.dustyRose
        case 4: return PetaloColors.Bloom.roseDeep
        case 5: return PetaloColors.Bloom.roseDeep
        default: return PetaloColors.Quiet.labelSecondary
        }
    }
}

// MARK: - Shedding pill (1...5)

private struct SheddingPillButton: View {

    let value: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticEngine.shared.fire(.shedTick)
            action()
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(fillColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(strokeColor, lineWidth: isSelected ? 1.5 : 0.5)
                    )
                    .shadow(color: shadowColor, radius: isSelected ? 10 : 0, x: 0, y: 4)

                Text("\(value)")
                    .font(.system(.title3, design: .rounded).weight(.semibold))
                    .foregroundStyle(labelColor)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(.spring(response: 0.32, dampingFraction: 0.78), value: isSelected)
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .accessibilityLabel("\(ShedTileRow.label(for: value)), level \(value) of 5")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private var fillColor: Color {
        if isSelected { return selectedFill }
        return PetaloColors.Quiet.background
    }

    private var selectedFill: Color {
        switch value {
        case 1: return PetaloColors.Bloom.sageMist
        case 2: return PetaloColors.Bloom.cream.opacity(0.65)
        case 3: return PetaloColors.Bloom.peach
        case 4: return PetaloColors.Bloom.dustyRose.opacity(0.88)
        case 5: return PetaloColors.Bloom.roseDeep.opacity(0.9)
        default: return PetaloColors.Quiet.background
        }
    }

    private var strokeColor: Color {
        if isSelected { return Color.white.opacity(0.65) }
        return PetaloColors.Bloom.peach.opacity(0.35)
    }

    private var labelColor: Color {
        if isSelected {
            return value >= 4 ? Color.white : PetaloColors.Bloom.ink
        }
        return PetaloColors.Quiet.label
    }

    private var shadowColor: Color {
        guard isSelected else { return .clear }
        switch value {
        case 1: return PetaloColors.Bloom.sage.opacity(0.30)
        case 2, 3: return PetaloColors.Bloom.dustyRose.opacity(0.30)
        default: return PetaloColors.Bloom.roseDeep.opacity(0.35)
        }
    }
}

// MARK: - Binary toggle chip

/// A single "is this happening today?" chip. Idle = outlined sage,
/// active = filled rose. The selected fill colour deliberately matches
/// the upper-mid of the shedding gradient so an active chip feels like
/// the same family of "yes this is happening" signal.
private struct BinaryChip: View {

    let metric: ShedBinaryMetric
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: metric.symbolName)
                    .font(.system(size: 11, weight: .semibold))
                Text(metric.label)
                    .font(.system(size: 13, weight: .semibold, design: .default))
            }
            .foregroundStyle(textColor)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                Capsule().fill(fillColor)
            )
            .overlay(
                Capsule().stroke(strokeColor, lineWidth: isActive ? 0 : 1)
            )
            .shadow(color: shadowColor, radius: isActive ? 6 : 0, x: 0, y: 2)
            .scaleEffect(isActive ? 1.03 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isActive)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(metric.label), \(isActive ? "happening today" : "tap if happening today")")
        .accessibilityAddTraits(isActive ? [.isSelected] : [])
    }

    private var fillColor: Color {
        if isActive {
            // Affirmative chips bloom into rose; "None" blooms into
            // sage so the user gets clear semantic feedback that
            // "None" is a clearing/calming pick, not another symptom.
            return metric == .none
                ? PetaloColors.Quiet.sage
                : PetaloColors.Bloom.dustyRose
        }
        return PetaloColors.Bloom.cream.opacity(0.4)
    }

    private var strokeColor: Color {
        // Idle stroke nudges toward the chip's active hue so the
        // affordance hints at what tapping it will feel like.
        metric == .none
            ? PetaloColors.Quiet.sage.opacity(0.4)
            : PetaloColors.Bloom.peach.opacity(0.5)
    }

    private var textColor: Color {
        isActive ? Color.white : PetaloColors.Bloom.ink
    }

    private var shadowColor: Color {
        guard isActive else { return .clear }
        return metric == .none
            ? PetaloColors.Quiet.sage.opacity(0.25)
            : PetaloColors.Bloom.roseDeep.opacity(0.3)
    }
}

// MARK: - Chip flow layout

/// HStack with wrapping for the three binary chips. Three chips fit on
/// one line on every iPhone we care about, but FlowLayout means we
/// gracefully wrap on Dynamic Type XL+ instead of clipping.
private struct FlowChips: View {

    let metrics: [ShedBinaryMetric]
    let isActive: (ShedBinaryMetric) -> Bool
    let onTap: (ShedBinaryMetric) -> Void

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(metrics) { metric in
                BinaryChip(
                    metric: metric,
                    isActive: isActive(metric),
                    action: { onTap(metric) }
                )
            }
        }
    }
}

// MARK: - Preview

#Preview("Unlogged") {
    ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        ShedTileRow(
            log: nil,
            onShedSelect: { _ in },
            onBinaryToggle: { _ in }
        )
        .padding(PetaloSpacing.screenHorizontal)
    }
}

#Preview("Logged · shedding 3, stress on") {
    let log = ShedLog(date: .now, value: 3, stressActive: true)
    return ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        ShedTileRow(
            log: log,
            onShedSelect: { _ in },
            onBinaryToggle: { _ in }
        )
        .padding(PetaloSpacing.screenHorizontal)
    }
}

#Preview("Logged · all symptoms on") {
    let log = ShedLog(
        date: .now,
        value: 4,
        itchActive: true,
        stressActive: true,
        sleepIssuesActive: true
    )
    return ZStack {
        PetaloColors.Quiet.background.ignoresSafeArea()
        ShedTileRow(
            log: log,
            onShedSelect: { _ in },
            onBinaryToggle: { _ in }
        )
        .padding(PetaloSpacing.screenHorizontal)
    }
}

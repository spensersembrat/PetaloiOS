//
//  TimelineScrubberView.swift
//  Petalo — Features / Timeline / Scrubber (S-TL-SCRUB)
//
//  Full-screen, distraction-free "scrub through every week of this angle"
//  view. Sister surface to F-COMPARE — Compare is for "A vs B," Scrubber
//  is for "show me my whole arc."
//
//  No pinch-zoom, no pan, no two-finger gestures. The only interaction is
//  horizontal scrubbing on the filmstrip at the bottom, plus tap-to-jump
//  on any thumbnail. That's it — keeping the input model dead-simple is
//  the entire point of splitting this out of Compare.
//
//      ┌─────────────────────────────────────┐
//      │ X            WK 8 · Apr 27          │  ← close + caption
//      │                                     │
//      │                                     │
//      │         ┌───────────────┐           │
//      │         │               │           │
//      │         │    photo      │           │  ← scaledToFit hero
//      │         │               │           │
//      │         └───────────────┘           │
//      │                                     │
//      │  ◀  [thumb][thumb][thumb]…   ▶      │  ← scrubber filmstrip
//      │       wk1   wk3   wk5   …           │
//      └─────────────────────────────────────┘
//

import SwiftUI

struct TimelineScrubberView: View {

    /// All photos to scrub through, sorted oldest → newest by capture date.
    let photos: [PhotoAsset]

    @Environment(\.dismiss) private var dismiss

    /// Index of the currently-displayed photo. Defaults to the most recent
    /// (last in the sorted array) — opening the scrubber from "show me
    /// where I am" should land on today's view first.
    @State private var index: Int

    /// Index the user was on when the current drag started — combined with
    /// the cumulative drag offset to compute the live target index.
    @State private var dragStartIndex: Int = 0
    @State private var isDragging: Bool = false

    /// Index the scrubber landed on the *previous* time a haptic fired.
    /// Used to debounce so we only fire haptics on actual week changes,
    /// not on every frame of a fluid drag.
    @State private var lastHapticIndex: Int = -1

    init(photos: [PhotoAsset]) {
        self.photos = photos
        self._index = State(initialValue: max(0, photos.count - 1))
    }

    var body: some View {
        ZStack {
            background.ignoresSafeArea()

            VStack(spacing: 0) {
                topChrome
                    .padding(.horizontal, PetaloSpacing.md)
                    .padding(.top, PetaloSpacing.sm)

                Spacer(minLength: 0)

                hero
                    .padding(.horizontal, PetaloSpacing.lg)

                Spacer(minLength: 0)

                scrubberStrip
                    .padding(.bottom, PetaloSpacing.lg)
            }
        }
        .statusBarHidden()
        .onAppear {
            AnalyticsService.shared.track(
                .scrubberOpened(
                    angle: photos.first?.angle ?? .front,
                    weekCount: photos.count
                )
            )
        }
    }

    // MARK: - Background

    /// Cream → soft sage gradient — matches Compare so the two surfaces
    /// read as siblings rather than strangers.
    private var background: some View {
        LinearGradient(
            colors: [
                PetaloColors.Bloom.cream,
                PetaloColors.Bloom.cream.opacity(0.92),
                PetaloColors.Bloom.sageMist.opacity(0.40),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    // MARK: - Top chrome (close + week caption)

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
            caption
            Spacer()
            // Spacer to balance the close button visually.
            Color.clear.frame(width: 36, height: 36)
        }
    }

    private var caption: some View {
        let p = currentPhoto
        return HStack(spacing: 8) {
            Text("WK \(p.week)")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(0.6)
                .foregroundStyle(PetaloColors.Quiet.accent)
            Text("·")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
            Text(Self.captionDate.string(from: p.captureDate))
                .font(.system(size: 11, weight: .semibold, design: .default))
                .tracking(0.4)
                .foregroundStyle(PetaloColors.Bloom.inkSoft)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(
            Capsule().fill(Color.white.opacity(0.85))
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
        )
        // ContentTransition makes the caption morph on week change instead
        // of slamming. Pairs with the explicit animation on `index`.
        .animation(.easeInOut(duration: 0.18), value: index)
    }

    private static let captionDate: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f
    }()

    // MARK: - Hero photo

    private var hero: some View {
        Group {
            if let ui = UIImage(data: currentPhoto.imageData) {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFit()
            } else {
                PetaloColors.Bloom.peach
                    .overlay(PetalMark(size: 64))
                    .aspectRatio(3.0/4.0, contentMode: .fit)
            }
        }
        // ID-driven so SwiftUI cross-fades between weeks instead of just
        // swapping the bitmap (which reads as a jump).
        .id(currentPhoto.id)
        .transition(.opacity.animation(.easeInOut(duration: 0.18)))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.7), lineWidth: 1)
        )
        .shadow(
            color: PetaloColors.Bloom.roseDeep.opacity(0.18),
            radius: 24, x: 0, y: 14
        )
    }

    // MARK: - Scrubber filmstrip

    private var scrubberStrip: some View {
        GeometryReader { geo in
            let railWidth = geo.size.width - PetaloSpacing.lg * 2
            let stepWidth = railWidth / CGFloat(max(1, photos.count - 1))

            VStack(spacing: 14) {
                progressRail(railWidth: railWidth, stepWidth: stepWidth)
                weekLabels(railWidth: railWidth)
            }
            .padding(.horizontal, PetaloSpacing.lg)
            .frame(maxHeight: .infinity, alignment: .center)
            // The whole strip is the drag surface — gives a fat,
            // forgiving target. The actual rail is only ~6pt tall but
            // taps anywhere in the strip register.
            .contentShape(Rectangle())
            .gesture(scrubGesture(railWidth: railWidth, stepWidth: stepWidth))
        }
        .frame(height: 96)
    }

    private func progressRail(railWidth: CGFloat, stepWidth: CGFloat) -> some View {
        let progress = photos.count <= 1
            ? 1
            : CGFloat(index) / CGFloat(photos.count - 1)
        let knobX = railWidth * progress

        return ZStack(alignment: .leading) {
            // Track
            Capsule()
                .fill(PetaloColors.Bloom.peach.opacity(0.30))
                .frame(height: 6)

            // Filled portion (oldest → current)
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            PetaloColors.Bloom.peach,
                            PetaloColors.Quiet.accent,
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: max(6, knobX), height: 6)

            // Tick marks for each week — tappable dots.
            HStack(spacing: 0) {
                ForEach(Array(photos.enumerated()), id: \.element.id) { i, _ in
                    Button {
                        guard i != index else { return }
                        HapticEngine.shared.fire(.petalTapSecondary)
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                            index = i
                        }
                        AnalyticsService.shared.track(.scrubberLandedOn(week: photos[i].week))
                    } label: {
                        Circle()
                            .fill(i <= index ? Color.white : PetaloColors.Bloom.peach.opacity(0.5))
                            .frame(width: 8, height: 8)
                            .overlay(
                                Circle().stroke(PetaloColors.Bloom.ink.opacity(0.15), lineWidth: 0.5)
                            )
                            .padding(8) // expand hit target
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if i < photos.count - 1 {
                        Color.clear.frame(maxWidth: .infinity)
                    }
                }
            }
            .offset(x: -8) // align dots to the rail edge precisely

            // Knob — the live indicator. Sits on top so it's always visible.
            Circle()
                .fill(Color.white)
                .frame(width: 22, height: 22)
                .overlay(
                    Circle()
                        .stroke(PetaloColors.Quiet.accent, lineWidth: 2.5)
                )
                .shadow(color: .black.opacity(0.16), radius: 4, x: 0, y: 2)
                .offset(x: knobX - 11)
                .scaleEffect(isDragging ? 1.18 : 1.0)
                .animation(.spring(response: 0.28, dampingFraction: 0.82), value: isDragging)
        }
        .animation(.spring(response: 0.32, dampingFraction: 0.82), value: index)
        .frame(width: railWidth, height: 22)
    }

    /// Sparse labels under the rail — first week, last week, plus a couple
    /// of evenly-spaced markers in between when the timeline is long. Full
    /// labels on every dot get noisy past ~8 weeks.
    private func weekLabels(railWidth: CGFloat) -> some View {
        let stride = max(1, Int(ceil(Double(photos.count) / 4.0)))
        let indices: [Int] = {
            guard !photos.isEmpty else { return [] }
            var out = Array(Swift.stride(from: 0, to: photos.count, by: stride))
            if let last = out.last, last != photos.count - 1 {
                out.append(photos.count - 1)
            }
            return out
        }()

        return HStack(spacing: 0) {
            ForEach(Array(indices.enumerated()), id: \.offset) { i, photoIdx in
                if i > 0 { Spacer(minLength: 0) }
                Text("WK \(photos[photoIdx].week)")
                    .font(.system(size: 10, weight: .semibold, design: .default))
                    .tracking(0.5)
                    .foregroundStyle(
                        photoIdx == index
                            ? PetaloColors.Quiet.accent
                            : PetaloColors.Bloom.inkSoft.opacity(0.7)
                    )
            }
        }
        .frame(width: railWidth)
    }

    private func scrubGesture(railWidth: CGFloat, stepWidth: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                guard photos.count > 1 else { return }
                if !isDragging {
                    isDragging = true
                    dragStartIndex = index
                    lastHapticIndex = index
                }
                // Map the absolute X within the strip to a week index.
                // This makes the knob track the finger rather than a
                // delta-based scroll — more "scrub bar" than "swipe."
                let localX = max(0, min(railWidth, value.location.x - PetaloSpacing.lg))
                let nextIndex = Int((localX / max(1, stepWidth)).rounded())
                let clamped = min(max(0, nextIndex), photos.count - 1)
                if clamped != index {
                    if clamped != lastHapticIndex {
                        HapticEngine.shared.fire(.petalTapSecondary)
                        lastHapticIndex = clamped
                    }
                    withAnimation(.interactiveSpring(response: 0.22, dampingFraction: 0.82)) {
                        index = clamped
                    }
                }
            }
            .onEnded { _ in
                isDragging = false
                if index != dragStartIndex {
                    AnalyticsService.shared.track(.scrubberLandedOn(week: currentPhoto.week))
                }
            }
    }

    // MARK: - Computed

    private var currentPhoto: PhotoAsset {
        let safe = min(max(0, index), max(0, photos.count - 1))
        return photos.indices.contains(safe) ? photos[safe] : PhotoAsset(
            week: 0,
            angle: .front,
            captureDate: .now,
            imageData: Data()
        )
    }
}

// MARK: - Preview

#Preview {
    let calendar = Calendar.current
    let photos: [PhotoAsset] = (1...10).map { week in
        PhotoAsset(
            week: week,
            angle: .front,
            captureDate: calendar.date(byAdding: .weekOfYear, value: -(11 - week), to: .now) ?? .now,
            imageData: Data()
        )
    }
    return TimelineScrubberView(photos: photos)
}

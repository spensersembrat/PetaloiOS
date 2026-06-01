//
//  TimelineView.swift
//  Petalo — Features / Timeline (S-TL-01)
//
//  The retention anchor — protect ruthlessly (Concept §4 + Flows §11).
//
//  Layout (top to bottom):
//   1. Large-title navigation header "Timeline" with Compare trailing toolbar.
//   2. ShedHistory card (12 weeks of weekly averages, calm chart).
//   3. AngleSegmentedControl (Front / Hairline / Part / Crown with counts).
//   4. Photo grid — 3-up portrait LazyVGrid using PhotoGridCell.
//   5. Sticky FAB "Take this week's" via safeAreaInset, hidden when this
//      week's front is already captured.
//
//  Nav:
//   • Cell tap → SinglePhotoViewer (S-TL-02).
//   • Long-press → action sheet ("Compare with…", "Add note", "Delete").
//   • Header Compare button → ComparePickerView (S-CMP-01) → CompareViewerView.
//

import SwiftUI
import SwiftData
import Defaults

struct TimelineView: View {

    @Environment(\.modelContext) private var modelContext

    @Query(sort: \UserProfile.signupDate, order: .reverse)
    private var profiles: [UserProfile]

    @Query(sort: \PhotoAsset.captureDate, order: .reverse)
    private var photos: [PhotoAsset]

    @Query(sort: \ShedLog.date, order: .reverse)
    private var shedLogs: [ShedLog]

    @State private var selectedAngle: PhotoAngle = .front
    @State private var showComparePicker = false
    @State private var compareSelection: ComparePairSelection?
    @State private var scrubberAngle: PhotoAngle?
    @State private var pendingDeletion: PhotoAsset?
    @State private var debugSinglePhoto: PhotoAsset?
    /// Drives the photo-capture full-screen cover. The previous
    /// `showPhotoCapture: Bool` was hardcoded to `.front` and couldn't
    /// represent "capture a hairline" / "capture a part" — moved to
    /// `Identifiable` state so the same sheet flow handles every
    /// angle and the user can take new photos for any head location.
    @State private var pendingCaptureAngle: CaptureRequest?

    /// Learn module to present from the trend recommendation card.
    /// Sheet (not navigation push) so the user stays anchored on the
    /// Timeline tab — the trendline they were just reading is right
    /// behind the sheet on dismiss.
    @State private var trendRecommendationArticle: LearnModule?

    /// Synthetic timeline used by ExampleTimelineCard. Built once and
    /// reused for both the Compare and Scrubber examples so the user
    /// sees the same six weeks in both surfaces (consistency reinforces
    /// "this is the same feature, two views"). Built lazily on first
    /// tap of either example tile — each JPEG is a ~80 KB Core Graphics
    /// render and we don't want to pay that cost on tab appear.
    @State private var examplePhotos: [PhotoAsset] = []
    @State private var exampleCompareSelection: ComparePairSelection?
    @State private var exampleScrubberPresented = false

    /// Persisted dismissal flag (cross-launch). Read once on body
    /// re-render to seed `exampleDismissedLocal` so a returning user
    /// who already dismissed never sees the card again.
    @Default(.timelineExampleDismissed) private var exampleDismissedPersisted

    /// Local mirror of the dismissal flag. We drive view visibility
    /// off this @State (not the @Default above) because
    /// sindresorhus/Defaults writes to UserDefaults via its own
    /// Combine pipeline, which lands *outside* the `withAnimation`
    /// closure in `handleDismissExampleCard`. The result was that
    /// tapping the X registered analytically + persisted to disk,
    /// but the UI didn't actually animate out — the card just
    /// sat there until the next view rebuild, which felt like the
    /// dismiss didn't work at all. Driving visibility off @State
    /// keeps the animation inside SwiftUI's transaction so the
    /// removal transition fires immediately on tap.
    @State private var exampleDismissedLocal: Bool = false

    /// Single source of truth used by both `gridContent` and
    /// `emptyState`. Either path (local tap OR persisted from a
    /// previous session) hides the card.
    private var exampleDismissed: Bool {
        exampleDismissedLocal || exampleDismissedPersisted
    }

    var body: some View {
        Group {
            if photos.isEmpty {
                emptyState
            } else {
                gridContent
            }
        }
        .background(pageBackground.ignoresSafeArea())
        .navigationTitle("Timeline")
        .navigationBarTitleDisplayMode(.large)
        // Compare + Scrub launches live in `PhotoToolsCard` at the top of
        // the grid content (more discoverable than a tiny header button).
        .safeAreaInset(edge: .bottom, alignment: .trailing) {
            // Two FAB variants, exactly one ever visible at a time:
            //   • `.front` + missing this week's photo → "Take this week's"
            //   • `.hairline / .part / .crown`         → "Take [angle]"
            // The front FAB is week-gated (one front photo per week is
            // the ritual); the angle FAB is always available because
            // those angles have no fixed cadence.
            Group {
                if selectedAngle == .front {
                    if shouldShowFAB {
                        TakeThisWeekFAB(currentWeek: currentWeek, action: handleTakePhoto)
                    }
                } else {
                    TakeAnglePhotoFAB(angle: selectedAngle) {
                        handleTakeAnglePhoto(angle: selectedAngle)
                    }
                }
            }
            .padding(.trailing, PetaloSpacing.screenHorizontal)
            .padding(.bottom, PetaloSpacing.md)
            .animation(
                .spring(response: 0.32, dampingFraction: 0.85),
                value: selectedAngle
            )
        }
        .sheet(isPresented: $showComparePicker) {
            ComparePickerView(photos: photos) { from, to in
                showComparePicker = false
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(280))
                    compareSelection = ComparePairSelection(from: from, to: to)
                }
            }
        }
        .fullScreenCover(item: $compareSelection) { selection in
            CompareViewerView(from: selection.from, to: selection.to)
        }
        .fullScreenCover(item: $scrubberAngle) { angle in
            TimelineScrubberView(photos: scrubableTimeline(for: angle))
        }
        .fullScreenCover(item: $exampleCompareSelection) { selection in
            CompareViewerView(from: selection.from, to: selection.to)
        }
        .fullScreenCover(isPresented: $exampleScrubberPresented) {
            TimelineScrubberView(photos: examplePhotos)
        }
        .fullScreenCover(item: $pendingCaptureAngle) { request in
            PhotoCaptureCoordinator(week: currentWeek, angle: request.angle)
        }
        // Trend recommendation → Learn article. Sheet keeps Timeline
        // in the background so the user pops back to the same chart
        // they were just reading about.
        .sheet(item: $trendRecommendationArticle) { module in
            NavigationStack {
                LearnArticleView(module: module)
            }
        }
        #if DEBUG
        .navigationDestination(item: $debugSinglePhoto) { photo in
            SinglePhotoViewer(photo: photo) {
                presentCompare(seededFrom: photo)
            }
        }
        #endif
        .alert("Delete this photo?",
               isPresented: Binding(
                get: { pendingDeletion != nil },
                set: { if !$0 { pendingDeletion = nil } }
               )) {
            Button("Cancel", role: .cancel) { pendingDeletion = nil }
            Button("Delete", role: .destructive) {
                if let p = pendingDeletion {
                    modelContext.delete(p)
                    try? modelContext.save()
                }
                pendingDeletion = nil
            }
        } message: {
            Text("This removes it from your iPhone permanently.")
        }
        .onAppear {
            AnalyticsService.shared.track(.timelineViewed)
            #if DEBUG
            // -PetaloAutoOpenCompare → open the compare picker on appear.
            // -PetaloAutoOpenCompareViewer → skip the picker and jump
            //   straight to the viewer with the default oldest-vs-latest pair.
            // -PetaloAutoOpenScrubber → open the new TimelineScrubberView
            //   for the front angle on appear.
            let args = CommandLine.arguments
            if args.contains("-PetaloAutoOpenCompareViewer"), !photos.isEmpty {
                let frontPhotos = photos
                    .filter { $0.angle == .front }
                    .sorted(by: { $0.captureDate < $1.captureDate })
                if let from = frontPhotos.first, let to = frontPhotos.last, from.id != to.id {
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(450))
                        compareSelection = ComparePairSelection(from: from, to: to)
                    }
                }
            } else if args.contains("-PetaloAutoOpenCompare") {
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(400))
                    showComparePicker = true
                }
            } else if args.contains("-PetaloAutoOpenScrubber") {
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(400))
                    scrubberAngle = .front
                }
            } else if args.contains("-PetaloAutoOpenSinglePhoto") {
                let frontPhotos = photos
                    .filter { $0.angle == .front }
                    .sorted(by: { $0.captureDate < $1.captureDate })
                if let latest = frontPhotos.last {
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(400))
                        debugSinglePhoto = latest
                    }
                }
            }
            #endif
        }
    }

    // MARK: - Page background

    private var pageBackground: some View {
        ZStack {
            PetaloColors.Quiet.background
            RadialGradient(
                colors: [PetaloColors.Bloom.peach.opacity(0.40), .clear],
                center: .init(x: 0.5, y: 0.05),
                startRadius: 0,
                endRadius: 360
            )
            RadialGradient(
                colors: [PetaloColors.Bloom.sageMist.opacity(0.25), .clear],
                center: .init(x: 0.9, y: 0.95),
                startRadius: 0,
                endRadius: 360
            )
        }
    }

    // MARK: - Empty state

    /// First-time experience: pre-photo, with the example card surfaced
    /// near the top so the user can preview Compare + Scrub right away.
    /// The shed-history chart also lives here (not just on the gridded
    /// path) — shed logging is independent of photos, so a user can be
    /// 9 days into daily logging with zero photos and still expects to
    /// see their unlocked chart. Without this it looked like the
    /// unlock-threshold debug button "did nothing" because the chart
    /// only ever rendered on the photos-existing branch.
    private var emptyState: some View {
        ScrollView {
            VStack(spacing: PetaloSpacing.lg) {
                TimelineShedHistoryCard(logs: shedLogs)
                    .cardEntrance(index: 0)

                // Recommendation sits immediately below the chart so
                // the user reads "here's your trend" → "here's what
                // we'd say about it" as one continuous beat.
                if let recommendation = currentRecommendation {
                    TrendRecommendationCard(
                        recommendation: recommendation,
                        onOpenArticle: { trendRecommendationArticle = $0 }
                    )
                    .cardEntrance(index: 1)
                }

                if !exampleDismissed {
                    exampleCard
                        .cardEntrance(index: 2)
                }

                VStack(spacing: PetaloSpacing.lg) {
                    PetalMark(size: 72, rotation: .degrees(-6))
                    Text("You'll see your timeline here once you take your first photo.")
                        .font(PetaloTypography.Bloom.title(20))
                        .foregroundStyle(PetaloColors.Quiet.label)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PetaloSpacing.xl)
                    Text("Same time, same place. About 60 seconds.")
                        .font(.system(.subheadline, design: .default))
                        .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                    Button(action: handleTakePhoto) {
                        Text("Take it")
                    }
                    .buttonStyle(.petaloPrimary)
                    .padding(.horizontal, PetaloSpacing.xl)
                    .padding(.top, PetaloSpacing.md)
                }
                .padding(.top, PetaloSpacing.lg)
                .padding(.bottom, 96) // breathing room above the FAB
                .cardEntrance(index: 3)
            }
            .padding(.horizontal, PetaloSpacing.screenHorizontal)
            .padding(.top, PetaloSpacing.md)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Grid content

    private var gridContent: some View {
        ScrollView {
            // Top-of-grid hero cards cascade in via `.cardEntrance`.
            // The photo grid itself is intentionally NOT cascaded
            // (cell-by-cell stagger on 30+ thumbnails would feel
            // performative and would visibly defer scroll-into-view).
            VStack(spacing: PetaloSpacing.lg) {
                TimelineShedHistoryCard(logs: shedLogs)
                    .cardEntrance(index: 0)

                // Same recommendation card as the empty state path —
                // chart + recommendation are always paired.
                if let recommendation = currentRecommendation {
                    TrendRecommendationCard(
                        recommendation: recommendation,
                        onOpenArticle: { trendRecommendationArticle = $0 }
                    )
                    .cardEntrance(index: 1)
                }

                // Surfaces F-COMPARE + S-TL-SCRUB as explicit, recognizable
                // tiles. Only renders when there's actually something to
                // explore — Compare needs ≥2 photos in any angle to be
                // meaningful, Scrub needs ≥2 in the *current* angle.
                if photos.count >= 2 {
                    PhotoToolsCard(
                        onCompare: { showComparePicker = true },
                        onScrub: { scrubberAngle = bestScrubAngle() }
                    )
                    .cardEntrance(index: 2)
                }

                if !exampleDismissed {
                    exampleCard
                        .cardEntrance(index: 3)
                }

                AngleSegmentedControl(
                    selection: $selectedAngle,
                    counts: angleCounts
                )
                .cardEntrance(index: 4)
                photoGrid
                    .cardEntrance(index: 5)
                Color.clear.frame(height: 96)  // breathing room above FAB
            }
            .padding(.horizontal, PetaloSpacing.screenHorizontal)
            .padding(.vertical, PetaloSpacing.md)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Example card

    /// Wraps the card with a spring transition so dismissal feels
    /// physical (it's a one-shot — the animation softens the "this is
    /// gone forever" beat).
    private var exampleCard: some View {
        ExampleTimelineCard(
            onSeeCompare:  handleSeeExampleCompare,
            onSeeTimeline: handleSeeExampleTimeline,
            onDismiss:     handleDismissExampleCard
        )
        .transition(.asymmetric(
            insertion: .opacity,
            removal: .scale(scale: 0.95).combined(with: .opacity)
        ))
    }

    private var photoGrid: some View {
        let cols = [GridItem(.flexible(), spacing: PetaloSpacing.sm),
                    GridItem(.flexible(), spacing: PetaloSpacing.sm),
                    GridItem(.flexible(), spacing: PetaloSpacing.sm)]
        return Group {
            if filteredPhotos.isEmpty {
                emptyAngleState
            } else {
                LazyVGrid(columns: cols, spacing: PetaloSpacing.md) {
                    ForEach(filteredPhotos) { photo in
                        NavigationLink {
                            SinglePhotoViewer(photo: photo) {
                                presentCompare(seededFrom: photo)
                            }
                        } label: {
                            PhotoGridCell(
                                photo: photo,
                                isLatest: photo.id == latestPhoto?.id
                            )
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button {
                                presentCompare(seededFrom: photo)
                            } label: {
                                Label("Compare with…", systemImage: "arrow.left.and.right")
                            }
                            Button(role: .destructive) {
                                pendingDeletion = photo
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
    }

    private var emptyAngleState: some View {
        VStack(spacing: PetaloSpacing.md) {
            PetalMark(size: 56, rotation: .degrees(-4)).opacity(0.7)
            Text("No \(AngleSegmentedControl.shortLabel(selectedAngle).lowercased()) photos yet.")
                .font(.system(.subheadline, design: .default))
                .foregroundStyle(PetaloColors.Quiet.labelSecondary)

            // Inline CTA — the previous copy ("Add this angle from the
            // camera when you're ready") was passive and required the
            // user to figure out where to go. A direct, angle-aware
            // button here mirrors the FAB so the affordance is
            // unambiguous in both places. For .front we send users to
            // the same handler the FAB uses (which is week-gated and
            // sometimes hidden, so the empty state is the user's only
            // way back if they've already taken this week's photo and
            // their library is otherwise empty).
            Button {
                if selectedAngle == .front {
                    handleTakePhoto()
                } else {
                    handleTakeAnglePhoto(angle: selectedAngle)
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 13, weight: .semibold))
                    Text("Take your first \(AngleSegmentedControl.shortLabel(selectedAngle).lowercased()) photo")
                        .font(.system(.subheadline, design: .default).weight(.semibold))
                }
                .foregroundStyle(Color.white)
                .padding(.horizontal, PetaloSpacing.md)
                .padding(.vertical, 10)
                .background(
                    Capsule().fill(PetaloColors.Quiet.accent)
                )
            }
            .buttonStyle(.plain)
            .padding(.top, PetaloSpacing.xs)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PetaloSpacing.xxl)
    }

    // MARK: - Computed

    /// Photos for the currently-selected angle (sorted oldest first so the
    /// grid reads as a chronological progression top-to-bottom).
    private var filteredPhotos: [PhotoAsset] {
        photos.filter { $0.angle == selectedAngle }
              .sorted(by: { $0.captureDate < $1.captureDate })
    }

    private var angleCounts: [PhotoAngle: Int] {
        var dict: [PhotoAngle: Int] = [:]
        for angle in PhotoAngle.allCases { dict[angle] = 0 }
        for p in photos { dict[p.angle, default: 0] += 1 }
        return dict
    }

    private var latestPhoto: PhotoAsset? {
        filteredPhotos.max(by: { $0.captureDate < $1.captureDate })
    }

    private var currentWeek: Int {
        guard let profile = profiles.first else { return 1 }
        return RecoveryCurveCalculator.currentRecoveryWeek(for: profile)
    }

    /// Trend-based recommendation derived from the user's shed logs.
    /// Returns `nil` until there are ≥ 7 shedding-bearing days AND the
    /// most recent log is within the last 24 hours (the recommendation
    /// is about the past 2 days; stale data shouldn't trigger a card).
    /// Same `unlockThreshold` the chart uses so the two surfaces unlock
    /// in lockstep.
    private var currentRecommendation: TrendRecommendation? {
        TrendRecommendation.from(logs: shedLogs)
    }

    private var shouldShowFAB: Bool {
        // Hide FAB if this week's front photo already exists (Flows §11 S-TL-01).
        !photos.contains(where: { $0.week == currentWeek && $0.angle == .front })
    }

    private func scrubableTimeline(for angle: PhotoAngle) -> [PhotoAsset] {
        photos.filter { $0.angle == angle }
              .sorted(by: { $0.captureDate < $1.captureDate })
    }

    private func photoCount(for angle: PhotoAngle) -> Int {
        photos.lazy.filter { $0.angle == angle }.count
    }

    /// Resolve which angle to scrub through when the user taps the Scrub
    /// tile. Prefer the currently-selected angle if it has ≥2 photos,
    /// otherwise fall back to whichever angle has the most photos —
    /// "scrub" only makes sense with a runway of weeks to walk through.
    private func bestScrubAngle() -> PhotoAngle {
        if photoCount(for: selectedAngle) >= 2 { return selectedAngle }
        let richest = PhotoAngle.allCases
            .map { ($0, photoCount(for: $0)) }
            .max(by: { $0.1 < $1.1 })
        return richest?.0 ?? selectedAngle
    }

    // MARK: - Actions

    private func handleTakePhoto() {
        HapticEngine.shared.fire(.petalTap)
        AnalyticsService.shared.track(.photoCaptureStarted(angle: .front))
        pendingCaptureAngle = CaptureRequest(angle: .front)
    }

    /// Triggers the capture flow for a non-front angle (hairline /
    /// part / crown). The TakeAnglePhotoFAB calls this with the
    /// currently-selected angle so the shape overlay rendered in
    /// `CaptureView` matches what the user clicked.
    private func handleTakeAnglePhoto(angle: PhotoAngle) {
        HapticEngine.shared.fire(.petalTap)
        AnalyticsService.shared.track(.photoCaptureStarted(angle: angle))
        pendingCaptureAngle = CaptureRequest(angle: angle)
    }

    // MARK: - Example card actions

    /// Lazily renders the synthetic timeline (six placeholder JPEGs) the
    /// first time the user taps either example tile. Cached on `self`
    /// so a second tap re-uses the same Data — render cost is real
    /// (~80 KB JPEG per week × 6 weeks).
    private func ensureExamplePhotos() {
        guard examplePhotos.isEmpty else { return }
        examplePhotos = PlaceholderPhotoFactory.exampleTimeline()
    }

    private func handleSeeExampleCompare() {
        ensureExamplePhotos()
        guard let from = examplePhotos.first,
              let to = examplePhotos.last,
              from.id != to.id else { return }
        AnalyticsService.shared.track(.timelineExampleOpened(tool: "compare"))
        exampleCompareSelection = ComparePairSelection(from: from, to: to)
    }

    private func handleSeeExampleTimeline() {
        ensureExamplePhotos()
        guard examplePhotos.count >= 2 else { return }
        AnalyticsService.shared.track(.timelineExampleOpened(tool: "scrubber"))
        exampleScrubberPresented = true
    }

    private func handleDismissExampleCard() {
        AnalyticsService.shared.track(.timelineExampleDismissed)
        // Animate via the @State mirror so the spring-out happens
        // inside SwiftUI's animation transaction (the @Default-backed
        // property writes via Combine, which lands *outside* this
        // withAnimation and used to leave the card visually stuck).
        withAnimation(.spring(response: 0.36, dampingFraction: 0.85)) {
            exampleDismissedLocal = true
        }
        // Persist for next launch. Order matters: animate first, then
        // write — the write itself is fire-and-forget from the user's
        // perspective so the slight ordering offset is invisible.
        exampleDismissedPersisted = true
    }

    /// Open Compare with a single photo seeded into the appropriate slot.
    /// Older-than-latest photos land in "From", others land in "To".
    private func presentCompare(seededFrom photo: PhotoAsset) {
        let sorted = scrubableTimeline(for: photo.angle)
        guard sorted.count >= 2 else {
            showComparePicker = true
            return
        }
        let isOldest = photo.id == sorted.first?.id
        let from = isOldest ? photo : (sorted.first ?? photo)
        let to   = isOldest ? (sorted.last ?? photo) : photo
        compareSelection = ComparePairSelection(from: from, to: to)
    }
}

// MARK: - Compare pair DTO (identifiable so fullScreenCover binds cleanly)

private struct ComparePairSelection: Identifiable {
    let id = UUID()
    let from: PhotoAsset
    let to: PhotoAsset
}

/// Tiny DTO so we can drive `.fullScreenCover(item:)` for the
/// PhotoCaptureCoordinator with an angle payload — `Bool`-bound
/// covers can't carry per-presentation state, and we want a single
/// cover that handles every angle (front, hairline, part, crown).
private struct CaptureRequest: Identifiable {
    let id = UUID()
    let angle: PhotoAngle
}


// MARK: - Preview

#Preview("Empty") {
    NavigationStack { TimelineView() }
        .modelContainer(PersistenceController.makeInMemoryContainer())
}

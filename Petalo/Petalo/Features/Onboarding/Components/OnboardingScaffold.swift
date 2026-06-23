//
//  OnboardingScaffold.swift
//  Petalo — Features / Onboarding / Components
//
//  The QUITTR-style screen template every onboarding screen now uses:
//
//      ┌──────────────────────────────────┐
//      │  [<] back            (optional)  │ ← top chevron, left-aligned
//      │                                  │
//      │                                  │
//      │           CONTENT                │ ← centered headline+illustration
//      │                                  │   / form, etc.
//      │                                  │
//      │       •••○○○○○○○○○○○○○○○○        │ ← bottom progress dots (optional)
//      │  ┌────────────────────────────┐  │
//      │  │       Primary CTA          │  │ ← pinned to the bottom safe area
//      │  └────────────────────────────┘  │
//      │  (optional secondary text btn)   │
//      └──────────────────────────────────┘
//
//  Replaces the old `BloomScreen` + top-bar `OnboardingHeader` combo with one
//  Bloom-mode background, content, and a pinned bottom action well.
//

import SwiftUI

/// How the scaffold should lay out its content.
enum ScaffoldLayout {
    /// Default. Content is in a scroll view that fades into the pinned
    /// CTA. Use when the body can plausibly overflow (quiz lists,
    /// citation stacks, dynamic-type sensitive screens).
    case scrollable
    /// Content is vertically centered between the top bar and the
    /// pinned CTA, with no scrolling. Use for short, fixed-height
    /// beats (pre-messages, primer, simple info) so the body sits in
    /// the middle of the canvas instead of pinned to the top with
    /// tall blank padding above.
    case centered
}

struct OnboardingScaffold<Content: View, Footer: View>: View {

    let mood: BloomMood
    let layout: ScaffoldLayout
    let showBack: Bool
    let onBack: (() -> Void)?
    let progress: ProgressDots?
    let content: Content
    let footer: Footer

    init(
        mood: BloomMood = .cream,
        layout: ScaffoldLayout = .scrollable,
        showBack: Bool = true,
        onBack: (() -> Void)? = nil,
        progress: ProgressDots? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer
    ) {
        self.mood = mood
        self.layout = layout
        self.showBack = showBack
        self.onBack = onBack
        self.progress = progress
        self.content = content()
        self.footer = footer()
    }

    var body: some View {
        ZStack {
            BloomBackground(mood)

            VStack(spacing: 0) {
                topBar
                switch layout {
                case .scrollable: scrollableBody
                case .centered:   centeredBody
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: PetaloSpacing.sm) {
                if let progress {
                    ProgressDotsView(progress: progress, mood: mood)
                        .padding(.top, PetaloSpacing.xs)
                }
                footer
                    .padding(.horizontal, PetaloSpacing.screenHorizontal)
                    .padding(.bottom, PetaloSpacing.md)
            }
            .frame(maxWidth: .infinity)
        }
        // Make the current mood available to children — primarily so the
        // adaptive `PetaloPrimaryButtonStyle` can switch to a white CTA on
        // saturated/colored backgrounds without each screen having to know.
        .environment(\.bloomMood, mood)
    }

    // MARK: - Layouts

    private var scrollableBody: some View {
        ScrollView(showsIndicators: false) {
            content
                .frame(maxWidth: .infinity)
                .padding(.horizontal, PetaloSpacing.screenHorizontal)
                // No top padding here: the topBar already sits 8pt below
                // the safe area with a 44pt back-button frame, which is
                // plenty of breathing room. Adding another `lg` on top
                // produced ~50pt of dead space below the chevron on
                // every scrollable screen (the recurring "too much
                // gap" feedback). Screens that want extra space above
                // their first element should pad their title directly.
                //
                // Bottom padding must still clear the 110pt mask fade
                // PLUS a comfortable margin so the last row can be
                // scrolled fully into the opaque part of the viewport.
                // Without this, the last item on a long screen (e.g.
                // Hair's "Density" pills, Tracking Helps' 4th evidence
                // card) is permanently covered by the pinned CTA.
                .padding(.bottom, 140)
        }
        .scrollBounceBehavior(.basedOnSize)
        // Mask the bottom ~110pt of the scroll viewport so scrolling
        // content alpha-fades to transparent before it reaches the
        // pinned action well. No opaque scrim, no color mismatch.
        // The page gradient (BloomBackground) is the only fill at
        // that vertical band, so the dots + CTA sit on the page,
        // not on a tinted card. Fixes the "weird line" artifact
        // visible on the saturated sage / dustyRose pages.
        .mask(scrollFadeMask)
    }

    /// Centered layout: content is wrapped in a VStack with Spacers
    /// above and below, vertically centering it in the visible canvas
    /// between the top bar and the safe-area-inset footer. No scrolling.
    /// Use for short content that should never overflow at default
    /// dynamic type. If a centered screen's content unexpectedly
    /// overflows (e.g. accessibility-large type), users still get a
    /// non-broken layout because the content keeps its intrinsic size
    /// and clips at the bottom rather than disappearing under the CTA.
    private var centeredBody: some View {
        VStack {
            Spacer(minLength: 0)
            content
                .frame(maxWidth: .infinity)
                .padding(.horizontal, PetaloSpacing.screenHorizontal)
            Spacer(minLength: 0)
        }
    }

    /// Vertical mask: fully opaque for most of the height, then a soft
    /// gradient fade to clear over the last ~110pt — enough to cover the
    /// progress dots + CTA + bottom safe area on every device size.
    private var scrollFadeMask: some View {
        GeometryReader { geo in
            let fade: CGFloat = 110
            let solid = max(geo.size.height - fade, 0)
            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.black)
                    .frame(height: solid)
                LinearGradient(
                    colors: [Color.black, Color.clear],
                    startPoint: .top, endPoint: .bottom
                )
                .frame(height: fade)
            }
        }
    }

    // MARK: - Top bar

    @ViewBuilder
    private var topBar: some View {
        HStack {
            if showBack {
                Button {
                    HapticEngine.shared.fire(.petalTapSecondary)
                    onBack?()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(mood.inkSoft)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Back")
                .opacity(onBack == nil ? 0 : 1)
                .disabled(onBack == nil)
            }
            Spacer()
        }
        .padding(.leading, PetaloSpacing.xs)
        .padding(.top, PetaloSpacing.xs)
    }
}

// MARK: - Progress dots

struct ProgressDots: Equatable {
    let current: Int       // 0-indexed
    let total: Int
}

private struct ProgressDotsView: View {
    let progress: ProgressDots
    let mood: BloomMood

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<progress.total, id: \.self) { idx in
                let active = idx == progress.current
                let past   = idx < progress.current
                Capsule()
                    .fill(fill(active: active, past: past))
                    .frame(width: active ? 18 : 6, height: 6)
                    .animation(.easeInOut(duration: 0.25), value: progress.current)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Step \(progress.current + 1) of \(progress.total)")
    }

    private func fill(active: Bool, past: Bool) -> Color {
        if active   { return mood.ink }
        if past     { return mood.ink.opacity(0.55) }
        return mood.ink.opacity(0.18)
    }
}

#Preview {
    OnboardingScaffold(
        mood: .rose,
        onBack: {},
        progress: ProgressDots(current: 2, total: 9),
        content: {
            VStack(spacing: 16) {
                PetalMark(size: 88)
                Text("Hi, here's how this works.")
                    .font(PetaloTypography.Bloom.hero(28))
                    .multilineTextAlignment(.center)
            }
        },
        footer: {
            Button("Continue") { }.buttonStyle(.petaloPrimary)
        }
    )
}

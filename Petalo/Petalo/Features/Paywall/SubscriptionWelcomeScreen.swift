//
//  SubscriptionWelcomeScreen.swift
//  Petalo — Features / Paywall
//
//  Celebratory beat shown once, immediately after a successful
//  subscription, before the core app appears. Reuses the onboarding
//  visual language (BloomBackground, Bloom typography, pinned CTA) so the
//  purchase → app handoff feels warm and intentional rather than abrupt.
//
//  This is purely presentational: AppRouter only routes here on a fresh
//  purchase (never on cold launch for an already-entitled user), and the
//  single CTA forwards to `.mainTabs`.
//

import SwiftUI
import SwiftData

struct SubscriptionWelcomeScreen: View {

    let onContinue: () -> Void

    @Query private var profiles: [UserProfile]

    @State private var markVisible = false
    @State private var titleVisible = false
    @State private var bodyVisible = false
    @State private var ctaVisible = false

    private let mood: BloomMood = .rose

    private var firstName: String? {
        guard let raw = profiles.first?.firstName else { return nil }
        let trimmed = raw.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? nil : trimmed
    }

    var body: some View {
        ZStack {
            BloomBackground(mood)

            VStack(spacing: PetaloSpacing.lg) {
                Spacer()

                PetalMark(size: 120, rotation: .degrees(-4))
                    .scaleEffect(markVisible ? 1.0 : 0.7)
                    .opacity(markVisible ? 1 : 0)
                    .animation(.spring(response: 0.7, dampingFraction: 0.6), value: markVisible)

                VStack(spacing: PetaloSpacing.sm) {
                    Text(firstName.map { "Welcome to Petalo, \($0)." } ?? "Welcome to Petalo.")
                        .font(PetaloTypography.Bloom.hero(34))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(mood.ink)
                        .opacity(titleVisible ? 1 : 0)
                        .offset(y: titleVisible ? 0 : 10)
                        .animation(.easeOut(duration: 0.55), value: titleVisible)

                    Text("You're all set. Let's watch your hair come back — one week at a time.")
                        .font(PetaloTypography.Bloom.body(16))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(mood.inkSoft)
                        .padding(.horizontal, PetaloSpacing.md)
                        .opacity(bodyVisible ? 1 : 0)
                        .animation(.easeOut(duration: 0.55), value: bodyVisible)
                }
                .padding(.horizontal, PetaloSpacing.screenHorizontal)

                Spacer()

                Button {
                    HapticEngine.shared.fire(.petalTap)
                    onContinue()
                } label: {
                    Text("Let's begin")
                }
                .buttonStyle(.petaloPrimary)
                .opacity(ctaVisible ? 1 : 0)
                .offset(y: ctaVisible ? 0 : 12)
                .animation(.easeOut(duration: 0.45), value: ctaVisible)
                .padding(.horizontal, PetaloSpacing.screenHorizontal)
                .padding(.bottom, PetaloSpacing.md)
            }
        }
        .environment(\.bloomMood, mood)
        .task {
            AnalyticsService.shared.track(.subscriptionWelcomeShown)
            HapticEngine.shared.fire(.commitmentSeal)
            try? await Task.sleep(for: .milliseconds(120))
            markVisible = true
            try? await Task.sleep(for: .milliseconds(420))
            titleVisible = true
            try? await Task.sleep(for: .milliseconds(280))
            bodyVisible = true
            try? await Task.sleep(for: .milliseconds(360))
            ctaVisible = true
        }
    }
}

#Preview {
    SubscriptionWelcomeScreen(onContinue: {})
        .modelContainer(PersistenceController.makeInMemoryContainer())
}

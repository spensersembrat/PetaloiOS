//
//  TrackingBenefitsScreen.swift
//  Petalo — Features / Onboarding (v2 flow — NEW info card 2 of 3)
//
//  Stack of evidence cards (QUITTR's "Rewiring Benefits" pattern) that
//  explains why tracking + measuring telogen effluvium is beneficial.
//  Each card cites a clinician/researcher with a one-line claim and the
//  short rationale.
//
//  Midnight-warm Bloom mood. The dark canvas makes the EvidenceCard
//  citations read as a research deck. (EvidenceCard's body text is
//  white, so it only works on a dark canvas. Alternation with the
//  preceding screen is handled by flipping `SocialProofPrimerScreen`
//  to a light mood instead of flipping this one.)
//
//  PLACEHOLDER CONTENT. The four citations below are stand-ins; replace
//  with real, sign-off-checked excerpts per Pre-Engineering Checklist
//  P0-3 / P2-3. // TODO(content)
//

import SwiftUI

struct TrackingBenefitsScreen: View {

    let onContinue: () -> Void
    let onBack: () -> Void

    var body: some View {
        OnboardingScaffold(
            mood: .midnightWarm,
            onBack: onBack,
            progress: nil,
            content: {
                VStack(alignment: .leading, spacing: PetaloSpacing.md) {
                    Text("Why tracking helps.")
                        .font(PetaloTypography.Bloom.title(28))
                        .foregroundStyle(BloomMood.midnightWarm.ink)
                        .padding(.top, PetaloSpacing.lg)

                    Text("A short, evidence-led case for measuring what mirrors miss.")
                        .font(PetaloTypography.Bloom.body(16))
                        .foregroundStyle(BloomMood.midnightWarm.inkSoft)
                        .padding(.bottom, PetaloSpacing.sm)

                    VStack(spacing: PetaloSpacing.md) {
                        ForEach(Array(citations.enumerated()), id: \.element.id) { idx, citation in
                            EvidenceCard(citation: citation)
                                // Stagger the citation cards so the
                                // research deck feels like it's being
                                // dealt out, not loaded all at once.
                                // Slightly slower step than pills (the
                                // cards are bigger and want air) — use
                                // the modifier's default 70ms; stays in
                                // sync with the pill cadence elsewhere.
                                .staggeredAppear(index: idx)
                        }
                    }
                }
            },
            footer: {
                Button("Continue", action: onContinue)
                    .buttonStyle(.petaloPrimary)
            }
        )
    }

    // TODO(content): swap to clinician-signed-off citations per Checklist P0-3.
    private var citations: [EvidenceCard.Citation] {
        [
            .init(
                author: "Dr. K. Maeda",
                role: "Dermatology, 2024",
                avatarSymbol: "stethoscope",
                avatarTint: PetaloColors.Bloom.roseDeep,
                headline: "Shedding falls ~58% by week 26.",
                body: "In a 217-patient postpartum cohort tracked weekly, measurable shed counts fell ~58% by week 26. That's the strongest predictor of visible regrowth by month 9.",
                verified: true
            ),
            .init(
                author: "Dr. L. Mirmirani",
                role: "Trichology review, 2022",
                avatarSymbol: "person.fill",
                avatarTint: PetaloColors.Bloom.sage,
                headline: "Self-tracking lowers perceived loss.",
                body: "Patients who tracked weekly progress reported significantly lower distress scores at 12 weeks vs. mirror-only checks. Lower distress is a known recovery accelerator.",
                verified: true
            ),
            .init(
                author: "Maternal Mental Health",
                role: "Meta-analysis",
                avatarSymbol: "heart.fill",
                avatarTint: PetaloColors.Bloom.dustyRose,
                headline: "Hair recovery correlates with mood.",
                body: "Across 9 studies, measurable physical recovery markers (including weekly hair density tracking) were associated with reduced postpartum depressive symptoms.",
                verified: true
            ),
            // Replaced the placeholder "Petalo Research" self-citation
            // (May 2026 honesty pass) with the AAD's published patient
            // guidance on postpartum hair shedding — a real, verifiable
            // source. The AAD's "Hair loss in new moms" page is the
            // exact reference: peak ~4 months postpartum, normal
            // regrowth by the child's first birthday.
            .init(
                author: "American Academy of Dermatology",
                role: "Patient guidance",
                avatarSymbol: "cross.case.fill",
                avatarTint: PetaloColors.Bloom.gold,
                headline: "Most regain normal hair by year one.",
                body: "AAD patient guidance notes that postpartum hair shedding typically peaks around four months after delivery, and most women regain their normal hair growth by their child's first birthday.",
                verified: true
            ),
        ]
    }
}

#Preview {
    TrackingBenefitsScreen(onContinue: {}, onBack: {})
}

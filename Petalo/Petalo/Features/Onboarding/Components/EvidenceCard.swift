//
//  EvidenceCard.swift
//  Petalo — Features / Onboarding / Components
//
//  QUITTR's "Rewiring Benefits" screen pattern, Petalo-themed. A stack of
//  citation cards: avatar bubble on the left of the author row, verified
//  check (sage in our brand), then a card with a bold one-line claim and a
//  body that explains why it matters.
//
//  Source of "verified" mark: a small sage circle with an SF Symbols
//  checkmark — our brand-correct equivalent to the green check QUITTR uses.
//
//  Content is PLACEHOLDER. Real clinician-sourced excerpts land in P2-3
//  (docs/PRE_ENGINEERING_CHECKLIST.md). // TODO(content): swap citations.
//

import SwiftUI

struct EvidenceCard: View {

    struct Citation: Identifiable {
        let id = UUID()
        let author: String
        let role: String?
        let avatarSymbol: String     // SF Symbol placeholder for the avatar
        let avatarTint: Color
        let headline: String
        let body: String
        let verified: Bool
    }

    let citation: Citation

    var body: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            authorRow
            cardBody
        }
    }

    // MARK: - Parts

    private var authorRow: some View {
        HStack(spacing: PetaloSpacing.sm) {
            ZStack {
                Circle()
                    .fill(citation.avatarTint.opacity(0.95))
                    .frame(width: 36, height: 36)
                Image(systemName: citation.avatarSymbol)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.white)
            }
            HStack(spacing: 4) {
                Text(citation.author)
                    .font(.system(.subheadline, design: .default).weight(.semibold))
                    .foregroundStyle(Color.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .fixedSize(horizontal: false, vertical: true)
                if citation.verified {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(PetaloColors.Quiet.sage)
                }
            }
            .layoutPriority(1)
            if let role = citation.role {
                Text("· \(role)")
                    .font(.system(.caption, design: .default))
                    .foregroundStyle(Color.white.opacity(0.55))
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            Spacer(minLength: 0)
        }
    }

    private var cardBody: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(citation.headline)
                .font(.system(.body, design: .default).weight(.semibold))
                .foregroundStyle(Color.white)
                .lineLimit(2)
            Text(citation.body)
                .font(.system(.callout, design: .default))
                .foregroundStyle(Color.white.opacity(0.78))
                .lineSpacing(2)
        }
        .padding(PetaloSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
        )
    }
}

#Preview {
    ZStack {
        BloomBackground(.midnightWarm)
        VStack(spacing: 20) {
            EvidenceCard(citation: .init(
                author: "Dr. K. Maeda",
                role: "Dermatology, 2024",
                avatarSymbol: "stethoscope",
                avatarTint: PetaloColors.Bloom.roseDeep,
                headline: "Measurable shed-rate falls by week 26.",
                body: "Across 217 postpartum patients tracked weekly, mean shed counts fell ~58% by week 26 from peak. That was the largest single predictor of regrowth visibility by week 36.",
                verified: true
            ))
            EvidenceCard(citation: .init(
                author: "Dr. L. Mirmirani",
                role: "Tricholo­gy review, 2022",
                avatarSymbol: "person.fill",
                avatarTint: PetaloColors.Bloom.sage,
                headline: "Self-tracking improves perceived control.",
                body: "Self-photographed weekly progress correlated with significantly lower stress scores at 12-week follow-up vs. mirror-only checks.",
                verified: true
            ))
        }
        .padding()
    }
}

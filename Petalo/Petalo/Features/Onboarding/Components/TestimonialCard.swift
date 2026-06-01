//
//  TestimonialCard.swift
//  Petalo — Features / Onboarding / Components
//
//  Used on the rating-prompt screen + the v2 social-proof beats. Avatar
//  bubble + first name + handle on the top row, 5 stars on the right,
//  then the quote body below.
//
//  Palette-aware
//  -------------
//  Comes in `.dark` and `.light` flavors. The midnightWarm-canvas
//  callers (RatingPromptScreen, FinalSocialProofScreen) use `.dark`;
//  cream/peach/sage callers (SocialProofPrimerScreen) use `.light`.
//  Default is `.dark` to keep existing callers compiling unchanged.
//
//  Testimonials are PLACEHOLDER. Real customer quotes land post-launch.
//  // TODO(content): swap to real, signed-off testimonials per Checklist P3.
//

import SwiftUI

struct TestimonialCard: View {

    enum Palette {
        case dark
        case light
    }

    struct Testimonial: Identifiable {
        let id = UUID()
        let firstName: String
        let handle: String
        let avatarSymbol: String
        let avatarTint: Color
        let body: String
        let rating: Int
    }

    let testimonial: Testimonial
    let palette: Palette

    init(testimonial: Testimonial, palette: Palette = .dark) {
        self.testimonial = testimonial
        self.palette = palette
    }

    var body: some View {
        VStack(alignment: .leading, spacing: PetaloSpacing.sm) {
            header
            Text(testimonial.body)
                .font(.system(.callout, design: .default))
                .foregroundStyle(bodyText)
                .lineSpacing(2)
        }
        .padding(PetaloSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(cardFill)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(cardStroke, lineWidth: 1)
                )
        )
    }

    private var header: some View {
        HStack(alignment: .center, spacing: PetaloSpacing.sm) {
            ZStack {
                Circle()
                    .fill(testimonial.avatarTint.opacity(0.95))
                    .frame(width: 36, height: 36)
                Image(systemName: testimonial.avatarSymbol)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.white)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(testimonial.firstName)
                    .font(.system(.subheadline, design: .default).weight(.semibold))
                    .foregroundStyle(primaryText)
                Text(testimonial.handle)
                    .font(.system(.caption, design: .default))
                    .foregroundStyle(secondaryText)
            }
            Spacer()
            HStack(spacing: 1) {
                ForEach(0..<5, id: \.self) { idx in
                    Image(systemName: idx < testimonial.rating ? "star.fill" : "star")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(PetaloColors.Bloom.gold)
                }
            }
        }
    }

    // MARK: - Palette tokens

    private var primaryText: Color {
        switch palette {
        case .dark:  return Color.white
        case .light: return PetaloColors.Bloom.ink
        }
    }

    private var secondaryText: Color {
        switch palette {
        case .dark:  return Color.white.opacity(0.55)
        case .light: return PetaloColors.Bloom.inkSoft
        }
    }

    private var bodyText: Color {
        switch palette {
        case .dark:  return Color.white.opacity(0.85)
        case .light: return PetaloColors.Bloom.ink.opacity(0.85)
        }
    }

    private var cardFill: Color {
        switch palette {
        case .dark:  return Color.white.opacity(0.08)
        case .light: return Color.white.opacity(0.65)
        }
    }

    private var cardStroke: Color {
        switch palette {
        case .dark:  return Color.white.opacity(0.12)
        case .light: return PetaloColors.Bloom.inkSoft.opacity(0.18)
        }
    }
}

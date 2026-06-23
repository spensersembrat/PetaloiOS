//
//  NameScreen.swift
//  Petalo — Features / Onboarding (v2 flow — NEW, screen 02)
//
//  "First name" capture. Lives right after Welcome so every downstream
//  screen — Profile preview bookend, Plan made, Recovery date — can use
//  the name in copy.
//
//  Skip-friendly: Continue is always enabled. Empty input simply leaves
//  `OnboardingStore.firstName` blank and downstream copy falls back to
//  the neutral variant ("Your plan" vs "Sam's plan") via the store's
//  `greetingPrefix` / `normalizedFirstName` helpers.
//
//  Rose Bloom mood — warm, conversational. Pairs the "introduction" with
//  the same emotional tone as the Welcome screen.
//

import SwiftUI

struct NameScreen: View {

    @Binding var firstName: String
    let onContinue: () -> Void
    let onBack: () -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        OnboardingScaffold(
            mood: .rose,
            onBack: onBack,
            progress: nil,
            content: {
                VStack(alignment: .leading, spacing: PetaloSpacing.md) {
                    Spacer(minLength: PetaloSpacing.lg)

                    Text(EmphasizedText.attributed("First, **what should we call you?**"))
                        .font(PetaloTypography.Bloom.title(28))
                        .foregroundStyle(BloomMood.rose.ink)
                        .padding(.top, PetaloSpacing.md)

                    EmphasizedBody("Just a first name. We'll use it to **personalize your timeline**. Nothing leaves your device.")
                        .font(PetaloTypography.Bloom.body(16))
                        .foregroundStyle(BloomMood.rose.inkSoft)
                        .padding(.bottom, PetaloSpacing.lg)

                    nameField
                        .padding(.bottom, PetaloSpacing.sm)

                    Text("You can skip this and we'll just say \"your plan.\"")
                        .font(.system(.footnote, design: .default))
                        .foregroundStyle(BloomMood.rose.inkSoft.opacity(0.85))
                }
            },
            footer: {
                Button(action: onContinue) {
                    Text(firstName.trimmingCharacters(in: .whitespaces).isEmpty ? "Skip" : "Continue")
                }
                .buttonStyle(.petaloPrimary)
            }
        )
        .onAppear { isFocused = true }
    }

    private var nameField: some View {
        TextField("Your first name", text: $firstName)
            .focused($isFocused)
            .font(.system(.title3, design: .default).weight(.semibold))
            .foregroundStyle(BloomMood.rose.ink)
            .tint(BloomMood.rose.ink)
            .textContentType(.givenName)
            .textInputAutocapitalization(.words)
            .autocorrectionDisabled(true)
            .submitLabel(.done)
            .onSubmit(onContinue)
            .padding(.horizontal, PetaloSpacing.md)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(BloomMood.rose.ink.opacity(0.15), lineWidth: 1)
                    )
            )
    }
}

#Preview {
    @Previewable @State var name = ""
    return NameScreen(firstName: $name, onContinue: {}, onBack: {})
}

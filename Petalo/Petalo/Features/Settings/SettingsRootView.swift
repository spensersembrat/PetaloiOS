//
//  SettingsRootView.swift
//  Petalo — Features / Settings (S-SET-01)
//
//  Placeholder for v1. Full spec in docs/FLOWS_AND_SCREENS.md §13.
//

import SwiftUI
import Defaults
import RevenueCatUI

struct SettingsRootView: View {

    @Default(.iCloudSyncEnabled) private var iCloudSyncEnabled
    @Default(.calmModeEnabled) private var calmModeEnabled
    @Default(.reduceHapticsEnabled) private var reduceHaptics
    @Default(.photoReminderEnabled) private var photoReminderEnabled
    @Default(.photoReminderWeekday) private var photoReminderWeekday
    @Default(.photoReminderHour) private var photoReminderHour
    @Environment(\.dismiss) private var dismiss

    @State private var showPhotoReminderSheet = false
    @State private var showCustomerCenter = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    // RevenueCat Customer Center — one surface for
                    // manage / cancel / restore / refund-request /
                    // plan-change flows. RC keeps it in sync with the
                    // user's real subscription state. Falls back to a
                    // plain restore + Apple's manage-subscriptions URL
                    // when RC isn't configured (dev/placeholder).
                    if SubscriptionService.shared.isConfigured {
                        Button("Manage subscription") {
                            showCustomerCenter = true
                        }
                    } else {
                        Button("Restore purchase") {
                            Task { _ = try? await SubscriptionService.shared.restore() }
                        }
                        Link("Manage subscription",
                             destination: URL(string: "https://apps.apple.com/account/subscriptions")!)
                    }
                } header: {
                    Text("Subscription")
                }

                Section {
                    Button(action: { showPhotoReminderSheet = true }) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Weekly photo reminder")
                                    .foregroundStyle(PetaloColors.Quiet.label)
                                Text(photoReminderSummary)
                                    .font(.footnote)
                                    .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(PetaloColors.Quiet.labelSecondary.opacity(0.7))
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                } header: {
                    Text("Reminders")
                } footer: {
                    Text("Photos are weekly — we'll nudge you on your chosen day. Notifications are off until you turn this on.")
                }

                Section("Privacy & data") {
                    Toggle("Sync to your iCloud", isOn: $iCloudSyncEnabled)
                        .onChange(of: iCloudSyncEnabled) { _, newValue in
                            PersistenceController.shared.setICloudSync(enabled: newValue)
                        }
                    NavigationLink("Privacy commitment") {
                        privacyCommitment
                    }
                }

                Section("Display") {
                    Toggle("Calm mode", isOn: $calmModeEnabled)
                    Toggle("Reduce haptics", isOn: $reduceHaptics)
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.appVersionDisplay)
                            .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                    }
                    Link("Send feedback",
                         destination: URL(string: "mailto:hello@petaloapp.io")!)
                }

                #if DEBUG
                Section {
                    NavigationLink {
                        DebugTimeTravelView()
                    } label: {
                        Label("Time travel", systemImage: "clock.arrow.2.circlepath")
                            .foregroundStyle(PetaloColors.Quiet.accent)
                    }
                } header: {
                    Text("Developer")
                } footer: {
                    Text("Debug builds only — ships nothing.")
                        .font(.footnote)
                }
                #endif
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showPhotoReminderSheet) {
                PhotoReminderSheet(source: .settings)
                    .presentationDetents([.large])
                    .presentationDragIndicator(.hidden)
            }
            .sheet(isPresented: $showCustomerCenter) {
                CustomerCenterView()
            }
        }
    }

    private var photoReminderSummary: String {
        guard photoReminderEnabled else { return "Off — tap to set up." }
        let calendar = Calendar.current
        let day = calendar.weekdaySymbols[max(0, min(6, photoReminderWeekday - 1))]
        return "On · \(day)s at \(PhotoReminderSheet.formattedHour(photoReminderHour))"
    }

    /// Brand §15 verbatim — S-SET-02 privacy commitment screen.
    private var privacyCommitment: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PetaloSpacing.lg) {
                Text("Your photos live on your iPhone (and your iCloud, if you've enabled it). We never see them. We never sell your data.")
                    .font(PetaloTypography.Quiet.body)
            }
            .padding(PetaloSpacing.lg)
        }
        .navigationTitle("Privacy commitment")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private extension Bundle {
    var appVersionDisplay: String {
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

#Preview {
    SettingsRootView()
}

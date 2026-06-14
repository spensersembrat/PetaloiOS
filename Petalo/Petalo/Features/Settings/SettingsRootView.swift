//
//  SettingsRootView.swift
//  Petalo — Features / Settings (S-SET-01)
//
//  Placeholder for v1. Full spec in docs/FLOWS_AND_SCREENS.md §13.
//

import SwiftUI
import SwiftData
import Defaults

struct SettingsRootView: View {

    @Default(.iCloudSyncEnabled) private var iCloudSyncEnabled
    @Default(.calmModeEnabled) private var calmModeEnabled
    @Default(.reduceHapticsEnabled) private var reduceHaptics
    @Default(.photoReminderEnabled) private var photoReminderEnabled
    @Default(.photoReminderWeekday) private var photoReminderWeekday
    @Default(.photoReminderHour) private var photoReminderHour
    @ObservedObject private var subscription = SubscriptionService.shared
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var showPhotoReminderSheet = false
    @State private var showDeleteFirstConfirm = false
    @State private var showDeleteFinalConfirm = false
    @State private var isDeleting = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    // Pushes a detail screen that shows the current plan and
                    // keeps Cancel a couple taps deeper (deliberate, not a
                    // one-tap slip).
                    NavigationLink {
                        SubscriptionDetailView()
                    } label: {
                        HStack {
                            Text(subscription.currentPlanName == nil ? "Manage subscription" : "Petalo Pro")
                            Spacer()
                            if let plan = subscription.currentPlanName {
                                Text(plan)
                                    .foregroundStyle(PetaloColors.Quiet.labelSecondary)
                            }
                        }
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

                Section {
                    Toggle("Sync to your iCloud", isOn: $iCloudSyncEnabled)
                        .onChange(of: iCloudSyncEnabled) { _, newValue in
                            PersistenceController.shared.setICloudSync(enabled: newValue)
                        }

                    Button {
                        LegalLinks.open(LegalLinks.privacyPolicy)
                    } label: {
                        Text("Privacy Policy")
                    }

                    Button {
                        LegalLinks.open(LegalLinks.termsOfService)
                    } label: {
                        Text("Terms of Service")
                    }

                    Button(role: .destructive) {
                        showDeleteFirstConfirm = true
                    } label: {
                        HStack {
                            Text("Delete my data")
                            if isDeleting {
                                Spacer()
                                ProgressView()
                            }
                        }
                    }
                    .disabled(isDeleting)
                } header: {
                    Text("Privacy & data")
                } footer: {
                    Text("Delete removes your profile, photos, and logs from this iPhone. It does not cancel your subscription — use Subscription above to manage billing.")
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
                if PetaloDebugTools.showsInAppControls {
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
            .alert("Delete my data?", isPresented: $showDeleteFirstConfirm) {
                Button("Continue", role: .destructive) {
                    showDeleteFinalConfirm = true
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This permanently removes your profile, photos, and daily logs from this iPhone. Your Petalo subscription is not cancelled.")
            }
            .alert("This cannot be undone", isPresented: $showDeleteFinalConfirm) {
                Button("Delete everything", role: .destructive) {
                    performDeleteMyData()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("You'll return to the beginning of onboarding. To cancel billing, open Subscription and manage your plan in Apple Settings.")
            }
        }
    }

    private func performDeleteMyData() {
        isDeleting = true
        Task { @MainActor in
            defer { isDeleting = false }
            do {
                try UserDataDeletion.wipeAllLocalData(in: modelContext)
                dismiss()
                UserDataDeletion.finishAndRestart()
            } catch {
                AnalyticsService.shared.capture(error: error)
            }
        }
    }

    private var photoReminderSummary: String {
        guard photoReminderEnabled else { return "Off — tap to set up." }
        let calendar = Calendar.current
        let day = calendar.weekdaySymbols[max(0, min(6, photoReminderWeekday - 1))]
        return "On · \(day)s at \(PhotoReminderSheet.formattedHour(photoReminderHour))"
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

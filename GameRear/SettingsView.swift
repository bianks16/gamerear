//
//  SettingsView.swift
//  GameRear
//
//  19 Settings — every control fully wired.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: AppStore
    @AppStorage("themeMode") private var themeModeRaw = ThemeMode.system.rawValue
    @AppStorage("units") private var units = "metric"
    @AppStorage("currency") private var currency = "£"
    @AppStorage("reminderStyle") private var reminderStyle = "Standard"
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = true

    @State private var toastMsg: String? = nil
    @State private var showResetConfirm = false
    @State private var notifStatus = "Unknown"

    private var themeMode: Binding<ThemeMode> {
        Binding(get: { ThemeMode(rawValue: themeModeRaw) ?? .system },
                set: { themeModeRaw = $0.rawValue })
    }

    var body: some View {
        ScreenScaffold("Settings", subtitle: "Theme, units, currency and data — all local.") {
            // Appearance
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Appearance", icon: "paintbrush.fill")
                    ChipPicker(label: "Theme", options: ThemeMode.allCases, selection: themeMode) { $0.label }
                    HStack {
                        ForEach([GR.primary, GR.forest, GR.action, GR.normal, GR.danger], id: \.self) { c in
                            Circle().fill(c).frame(width: 26, height: 26)
                                .overlay(Circle().stroke(GR.border, lineWidth: 1))
                        }
                    }
                    Text("Theme applies instantly across the whole app.")
                        .font(.gr(11)).foregroundColor(GR.textDisabled)
                }
            }

            // Units & currency
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Units & Currency", icon: "ruler.fill")
                    ChipPicker(label: "Units", options: ["metric", "imperial"],
                               selection: $units) { $0 == "metric" ? "Metric (m / m²)" : "Imperial (ft / ft²)" }
                    ChipPicker(label: "Currency", options: ["£", "$", "€", "₽"], selection: $currency) { $0 }
                }
            }

            // Notifications
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Notifications", icon: "bell.fill")
                    ToggleRow(title: "Enable Reminders", subtitle: "Stage moves, feed, protection",
                              icon: "bell.badge.fill", isOn: $notificationsEnabled)
                        .onChange(of: notificationsEnabled) { on in
                            if on {
                                NotificationManager.shared.requestAuthorization()
                                for r in store.reminders where r.enabled { NotificationManager.shared.schedule(r) }
                                toastMsg = "Reminders enabled"
                            } else {
                                NotificationManager.shared.cancelAll()
                                toastMsg = "All reminders paused"
                            }
                        }
                    ChipPicker(label: "Reminder Style", options: ["Gentle", "Standard", "Insistent"],
                               selection: $reminderStyle) { $0 }
                    HStack {
                        Text("Permission").font(.grCaption).foregroundColor(GR.textSecondary)
                        Spacer()
                        Text(notifStatus).font(.gr(13, .semibold)).foregroundColor(GR.textPrimary)
                    }
                }
            }
            .onAppear { refreshNotifStatus() }

            // Data
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Data", icon: "externaldrive.fill")
                    InfoRow(label: "Batches", value: "\(store.batches.count)")
                    InfoRow(label: "Reminders", value: "\(store.reminders.count)")
                    InfoRow(label: "History events", value: "\(store.history.count)")
                    SecondaryButton(title: "Load Sample Batch", icon: "sparkles") {
                        store.loadSample(); toastMsg = "Sample loaded"
                    }
                    SecondaryButton(title: "Replay Onboarding", icon: "arrow.counterclockwise") {
                        hasCompletedOnboarding = false
                    }
                    DangerButton(title: "Erase All Data", icon: "trash.fill") { showResetConfirm = true }
                }
            }

            Card {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Game Rear").font(.gr(14, .bold)).foregroundColor(GR.textPrimary)
                    Text("Local game-bird rearing planner. No account, no cloud — all data stays on this device.")
                        .font(.gr(12)).foregroundColor(GR.textSecondary)
                    Text("Estimative guidance, not veterinary advice.").font(.gr(11)).foregroundColor(GR.textDisabled)
                }
            }
        }
        .toast($toastMsg)
        .alert(isPresented: $showResetConfirm) {
            Alert(title: Text("Erase all data?"),
                  message: Text("This removes every batch, reminder and record from this device."),
                  primaryButton: .destructive(Text("Erase")) {
                    store.batches = []; store.reminders = []; store.history = []
                    store.selectedBatchId = nil
                    NotificationManager.shared.cancelAll()
                    toastMsg = "All data erased"
                  },
                  secondaryButton: .cancel())
        }
    }

    private func refreshNotifStatus() {
        NotificationManager.shared.authorizationStatus { status in
            switch status {
            case .authorized, .provisional, .ephemeral: notifStatus = "Granted"
            case .denied: notifStatus = "Denied"
            case .notDetermined: notifStatus = "Not asked"
            @unknown default: notifStatus = "Unknown"
            }
        }
    }
}

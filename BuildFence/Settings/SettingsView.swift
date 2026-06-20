import SwiftUI

// MARK: - Settings — every control has a real, persisted effect

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var runStore: RunStore
    @EnvironmentObject var reminders: ReminderManager
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    @State private var toast: String? = nil
    @State private var showShare = false
    @State private var shareURL: URL? = nil
    @State private var confirmClear = false

    private let currencies = ["$", "€", "£", "₽", "₴", "zł"]

    var body: some View {
        CalcContainer("Settings", toast: $toast) {
            // THEME
            CalcSection("Appearance", icon: "paintbrush.fill") {
                Text("Theme").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                ChipRow(options: ThemeMode.allCases, title: { $0.rawValue },
                        selection: Binding(get: { appState.themeMode }, set: { appState.themeMode = $0 }))
                Text("Switches the whole app instantly and is remembered next launch.")
                    .font(.system(size: 11)).foregroundColor(Theme.textMuted)
            }

            // UNITS & CURRENCY
            CalcSection("Units & currency", icon: "ruler.fill") {
                Text("Units").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                ChipRow(options: Units.allCases, title: { $0.rawValue },
                        selection: Binding(get: { appState.units }, set: { appState.units = $0 }))
                Text("Currency").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                ChipRow(options: currencies, title: { $0 },
                        selection: Binding(get: { appState.prefs.currency }, set: { appState.prefs.currency = $0 }))
            }

            // DEFAULTS
            CalcSection("Run defaults", icon: "slider.horizontal.3") {
                Text("Default Fence Type").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                ChipRow(options: FenceType.allCases, title: { $0.rawValue },
                        selection: Binding(get: { appState.defaultFenceType }, set: { appState.defaultFenceType = $0 }), icon: { $0.iconName })
                Text("Default Spacing").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                ChipRow(options: SpacingPref.allCases, title: { $0.rawValue },
                        selection: Binding(get: { appState.defaultSpacingPref }, set: { appState.defaultSpacingPref = $0 }))
                VStack(alignment: .leading, spacing: 7) {
                    Text("Default reserve: \(Int(appState.prefs.reservePercent))%")
                        .font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                    Slider(value: Binding(get: { appState.prefs.reservePercent }, set: { appState.prefs.reservePercent = $0 }), in: 0...25, step: 1)
                }
            }

            // NOTIFICATIONS
            CalcSection("Notifications", icon: "bell.fill") {
                Toggle(isOn: Binding(
                    get: { appState.prefs.notificationsEnabled },
                    set: { newVal in
                        appState.prefs.notificationsEnabled = newVal
                        if newVal {
                            reminders.requestAuthorization { granted in
                                toast = granted ? "Notifications on" : "Allow in iOS Settings"
                            }
                        } else {
                            reminders.clearAll()
                            toast = "Reminders cleared"
                        }
                    }
                )) {
                    Text("Enable build reminders").font(.system(size: 14)).foregroundColor(Theme.textPrimary)
                }
                Text(reminders.authorized ? "Authorized — \(reminders.reminders.count) scheduled" : "Not authorized yet")
                    .font(.system(size: 11)).foregroundColor(Theme.textMuted)
            }

            // DATA
            CalcSection("Data", icon: "externaldrive.fill") {
                ResultRow(label: "Saved runs", value: "\(runStore.runs.count)", tint: Theme.primary)
                SecondaryButton(title: "Export / Backup Data", icon: "square.and.arrow.up") { exportData() }
                GhostButton(title: "Replay Onboarding", icon: "arrow.counterclockwise") {
                    hasCompletedOnboarding = false
                    toast = "Onboarding will show next launch"
                }
            }

            // DANGER
            CalcSection("Danger zone", icon: "exclamationmark.triangle.fill") {
                if confirmClear {
                    Text("This deletes every run permanently.").font(.system(size: 12)).foregroundColor(Theme.defect)
                    HStack(spacing: 12) {
                        DangerButton(title: "Delete All", icon: "trash") {
                            runStore.clearAll(); confirmClear = false; toast = "All runs deleted"
                        }
                        GhostButton(title: "Cancel") { confirmClear = false }
                    }
                } else {
                    DangerButton(title: "Clear All Runs", icon: "trash") { confirmClear = true }
                }
            }

            HStack {
                Spacer()
                Text("Build Fence · all data stays on this device").font(.system(size: 11)).foregroundColor(Theme.textMuted)
                Spacer()
            }
        }
        .sheet(isPresented: $showShare) {
            if let url = shareURL { ShareSheet(items: [url]) }
        }
        .onAppear { reminders.refreshAuthStatus() }
    }

    private func exportData() {
        guard let data = Persistence.rawData(key: StoreKeys.runs) else {
            toast = "Nothing to export"; return
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("BuildFence-backup.json")
        do {
            try data.write(to: url)
            shareURL = url
            showShare = true
        } catch {
            toast = "Export failed"
        }
    }
}

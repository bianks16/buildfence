import SwiftUI

// MARK: - 19. Reminders Center

struct RemindersScreen: View {
    @EnvironmentObject var reminders: ReminderManager
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil

    @State private var type: ReminderType = .concreteCured
    @State private var when = Date().addingTimeInterval(3600)
    @State private var repeatInterval: RepeatInterval = .none
    @State private var runTitle: String = ""

    var body: some View {
        CalcContainer("Reminders Center", toast: $toast) {
            if !reminders.authorized {
                FenceCard(tint: Theme.cardAlt) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            Image(systemName: "bell.badge.fill").foregroundColor(Theme.primary)
                            Text("Enable notifications").font(.system(size: 15, weight: .bold)).foregroundColor(Theme.textPrimary)
                        }
                        Text("Allow local reminders for cure waits, restocking and plumb checks.")
                            .font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                        SecondaryButton(title: "Allow Notifications", icon: "checkmark") {
                            reminders.requestAuthorization { granted in toast = granted ? "Enabled" : "Denied in Settings" }
                        }
                    }
                }
            }

            CalcSection("New reminder", icon: "bell.fill") {
                EnumPicker(label: "Reminder Type", options: ReminderType.allCases, title: { $0.rawValue }, selection: $type)
                DatePicker("When", selection: $when)
                    .datePickerStyle(CompactDatePickerStyle())
                    .accentColor(Theme.primary)
                    .font(.system(size: 14))
                    .foregroundColor(Theme.textPrimary)
                EnumPicker(label: "Repeat", options: RepeatInterval.allCases, title: { $0.rawValue }, selection: $repeatInterval)
                if !runStore.runs.isEmpty {
                    EnumPicker(label: "Run", options: ["(none)"] + runStore.runs.map { $0.title },
                               title: { $0 }, selection: $runTitle)
                }
            }

            PrimaryButton(title: "Add Reminder", icon: "plus") {
                let r = Reminder(typeRaw: type.rawValue, fireDate: when, repeatRaw: repeatInterval.rawValue,
                                 runTitle: runTitle == "(none)" ? "" : runTitle, enabled: true)
                reminders.add(r)
                toast = "Reminder scheduled"
            }

            if !reminders.reminders.isEmpty {
                CalcSection("Scheduled (\(reminders.reminders.count))", icon: "list.bullet") {
                    ForEach(reminders.reminders) { r in
                        HStack(spacing: 10) {
                            Image(systemName: r.type.iconName).foregroundColor(r.enabled ? Theme.primary : Theme.textMuted)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(r.type.rawValue).font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.textPrimary)
                                Text(dateString(r.fireDate) + (r.repeatInterval == .none ? "" : " · \(r.repeatInterval.rawValue)"))
                                    .font(.system(size: 11)).foregroundColor(Theme.textSecondary)
                            }
                            Spacer()
                            Toggle("", isOn: Binding(get: { r.enabled }, set: { _ in reminders.toggle(r) })).labelsHidden()
                            Button(action: { reminders.remove(r) }) {
                                Image(systemName: "trash").font(.system(size: 13)).foregroundColor(Theme.defect)
                            }
                        }
                    }
                }
            }

            HStack(spacing: 12) {
                SecondaryButton(title: "Keep Reminders", icon: "tray.and.arrow.down") { toast = "Saved" }
                GhostButton(title: "Clear All") { reminders.clearAll(); toast = "Cleared" }
            }
            NavCard(icon: "doc.text.fill", title: "Open Reports", subtitle: "Build a PDF report", tint: Theme.line) { ReportsExportScreen() }
        }
        .onAppear { reminders.refreshAuthStatus() }
    }

    private func dateString(_ d: Date) -> String {
        let f = DateFormatter(); f.dateStyle = .short; f.timeStyle = .short
        return f.string(from: d)
    }
}

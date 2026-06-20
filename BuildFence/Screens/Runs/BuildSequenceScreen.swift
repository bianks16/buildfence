import SwiftUI

// MARK: - 17. Build Sequence — right order, panels locked until concrete cures

struct BuildSequenceScreen: View {
    @EnvironmentObject var runStore: RunStore
    @EnvironmentObject var reminders: ReminderManager
    @State private var toast: String? = nil

    var body: some View {
        RunGate { run in
            CalcContainer("Build Sequence", toast: $toast) {
                CalcSection("Build in the right order", icon: "list.number") {
                    Text("Panels stay locked until posts are set and the concrete has cured.")
                        .font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                    if run.wrappedValue.buildSteps.isEmpty {
                        PrimaryButton(title: "Set Sequence", icon: "wand.and.stars") {
                            var r = run.wrappedValue
                            r.buildSteps = BuildSequenceEngine.steps(for: r)
                            run.wrappedValue = r
                            runStore.update(r)
                            toast = "Sequence created"
                        }
                    } else {
                        ForEach(run.wrappedValue.buildSteps) { step in
                            stepRow(step: step, run: run)
                        }
                    }
                }

                if !run.wrappedValue.buildSteps.isEmpty {
                    CalcSection("Cure window", icon: "timer") {
                        NumberField(label: "Cure Wait (days)", value: Binding(
                            get: { Double(run.wrappedValue.cureDays) },
                            set: { run.cureDays.wrappedValue = max(1, Int($0)) }
                        ), suffix: "days")
                        SecondaryButton(title: "Remind me when cured", icon: "bell.fill") {
                            let fire = Calendar.current.date(byAdding: .day, value: run.wrappedValue.cureDays, to: Date()) ?? Date().addingTimeInterval(86400)
                            reminders.add(Reminder(typeRaw: ReminderType.concreteCured.rawValue, fireDate: fire,
                                                   repeatRaw: RepeatInterval.none.rawValue, runTitle: run.wrappedValue.title, enabled: true))
                            toast = "Reminder set in \(run.wrappedValue.cureDays) days"
                        }
                    }

                    HStack(spacing: 12) {
                        SecondaryButton(title: "Keep Sequence", icon: "tray.and.arrow.down") { runStore.update(run.wrappedValue); toast = "Saved" }
                        GhostButton(title: "Reset") {
                            var r = run.wrappedValue; r.buildSteps = BuildSequenceEngine.steps(for: r)
                            run.wrappedValue = r; runStore.update(r); toast = "Reset"
                        }
                    }
                    NavCard(icon: "signature", title: "Open Approval", subtitle: "Record a sign-off decision", tint: Theme.ok) { ApprovalScreen() }
                }
            }
        }
    }

    private func stepRow(step: BuildStep, run: Binding<FenceRun>) -> some View {
        let locked = step.isLocked
        return Button(action: {
            guard !locked else { toast = "Locked — finish posts & cure first"; return }
            toggle(step, run: run)
        }) {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(step.isDone ? Theme.ok : (locked ? Theme.bgSoft : Theme.cardAlt)).frame(width: 30, height: 30)
                    if locked {
                        Image(systemName: "lock.fill").font(.system(size: 12)).foregroundColor(Theme.textMuted)
                    } else if step.isDone {
                        Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                    } else {
                        Text("\(step.index + 1)").font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textSecondary)
                    }
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(step.title).font(.system(size: 15, weight: .semibold))
                        .foregroundColor(locked ? Theme.textMuted : Theme.textPrimary)
                    Text(step.detail).font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(ScaleButtonStyle(scale: 0.99))
    }

    private func toggle(_ step: BuildStep, run: Binding<FenceRun>) {
        guard let idx = run.wrappedValue.buildSteps.firstIndex(where: { $0.id == step.id }) else { return }
        run.buildSteps.wrappedValue[idx].isDone.toggle()
        // Re-evaluate locks: index>=4 unlock only when posts set (index 2) + cure (index 3) done.
        let cureDone = run.wrappedValue.buildSteps.first(where: { $0.index == 3 })?.isDone ?? false
        run.buildSteps.wrappedValue = BuildSequenceEngine.relock(run.wrappedValue.buildSteps, cureDone: cureDone)
        runStore.update(run.wrappedValue)
    }
}

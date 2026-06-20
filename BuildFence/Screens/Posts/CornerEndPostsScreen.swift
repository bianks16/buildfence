import SwiftUI

// MARK: - 05. Corner & End Posts

struct CornerEndPostsScreen: View {
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil

    var body: some View {
        RunGate { run in
            CalcContainer("Corner & End Posts", toast: $toast) {
                CalcSection("Reinforced posts", icon: "arrow.up.left.and.arrow.down.right") {
                    Text("Corner, end and gate posts carry the load — set them larger and deeper.")
                        .font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                    StepperField(label: "Corner Posts", value: run.cornerPosts)
                    StepperField(label: "End Posts", value: run.endPosts)
                    ResultRow(label: "Gate Posts (auto)", value: "\(run.wrappedValue.gatePosts)", tint: Theme.gate)
                    Toggle(isOn: run.bracing) {
                        Text("Add bracing / struts").font(.system(size: 14)).foregroundColor(Theme.textPrimary)
                    }
                }

                CalcSection("Result", icon: "checkmark.seal.fill") {
                    HStack(spacing: 10) {
                        StatPill(value: "\(run.wrappedValue.cornerPosts)", label: "Corner", tint: Theme.secondary)
                        StatPill(value: "\(run.wrappedValue.endPosts)", label: "End", tint: Theme.line)
                        StatPill(value: "\(run.wrappedValue.gatePosts)", label: "Gate", tint: Theme.gate)
                    }
                    ResultRow(label: "Total reinforced", value: "\(run.wrappedValue.totalSpecialPosts)", tint: Theme.primary)
                    Text("These posts go in larger/deeper so the line won't pull or lean.")
                        .font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                }

                PrimaryButton(title: "Set Special Posts", icon: "checkmark") { runStore.update(run.wrappedValue); toast = "Special posts set" }
                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep Posts", icon: "tray.and.arrow.down") { runStore.update(run.wrappedValue); toast = "Saved" }
                    GhostButton(title: "Clear") { run.cornerPosts.wrappedValue = 0; run.endPosts.wrappedValue = 2; toast = "Cleared" }
                }
                NavCard(icon: "line.diagonal", title: "Open Slope Handling", subtitle: "Stepped or raked", tint: Theme.attention, fire: true) { SlopeHandlingScreen() }
            }
        }
    }
}

// Integer stepper field
struct StepperField: View {
    let label: String
    @Binding var value: Int
    var minValue: Int = 0
    var body: some View {
        HStack {
            Text(label).font(.system(size: 14, weight: .medium)).foregroundColor(Theme.textPrimary)
            Spacer()
            HStack(spacing: 14) {
                stepButton("minus") { if value > minValue { value -= 1 } }
                Text("\(value)").font(.system(size: 17, weight: .bold)).foregroundColor(Theme.primary).frame(minWidth: 28)
                stepButton("plus") { value += 1 }
            }
        }
    }
    private func stepButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 13, weight: .bold)).foregroundColor(Color(UIColor(rgb: 0x0E1B2C)))
                .frame(width: 32, height: 32).background(Circle().fill(Theme.secondary))
        }
        .buttonStyle(ScaleButtonStyle(scale: 0.85))
    }
}

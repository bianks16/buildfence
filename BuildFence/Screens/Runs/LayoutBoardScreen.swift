import SwiftUI

// MARK: - 14. Layout Board — top-down plan of the whole line

struct LayoutBoardScreen: View {
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil
    @State private var snap = true

    var body: some View {
        RunGate { run in
            CalcContainer("Layout Board", toast: $toast) {
                CalcSection("Whole fence line", icon: "square.grid.2x2.fill") {
                    LayoutBoardCanvas(run: run.wrappedValue)
                        .frame(height: 230)
                    HStack(spacing: 16) {
                        legend(Theme.line, "line")
                        legend(Theme.post, "posts")
                        legend(Theme.secondary, "corner")
                        legend(Theme.gate, "gate")
                    }
                }

                CalcSection("Plan items", icon: "slider.horizontal.3") {
                    ResultRow(label: "Posts placed", value: "\(run.wrappedValue.postCount)", tint: Theme.primary)
                    ResultRow(label: "Corners", value: "\(run.wrappedValue.cornerPosts)", tint: Theme.secondary)
                    ResultRow(label: "Gates", value: "\(run.wrappedValue.gates.count)", tint: Theme.gate)
                    Toggle(isOn: $snap) {
                        Text("Snap items to the line").font(.system(size: 14)).foregroundColor(Theme.textPrimary)
                    }
                    MultilineField(text: run.layoutNotes, placeholder: "Layout notes for the crew…")
                }

                PrimaryButton(title: "Keep Layout", icon: "checkmark") { runStore.update(run.wrappedValue); toast = "Layout saved" }
                NavCard(icon: "doc.text.fill", title: "Open Run Detail", subtitle: "Back to the run card", tint: Theme.line) { RunDetailScreen(runID: run.wrappedValue.id) }
            }
        }
    }

    private func legend(_ c: Color, _ t: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(c).frame(width: 9, height: 9)
            Text(t).font(.system(size: 11)).foregroundColor(Theme.textSecondary)
        }
    }
}

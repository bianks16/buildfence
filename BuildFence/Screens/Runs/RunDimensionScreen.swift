import SwiftUI

// MARK: - 01. Run Dimension Capture

struct RunDimensionScreen: View {
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil

    var body: some View {
        RunGate { run in
            CalcContainer("Run Dimension Capture", toast: $toast) {
                CalcSection("Measure the line", icon: "ruler.fill") {
                    FenceLineView(postCount: max(2, run.wrappedValue.postCount)).frame(height: 80)
                    LabeledField(label: "Project / Run", text: run.title)
                    NumberField(label: "Run Length", value: run.runLength, suffix: "m")
                    EnumPicker(label: "Terrain", options: Terrain.allCases, title: { $0.rawValue }, selection: run.terrain)
                    EnumPicker(label: "Boundary Side", options: BoundarySide.allCases, title: { $0.rawValue }, selection: run.boundary.side)
                    NumberField(label: "Tolerance", value: run.toleranceMM, suffix: "mm")
                }

                CalcSection("Result", icon: "checkmark.seal.fill") {
                    ResultRow(label: "Validated length", value: String(format: "%.1f m", run.wrappedValue.runLength), tint: Theme.line)
                    ResultRow(label: "Terrain", value: run.wrappedValue.terrain.rawValue,
                              tint: run.wrappedValue.terrain == .slope ? Theme.attention : Theme.ok)
                    Text("Validated length is the basis for post, section and concrete distribution.")
                        .font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                }

                PrimaryButton(title: "Lock Run", icon: "lock.fill") {
                    var r = run.wrappedValue
                    runStore.recomputeSpacing(&r)
                    runStore.recomputePanels(&r)
                    run.wrappedValue = r
                    toast = "Run locked — \(r.postCount) posts"
                }
                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep Measure", icon: "tray.and.arrow.down") {
                        runStore.update(run.wrappedValue); toast = "Saved"
                    }
                    GhostButton(title: "Clear") {
                        run.runLength.wrappedValue = 0
                        run.toleranceMM.wrappedValue = 0
                        toast = "Cleared"
                    }
                }
                NavCard(icon: "chart.bar.fill", title: "Open Post Spacing",
                        subtitle: "Space posts evenly along the run", tint: Theme.primary, fire: true) { PostSpacingScreen() }
            }
        }
    }
}

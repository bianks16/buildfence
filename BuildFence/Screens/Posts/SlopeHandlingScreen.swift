import SwiftUI

// MARK: - 06. Slope Handling (🔥) — stepped vs raked

struct SlopeHandlingScreen: View {
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil

    var body: some View {
        RunGate { run in
            let result = SlopeEngine.compute(runLength: run.wrappedValue.runLength,
                                             slopePercent: run.wrappedValue.slope.slopePercent,
                                             method: run.wrappedValue.slope.method,
                                             sectionCount: run.wrappedValue.sectionCount,
                                             spacing: run.wrappedValue.actualSpacing,
                                             preferredStepHeight: run.wrappedValue.slope.stepHeight)
            return CalcContainer("Slope Handling", toast: $toast) {
                CalcSection("Handle the slope", icon: "line.diagonal") {
                    SlopeDiagram(method: run.wrappedValue.slope.method,
                                 slopePercent: run.wrappedValue.slope.slopePercent,
                                 sections: max(2, run.wrappedValue.sectionCount))
                        .frame(height: 150)
                    NumberField(label: "Slope %", value: run.slope.slopePercent, suffix: "%")
                    EnumPicker(label: "Method", options: SlopeMethod.allCases, title: { $0.rawValue }, selection: run.slope.method)
                    Text(run.wrappedValue.slope.method.detail).font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                    if run.wrappedValue.slope.method == .stepped {
                        NumberField(label: "Step Height", value: run.slope.stepHeight, suffix: "m")
                    } else {
                        NumberField(label: "Section Adjust", value: run.slope.sectionAdjust, suffix: "m")
                    }
                }

                CalcSection("Result", icon: "checkmark.seal.fill") {
                    ResultRow(label: "Total rise", value: String(format: "%.2f m", result.totalRise), tint: Theme.line)
                    if result.method == .stepped {
                        ResultRow(label: "Steps", value: "\(result.stepCount)", tint: Theme.primary)
                        ResultRow(label: "Step height", value: String(format: "%.0f mm", result.stepHeight * 1000), tint: Theme.secondary)
                    } else {
                        ResultRow(label: "Raked section length", value: String(format: "%.2f m", result.rakedSectionLength), tint: Theme.secondary)
                    }
                    Text(result.note).font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                }

                PrimaryButton(title: "Apply Slope", icon: "checkmark") {
                    var r = run.wrappedValue
                    if r.slope.slopePercent > 0 { r.terrain = .slope }
                    run.wrappedValue = r
                    runStore.update(r)
                    toast = "Slope applied (\(r.slope.method.rawValue))"
                }
                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep Slope", icon: "tray.and.arrow.down") { runStore.update(run.wrappedValue); toast = "Saved" }
                    GhostButton(title: "Clear") { run.slope.wrappedValue = SlopeConfig(); toast = "Cleared" }
                }
                NavCard(icon: "cylinder.fill", title: "Open Post Hole & Concrete",
                        subtitle: "Depth & concrete per hole", tint: Theme.line, fire: true) { PostHoleConcreteScreen() }
            }
        }
    }
}

import SwiftUI

// MARK: - 13. Cost Estimate

struct CostEstimateScreen: View {
    @EnvironmentObject var runStore: RunStore
    @EnvironmentObject var appState: AppState
    @State private var toast: String? = nil

    var body: some View {
        RunGate { run in
            let cost = CostEngine.compute(for: run.wrappedValue)
            let cur = appState.prefs.currency
            return CalcContainer("Cost Estimate", toast: $toast) {
                CalcSection("Add labor & reserve", icon: "dollarsign.circle.fill") {
                    NumberField(label: "Labor", value: run.laborCost, suffix: cur)
                    VStack(alignment: .leading, spacing: 7) {
                        Text("Reserve: \(Int(run.wrappedValue.reservePercent))%").font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.textPrimary)
                        Slider(value: run.reservePercent, in: 0...25, step: 1)
                    }
                }

                CalcSection("Breakdown", icon: "list.bullet.rectangle") {
                    ForEach(cost.lines) { line in
                        ResultRow(label: line.label, value: cur + String(format: "%.2f", line.amount))
                    }
                    Divider().background(Theme.divider)
                    ResultRow(label: "Subtotal", value: cur + String(format: "%.2f", cost.subtotal), tint: Theme.textPrimary)
                    ResultRow(label: "Reserve", value: cur + String(format: "%.2f", cost.reserve), tint: Theme.secondary)
                    HStack {
                        Text("TOTAL").font(.system(size: 16, weight: .heavy)).foregroundColor(Theme.textPrimary)
                        Spacer()
                        Text(cur + String(format: "%.2f", cost.total)).font(.system(size: 20, weight: .heavy)).foregroundColor(Theme.ok)
                    }
                }

                PrimaryButton(title: "Calculate Cost", icon: "wand.and.stars") {
                    var r = run.wrappedValue
                    r.costLines = cost.lines
                    r.currency = cur
                    run.wrappedValue = r
                    toast = "Total \(cur)\(String(format: "%.0f", cost.total))"
                }
                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep Estimate", icon: "tray.and.arrow.down") {
                        var r = run.wrappedValue; r.costLines = cost.lines; r.currency = cur; run.wrappedValue = r
                        runStore.update(r); toast = "Saved"
                    }
                    GhostButton(title: "Clear") { run.laborCost.wrappedValue = 0; toast = "Reset" }
                }
                NavCard(icon: "square.grid.2x2.fill", title: "Open Layout Board", subtitle: "See the whole line", tint: Theme.primary) { LayoutBoardScreen() }
            }
        }
    }
}

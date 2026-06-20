import SwiftUI

// MARK: - 12. Material List

struct MaterialListScreen: View {
    @EnvironmentObject var runStore: RunStore
    @EnvironmentObject var appState: AppState
    @State private var toast: String? = nil

    var body: some View {
        RunGate { run in
            let items = MaterialEngine.build(for: run.wrappedValue)
            return CalcContainer("Material List", toast: $toast) {
                CalcSection("Reserve", icon: "percent") {
                    VStack(alignment: .leading, spacing: 7) {
                        Text("Waste reserve: \(Int(run.wrappedValue.reservePercent))%")
                            .font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.textPrimary)
                        Slider(value: run.reservePercent, in: 0...25, step: 1)
                    }
                }

                CalcSection("Full list", icon: "shippingbox.fill") {
                    ForEach(items) { item in
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name).font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.textPrimary)
                                if !item.note.isEmpty {
                                    Text(item.note).font(.system(size: 11)).foregroundColor(Theme.textMuted)
                                }
                            }
                            Spacer()
                            Text(qty(item)).font(.system(size: 14, weight: .bold)).foregroundColor(Theme.primary)
                        }
                        if item.id != items.last?.id { Divider().background(Theme.divider) }
                    }
                }

                PrimaryButton(title: "Build List", icon: "wand.and.stars") {
                    var r = run.wrappedValue
                    r.materials = items
                    run.wrappedValue = r
                    toast = "\(items.count) line items"
                }
                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep List", icon: "tray.and.arrow.down") {
                        var r = run.wrappedValue; r.materials = items; run.wrappedValue = r
                        runStore.update(r); toast = "Saved"
                    }
                    GhostButton(title: "Clear") { run.reservePercent.wrappedValue = 10; toast = "Reset" }
                }
                NavCard(icon: "dollarsign.circle.fill", title: "Open Cost Estimate", subtitle: "Price it up", tint: Theme.ok) { CostEstimateScreen() }
            }
        }
    }

    private func qty(_ item: MaterialItem) -> String {
        let q = item.quantity == item.quantity.rounded() ? String(Int(item.quantity)) : String(format: "%.2f", item.quantity)
        return "\(q) \(item.unit)"
    }
}

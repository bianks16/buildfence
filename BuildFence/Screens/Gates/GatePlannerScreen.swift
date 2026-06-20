import SwiftUI

// MARK: - 08. Gate Planner (🔥)

struct GatePlannerScreen: View {
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil

    // New-gate inputs
    @State private var name = "Gate"
    @State private var width: Double = 1.0
    @State private var leaf: GateLeaf = .single
    @State private var swing: SwingDirection = .inward
    @State private var hardware = "Standard hinges + latch"

    private var previewGate: Gate {
        Gate(name: name, width: width, leaf: leaf, swing: swing, hardwareNote: hardware)
    }

    var body: some View {
        RunGate { run in
            let hw = GateEngine.hardware(for: previewGate)
            return CalcContainer("Gate Planner", toast: $toast) {
                CalcSection("Design the gate", icon: "key.fill") {
                    GateDiagram(leaf: leaf, swing: swing).frame(height: 130)
                    LabeledField(label: "Gate name", text: $name, placeholder: "Drive gate")
                    NumberField(label: "Gate Width", value: $width, suffix: "m")
                    EnumPicker(label: "Single / Double", options: GateLeaf.allCases, title: { $0.rawValue }, selection: $leaf)
                    EnumPicker(label: "Swing", options: SwingDirection.allCases, title: { $0.rawValue }, selection: $swing)
                    LabeledField(label: "Hardware", text: $hardware, placeholder: "Hinges, latch, drop bolt")
                }

                CalcSection("Hardware kit", icon: "checkmark.seal.fill") {
                    HStack(spacing: 10) {
                        StatPill(value: "\(hw.hinges)", label: "Hinges", tint: Theme.gate)
                        StatPill(value: "\(hw.latches)", label: "Latches", tint: Theme.primary)
                        StatPill(value: "\(hw.dropBolts)", label: "Drop bolts", tint: Theme.secondary)
                    }
                    ResultRow(label: "Reinforced posts", value: "\(hw.reinforcedPosts)", tint: Theme.line)
                    Text(hw.summary).font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                }

                PrimaryButton(title: "Add Gate", icon: "plus") {
                    run.gates.wrappedValue.append(previewGate)
                    runStore.update(run.wrappedValue)
                    toast = "Gate added"
                }

                if !run.wrappedValue.gates.isEmpty {
                    CalcSection("Gates on this run (\(run.wrappedValue.gates.count))", icon: "list.bullet") {
                        ForEach(run.wrappedValue.gates) { g in
                            HStack(spacing: 10) {
                                Image(systemName: "key.fill").foregroundColor(Theme.gate)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(g.name).font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.textPrimary)
                                    Text(String(format: "%.1f m · %@ · %@", g.width, g.leaf.rawValue, g.swing.rawValue))
                                        .font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                                }
                                Spacer()
                                Button(action: {
                                    run.gates.wrappedValue.removeAll { $0.id == g.id }
                                    runStore.update(run.wrappedValue)
                                }) { Image(systemName: "trash").font(.system(size: 13)).foregroundColor(Theme.defect) }
                            }
                        }
                    }
                }

                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep Gate", icon: "tray.and.arrow.down") { runStore.update(run.wrappedValue); toast = "Saved" }
                    GhostButton(title: "Clear Fields") { name = "Gate"; width = 1.0; hardware = "Standard hinges + latch"; toast = "Cleared" }
                }
                NavCard(icon: "ruler.fill", title: "Open Height & Privacy", subtitle: "Height & bottom gap", tint: Theme.line) { HeightPrivacyScreen() }
            }
        }
    }
}

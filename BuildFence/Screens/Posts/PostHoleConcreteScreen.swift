import SwiftUI

// MARK: - 07. Post Hole & Concrete (🔥)

struct PostHoleConcreteScreen: View {
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil

    var body: some View {
        RunGate { run in
            let c = ConcreteEngine.compute(fenceHeight: run.wrappedValue.heightPrivacy.height,
                                           soil: run.wrappedValue.soil,
                                           postCount: run.wrappedValue.postCount,
                                           overrideDepth: run.wrappedValue.postHole.depth > 0 ? run.wrappedValue.postHole.depth : nil,
                                           overrideDiameter: run.wrappedValue.postHole.diameter > 0 ? run.wrappedValue.postHole.diameter : nil)
            return CalcContainer("Post Hole & Concrete", toast: $toast) {
                CalcSection("Size the holes", icon: "cylinder.fill") {
                    PostHoleDiagram(depth: c.depth, diameter: c.diameter, postHeight: run.wrappedValue.heightPrivacy.height)
                        .frame(height: 160)
                    NumberField(label: "Post / Fence Height", value: run.heightPrivacy.height, suffix: "m")
                    EnumPicker(label: "Soil Type", options: SoilType.allCases, title: { $0.rawValue }, selection: run.soil)
                    NumberField(label: "Hole Depth (override)", value: run.postHole.depth, suffix: "m")
                    NumberField(label: "Hole Diameter (override)", value: run.postHole.diameter, suffix: "m")
                }

                CalcSection("Concrete", icon: "drop.fill") {
                    HStack(spacing: 10) {
                        StatPill(value: String(format: "%.2f", c.depth), label: "Depth m", tint: Theme.line)
                        StatPill(value: String(format: "%.2f", c.diameter), label: "Ø m", tint: Theme.secondary)
                        StatPill(value: String(format: "%.3f", c.volumePerHole), label: "m³/hole", tint: Theme.primary)
                    }
                    ResultRow(label: "Total concrete", value: String(format: "%.2f m³", c.totalVolume), tint: Theme.primary)
                    ResultRow(label: "Bags (20 kg)", value: "\(c.totalBags) bags", tint: Theme.secondary)
                    Text(c.note).font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                }

                PrimaryButton(title: "Calc Holes", icon: "wand.and.stars") {
                    var r = run.wrappedValue
                    r.postHole.depth = c.depth
                    r.postHole.diameter = c.diameter
                    r.postHole.concretePerHole = c.volumePerHole
                    run.wrappedValue = r
                    toast = "\(c.totalBags) bags total"
                }
                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep Holes", icon: "tray.and.arrow.down") { runStore.update(run.wrappedValue); toast = "Saved" }
                    GhostButton(title: "Clear") { run.postHole.wrappedValue = PostHoleSpec(); toast = "Reset" }
                }
                NavCard(icon: "key.fill", title: "Open Gate Planner", subtitle: "Plan gates, swing & hardware", tint: Theme.gate, fire: true) { GatePlannerScreen() }
            }
        }
    }
}

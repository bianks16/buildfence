import SwiftUI

// MARK: - 10. Rail & Fixings

struct RailFixingsScreen: View {
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil

    var body: some View {
        RunGate { run in
            let rf = RailFixingEngine.compute(railsPerSection: run.wrappedValue.railFixings.railsPerSection,
                                              sectionCount: run.wrappedValue.sectionCount,
                                              postCount: run.wrappedValue.postCount,
                                              picketCount: run.wrappedValue.sectionType == .picket ? run.wrappedValue.panelsOrPickets : 0)
            return CalcContainer("Rail & Fixings", toast: $toast) {
                CalcSection("Rails & crew kit", icon: "wrench.and.screwdriver.fill") {
                    StepperField(label: "Rails per Section", value: run.railFixings.railsPerSection, minValue: 1)
                    ResultRow(label: "Sections", value: "\(run.wrappedValue.sectionCount)", tint: Theme.line)
                    ResultRow(label: "Posts", value: "\(run.wrappedValue.postCount)", tint: Theme.primary)
                }

                CalcSection("Result", icon: "checkmark.seal.fill") {
                    HStack(spacing: 10) {
                        StatPill(value: "\(rf.rails)", label: "Rails", tint: Theme.line)
                        StatPill(value: "\(rf.brackets)", label: "Brackets", tint: Theme.secondary)
                    }
                    HStack(spacing: 10) {
                        StatPill(value: "\(rf.screws)", label: "Screws", tint: Theme.primary)
                        StatPill(value: "\(rf.postCaps)", label: "Post caps", tint: Theme.gate)
                    }
                }

                PrimaryButton(title: "Build Fixings", icon: "wand.and.stars") {
                    var r = run.wrappedValue
                    runStore.recomputeRailFixings(&r)
                    run.wrappedValue = r
                    toast = "\(rf.rails) rails, \(rf.screws) screws"
                }
                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep Fixings", icon: "tray.and.arrow.down") {
                        var r = run.wrappedValue; runStore.recomputeRailFixings(&r); run.wrappedValue = r
                        runStore.update(r); toast = "Saved"
                    }
                    GhostButton(title: "Clear") { run.railFixings.railsPerSection.wrappedValue = 2; toast = "Reset" }
                }
                NavCard(icon: "square.dashed", title: "Open Boundary & Setback", subtitle: "Property line & setback", tint: Theme.line) { BoundaryScreen() }
            }
        }
    }
}

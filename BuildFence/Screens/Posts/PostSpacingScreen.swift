import SwiftUI

// MARK: - 03. Post Spacing (🔥) — even split, no remnant

struct PostSpacingScreen: View {
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil

    var body: some View {
        RunGate { run in
            let result = SpacingEngine.compute(runLength: run.wrappedValue.runLength,
                                               desiredSpacing: max(0.3, run.wrappedValue.desiredSpacing))
            return CalcContainer("Post Spacing", toast: $toast) {
                CalcSection("Space posts evenly", icon: "chart.bar.fill") {
                    FenceLineView(postCount: result.postCount).frame(height: 90)
                    NumberField(label: "Run Length", value: run.runLength, suffix: "m")
                    NumberField(label: "Desired Post Spacing", value: run.desiredSpacing, suffix: "m")
                    Toggle(isOn: run.endAdjust) {
                        Text("Even split (avoid runt last bay)").font(.system(size: 14)).foregroundColor(Theme.textPrimary)
                    }
                }

                CalcSection("Result", icon: "checkmark.seal.fill") {
                    HStack(spacing: 10) {
                        StatPill(value: "\(result.postCount)", label: "Posts", tint: Theme.primary)
                        StatPill(value: "\(result.sectionCount)", label: "Bays", tint: Theme.line)
                        StatPill(value: String(format: "%.2f", result.actualSpacing), label: "Spacing m", tint: Theme.secondary)
                    }
                    if result.remnantAvoided {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(Theme.ok)
                            Text("Snapped to equal bays — the end of the line has no short stub.")
                                .font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                        }
                    } else {
                        Text("Spacing already divides evenly.").font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                    }
                }

                PrimaryButton(title: "Space Posts", icon: "wand.and.stars") {
                    var r = run.wrappedValue
                    runStore.recomputeSpacing(&r)
                    runStore.recomputePanels(&r)
                    run.wrappedValue = r
                    toast = "\(r.postCount) posts @ \(String(format: "%.2f", r.actualSpacing)) m"
                }
                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep Spacing", icon: "tray.and.arrow.down") {
                        var r = run.wrappedValue
                        runStore.recomputeSpacing(&r)
                        run.wrappedValue = r
                        runStore.update(r); toast = "Saved"
                    }
                    GhostButton(title: "Clear") { run.desiredSpacing.wrappedValue = run.wrappedValue.fenceType.defaultSpacing; toast = "Reset" }
                }
                NavCard(icon: "rectangle.grid.1x2.fill", title: "Open Panel Count",
                        subtitle: "Count panels / pickets with even gaps", tint: Theme.secondary, fire: true) { PanelCountScreen() }
            }
        }
    }
}

import SwiftUI

// MARK: - 04. Panel / Picket Count (🔥)

struct PanelCountScreen: View {
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil

    var body: some View {
        RunGate { run in
            let res = PanelPicketEngine.compute(sectionType: run.wrappedValue.sectionType,
                                                sectionCount: run.wrappedValue.sectionCount,
                                                sectionWidth: run.wrappedValue.actualSpacing,
                                                picketWidth: run.wrappedValue.picketWidth,
                                                gap: run.wrappedValue.picketGap)
            return CalcContainer("Panel / Picket Count", toast: $toast) {
                CalcSection("Count sections", icon: "rectangle.grid.1x2.fill") {
                    SectionPreview(sectionType: run.wrappedValue.sectionType, perSection: res.perSection)
                        .frame(height: 90)
                    EnumPicker(label: "Section Type", options: SectionType.allCases, title: { $0.rawValue }, selection: run.sectionType)
                    if run.wrappedValue.sectionType == .picket {
                        NumberField(label: "Picket Width", value: run.picketWidth, suffix: "m")
                        NumberField(label: "Gap", value: run.picketGap, suffix: "m")
                    }
                    ResultRow(label: "Bays in run", value: "\(run.wrappedValue.sectionCount)", tint: Theme.line)
                }

                CalcSection("Result", icon: "checkmark.seal.fill") {
                    if run.wrappedValue.sectionType == .panel {
                        ResultRow(label: "Panels", value: "\(res.totalUnits)", tint: Theme.primary)
                        Text("One panel per bay across the line.").font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                    } else {
                        HStack(spacing: 10) {
                            StatPill(value: "\(res.perSection)", label: "per bay", tint: Theme.line)
                            StatPill(value: "\(res.totalUnits)", label: "total pickets", tint: Theme.primary)
                            StatPill(value: String(format: "%.0f mm", res.actualGap * 1000), label: "even gap", tint: Theme.secondary)
                        }
                        Text("Gap recomputed so every bay has an even, consistent spacing.")
                            .font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                    }
                }

                PrimaryButton(title: "Calculate Sections", icon: "wand.and.stars") {
                    var r = run.wrappedValue
                    runStore.recomputePanels(&r)
                    run.wrappedValue = r
                    toast = "\(r.panelsOrPickets) \(r.sectionType == .panel ? "panels" : "pickets")"
                }
                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep Count", icon: "tray.and.arrow.down") {
                        var r = run.wrappedValue; runStore.recomputePanels(&r); run.wrappedValue = r
                        runStore.update(r); toast = "Saved"
                    }
                    GhostButton(title: "Clear") { run.picketGap.wrappedValue = 0.05; toast = "Reset" }
                }
                NavCard(icon: "arrow.up.left.and.arrow.down.right", title: "Open Corner & End Posts",
                        subtitle: "Reinforced posts", tint: Theme.secondary) { CornerEndPostsScreen() }
            }
        }
    }
}

// Visual of a single section with panel or pickets
struct SectionPreview: View {
    let sectionType: SectionType
    let perSection: Int
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                // posts
                RoundedRectangle(cornerRadius: 2).fill(Theme.post).frame(width: 8, height: h * 0.8).position(x: 14, y: h/2)
                RoundedRectangle(cornerRadius: 2).fill(Theme.post).frame(width: 8, height: h * 0.8).position(x: w - 14, y: h/2)
                if sectionType == .panel {
                    RoundedRectangle(cornerRadius: 4).fill(Theme.line.opacity(0.4))
                        .frame(width: w - 44, height: h * 0.62).position(x: w/2, y: h/2)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.line, lineWidth: 2).frame(width: w - 44, height: h * 0.62).position(x: w/2, y: h/2))
                } else {
                    let n = max(1, min(perSection, 14))
                    HStack(spacing: (w - 44) / CGFloat(n) * 0.4) {
                        ForEach(0..<n, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 2).fill(Theme.secondary).frame(width: 6)
                        }
                    }
                    .frame(width: w - 50, height: h * 0.66)
                    .position(x: w/2, y: h/2)
                }
            }
        }
    }
}

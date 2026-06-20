import SwiftUI

// MARK: - 11. Boundary & Setback

struct BoundaryScreen: View {
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil
    @State private var showPicker = false

    var body: some View {
        RunGate { run in
            CalcContainer("Boundary & Setback", toast: $toast) {
                CalcSection("Property line", icon: "square.dashed") {
                    // schematic of boundary + setback
                    GeometryReader { geo in
                        ZStack {
                            RoundedRectangle(cornerRadius: 10).fill(Theme.bgDepth)
                            Path { p in
                                p.move(to: CGPoint(x: 16, y: 20)); p.addLine(to: CGPoint(x: geo.size.width - 16, y: 20))
                            }.stroke(Theme.defect, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
                            let off = 20 + CGFloat(min(40, run.wrappedValue.boundary.setback * 60))
                            Path { p in
                                p.move(to: CGPoint(x: 16, y: off)); p.addLine(to: CGPoint(x: geo.size.width - 16, y: off))
                            }.stroke(Theme.line, lineWidth: 3)
                            Text("boundary").font(.system(size: 9)).foregroundColor(Theme.defect).position(x: 50, y: 12)
                            Text("fence").font(.system(size: 9)).foregroundColor(Theme.line).position(x: 40, y: off + 10)
                        }
                    }
                    .frame(height: 90)

                    LabeledField(label: "Boundary Line", text: run.boundary.lineNote, placeholder: "e.g. South line")
                    NumberField(label: "Setback", value: run.boundary.setback, suffix: "m")
                    EnumPicker(label: "Side", options: BoundarySide.allCases, title: { $0.rawValue }, selection: run.boundary.side)
                    SecondaryButton(title: run.wrappedValue.photo == nil ? "Add Photo" : "Replace Photo", icon: "camera.fill") { showPicker = true }
                }

                CalcSection("Result", icon: "checkmark.shield.fill") {
                    ResultRow(label: "Setback", value: String(format: "%.2f m on the %@ side", run.wrappedValue.boundary.setback, run.wrappedValue.boundary.side.rawValue), tint: Theme.line)
                    Text("Fence stands on your side with the right offset — recorded to avoid disputes.")
                        .font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                }

                PrimaryButton(title: "Set Boundary", icon: "checkmark") { runStore.update(run.wrappedValue); toast = "Boundary set" }
                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep", icon: "tray.and.arrow.down") { runStore.update(run.wrappedValue); toast = "Saved" }
                    GhostButton(title: "Clear") { run.boundary.wrappedValue = Boundary(); toast = "Cleared" }
                }
                NavCard(icon: "shippingbox.fill", title: "Open Material List", subtitle: "Full list for the run", tint: Theme.secondary) { MaterialListScreen() }
            }
            .sheet(isPresented: $showPicker) {
                ImagePicker(sourceType: .photoLibrary) { data in
                    if let data = data { run.photo.wrappedValue = data; runStore.update(run.wrappedValue) }
                }
            }
        }
    }
}

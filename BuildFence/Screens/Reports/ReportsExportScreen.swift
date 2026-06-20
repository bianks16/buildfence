import SwiftUI

// MARK: - 20. Reports & Export

struct ReportsExportScreen: View {
    @EnvironmentObject var runStore: RunStore
    @EnvironmentObject var appState: AppState
    @State private var toast: String? = nil
    @State private var includeSections = true
    @State private var format: ReportFormat = .detailed
    @State private var notes = ""
    @State private var shareURL: URL? = nil
    @State private var showShare = false
    @State private var generated = false

    var body: some View {
        RunGate { run in
            CalcContainer("Reports & Export", toast: $toast) {
                CalcSection("Report options", icon: "doc.text.fill") {
                    Toggle(isOn: $includeSections) {
                        Text("Include materials & cost").font(.system(size: 14)).foregroundColor(Theme.textPrimary)
                    }
                    EnumPicker(label: "Format", options: ReportFormat.allCases, title: { $0.rawValue }, selection: $format)
                    MultilineField(text: $notes, placeholder: "Notes for the report…")
                }

                if generated {
                    CalcSection("Preview", icon: "eye.fill") {
                        ResultRow(label: "Run", value: run.wrappedValue.title)
                        ResultRow(label: "Posts", value: "\(run.wrappedValue.postCount)", tint: Theme.primary)
                        ResultRow(label: "Sections", value: "\(run.wrappedValue.panelsOrPickets)", tint: Theme.line)
                        ResultRow(label: "Concrete", value: String(format: "%.2f m³", run.wrappedValue.postHole.concretePerHole * Double(run.wrappedValue.postCount)), tint: Theme.secondary)
                        ResultRow(label: "Gates", value: "\(run.wrappedValue.gates.count)", tint: Theme.gate)
                        ResultRow(label: "Sign-off", value: run.wrappedValue.signoff.decision.rawValue, tint: run.wrappedValue.signoff.decision.tint)
                    }
                }

                PrimaryButton(title: "Generate Report", icon: "doc.badge.gearshape") {
                    var r = run.wrappedValue
                    runStore.recomputeAll(&r)
                    run.wrappedValue = r
                    withAnimation { generated = true }
                    toast = "Report ready"
                }
                SecondaryButton(title: "Export PDF", icon: "square.and.arrow.up") {
                    if let url = PDFExporter.makeReport(for: run.wrappedValue,
                                                        includeSections: includeSections,
                                                        currency: appState.prefs.currency,
                                                        units: appState.units,
                                                        notes: notes) {
                        shareURL = url
                        showShare = true
                    } else {
                        toast = "Could not build PDF"
                    }
                }
                NavCard(icon: "map.fill", title: "Back to Runs", subtitle: "Return to your run list", tint: Theme.line) { RunDetailScreen(runID: run.wrappedValue.id) }
            }
            .sheet(isPresented: $showShare) {
                if let url = shareURL { ShareSheet(items: [url]) }
            }
        }
    }
}

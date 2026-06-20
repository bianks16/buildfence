import SwiftUI

// MARK: - 15. Defect Note

struct DefectNoteScreen: View {
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil
    @State private var showPicker = false
    @State private var type: DefectType = .leaningPost
    @State private var severity = 3
    @State private var fix = ""
    @State private var caption = ""
    @State private var pendingPhoto: Data? = nil

    var body: some View {
        RunGate { run in
            CalcContainer("Defect Note", toast: $toast) {
                CalcSection("Log a defect", icon: "exclamationmark.triangle.fill") {
                    if let data = pendingPhoto, let ui = UIImage(data: data) {
                        Image(uiImage: ui).resizable().scaledToFill().frame(height: 130).clipped().cornerRadius(10)
                    }
                    SecondaryButton(title: pendingPhoto == nil ? "Add Photo" : "Replace Photo", icon: "camera.fill") { showPicker = true }
                    EnumPicker(label: "Defect Type", options: DefectType.allCases, title: { $0.rawValue }, selection: $type)
                    VStack(alignment: .leading, spacing: 7) {
                        Text("Severity").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                        SeverityPicker(severity: $severity)
                    }
                    LabeledField(label: "Fix Action", text: $fix, placeholder: "Re-set post / replace panel")
                    LabeledField(label: "Caption", text: $caption, placeholder: "note")
                }

                PrimaryButton(title: "Pin Defect", icon: "mappin") {
                    var d = DefectNote(type: type, severityRaw: severity, fixAction: fix, caption: caption, photo: pendingPhoto)
                    d.date = Date()
                    run.defects.wrappedValue.insert(d, at: 0)
                    runStore.update(run.wrappedValue)
                    pendingPhoto = nil; fix = ""; caption = ""
                    toast = "Defect logged"
                }

                if !run.wrappedValue.defects.isEmpty {
                    CalcSection("History (\(run.wrappedValue.defects.count))", icon: "clock.fill") {
                        ForEach(run.wrappedValue.defects) { d in
                            HStack(spacing: 10) {
                                Circle().fill(d.severity.tint).frame(width: 10, height: 10)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(d.type.rawValue).font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.textPrimary)
                                    if !d.fixAction.isEmpty {
                                        Text(d.fixAction).font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                                    }
                                }
                                Spacer()
                                Text(d.severity.label).font(.system(size: 12, weight: .bold)).foregroundColor(d.severity.tint)
                                Button(action: {
                                    run.defects.wrappedValue.removeAll { $0.id == d.id }
                                    runStore.update(run.wrappedValue)
                                }) { Image(systemName: "trash").font(.system(size: 13)).foregroundColor(Theme.defect) }
                            }
                        }
                    }
                }

                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep Note", icon: "tray.and.arrow.down") { runStore.update(run.wrappedValue); toast = "Saved" }
                    GhostButton(title: "Clear Fields") { fix = ""; caption = ""; pendingPhoto = nil; toast = "Cleared" }
                }
                NavCard(icon: "doc.text.fill", title: "Open Run Detail", subtitle: "Back to the run card", tint: Theme.line) { RunDetailScreen(runID: run.wrappedValue.id) }
            }
            .sheet(isPresented: $showPicker) {
                ImagePicker(sourceType: .photoLibrary) { data in if let d = data { pendingPhoto = d } }
            }
        }
    }
}

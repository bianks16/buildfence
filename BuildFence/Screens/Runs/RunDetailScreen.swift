import SwiftUI

// MARK: - 16. Run Detail — the passport card for one run

struct RunDetailScreen: View {
    @EnvironmentObject var runStore: RunStore
    let runID: UUID
    @State private var toast: String? = nil
    @State private var showPicker = false

    var body: some View {
        if let binding = runStore.binding(for: runID) {
            content(binding)
        } else {
            EmptyRunState()
        }
    }

    private func content(_ run: Binding<FenceRun>) -> some View {
        CalcContainer("Run Detail", toast: $toast) {
            // Hero
            CalcSection("Overview", icon: "map.fill") {
                if let data = run.wrappedValue.photo, let ui = UIImage(data: data) {
                    Image(uiImage: ui).resizable().scaledToFill()
                        .frame(height: 140).clipped().cornerRadius(12)
                } else {
                    FenceLineView(postCount: max(2, run.wrappedValue.postCount))
                        .frame(height: 90)
                }
                LabeledField(label: "Project / Run", text: run.title)
                EnumPicker(label: "Status", options: RunStatus.allCases, title: { $0.rawValue }, selection: run.status)
            }

            // Stats
            HStack(spacing: 10) {
                StatPill(value: "\(run.wrappedValue.postCount)", label: "Posts", tint: Theme.primary)
                StatPill(value: "\(run.wrappedValue.sectionCount)", label: "Sections", tint: Theme.line)
                StatPill(value: "\(run.wrappedValue.gates.count)", label: "Gates", tint: Theme.gate)
            }
            HStack(spacing: 10) {
                StatPill(value: String(format: "%.0fm", run.wrappedValue.runLength), label: "Length", tint: Theme.secondary)
                StatPill(value: String(format: "%.2fm", run.wrappedValue.actualSpacing), label: "Spacing", tint: Theme.line)
                StatPill(value: "\(run.wrappedValue.defects.count)", label: "Defects",
                         tint: run.wrappedValue.defects.isEmpty ? Theme.ok : Theme.defect)
            }

            CalcSection("Notes", icon: "note.text") {
                MultilineField(text: run.layoutNotes, placeholder: "Notes about this run…")
            }

            // Actions
            PrimaryButton(title: "Update Run", icon: "checkmark") {
                runStore.update(run.wrappedValue)
                toast = "Run updated"
            }
            SecondaryButton(title: "Duplicate Run", icon: "doc.on.doc") {
                runStore.duplicate(run.wrappedValue)
                toast = "Run duplicated"
            }

            Text("Open").font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textSecondary)
            NavCard(icon: "photo.fill", title: "Open Markup", subtitle: "Mark obstacles & slope", tint: Theme.gate) { RunPhotoMarkupScreen() }
            NavCard(icon: "list.number", title: "Open Build Sequence", subtitle: "Concrete-cure gated steps", tint: Theme.secondary, fire: true) { BuildSequenceScreen() }
            NavCard(icon: "ruler.fill", title: "Dimension Capture", subtitle: "Length & terrain", tint: Theme.line) { RunDimensionScreen() }
        }
    }
}

// Reusable multiline editor (TextEditor with placeholder)
struct MultilineField: View {
    @Binding var text: String
    var placeholder: String = ""
    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 11).fill(Theme.bgSoft)
            if text.isEmpty {
                Text(placeholder).font(.system(size: 14)).foregroundColor(Theme.textMuted)
                    .padding(.horizontal, 14).padding(.vertical, 12)
            }
            TextEditor(text: $text)
                .font(.system(size: 14))
                .foregroundColor(Theme.textPrimary)
                .frame(minHeight: 90)
                .padding(.horizontal, 9).padding(.vertical, 5)
                .background(Color.clear)
        }
        .overlay(RoundedRectangle(cornerRadius: 11).stroke(Theme.cardBorder.opacity(0.5), lineWidth: 1))
    }
}

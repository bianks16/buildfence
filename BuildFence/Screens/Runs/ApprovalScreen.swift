import SwiftUI

// MARK: - 18. Approval Sign-off (finger signature)

struct ApprovalScreen: View {
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil

    var body: some View {
        RunGate { run in
            CalcContainer("Approval Sign-off", toast: $toast) {
                CalcSection("Decision", icon: "checkmark.seal.fill") {
                    LabeledField(label: "Reviewer", text: run.signoff.reviewer, placeholder: "Name")
                    EnumPicker(label: "Decision", options: SignoffDecision.allCases, title: { $0.rawValue }, selection: run.signoff.decision)
                    MultilineField(text: run.signoff.comment, placeholder: "Comment…")
                }

                CalcSection("Signature", icon: "signature") {
                    SignaturePad(strokes: run.signoff.signaturePoints)
                        .frame(height: 150)
                    GhostButton(title: "Clear Signature", icon: "xmark") {
                        run.signoff.signaturePoints.wrappedValue = []
                    }
                }

                CalcSection("Status", icon: "info.circle.fill") {
                    HStack {
                        StatusBadge(text: run.wrappedValue.signoff.decision.rawValue, tint: run.wrappedValue.signoff.decision.tint)
                        Spacer()
                        Text(dateString(run.wrappedValue.signoff.date)).font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                    }
                }

                PrimaryButton(title: "Approve Run", icon: "checkmark.circle.fill") {
                    run.signoff.decision.wrappedValue = .approved
                    run.signoff.signed.wrappedValue = true
                    run.signoff.date.wrappedValue = Date()
                    run.status.wrappedValue = .done
                    runStore.update(run.wrappedValue)
                    toast = "Run approved"
                }
                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep Sign-off", icon: "tray.and.arrow.down") {
                        run.signoff.signed.wrappedValue = true
                        run.signoff.date.wrappedValue = Date()
                        runStore.update(run.wrappedValue); toast = "Saved"
                    }
                    GhostButton(title: "Clear") {
                        run.signoff.wrappedValue = Signoff(); toast = "Cleared"
                    }
                }
                NavCard(icon: "doc.text.fill", title: "Open Reports", subtitle: "Generate a PDF report", tint: Theme.secondary) { ReportsExportScreen() }
            }
        }
    }

    private func dateString(_ d: Date) -> String {
        let f = DateFormatter(); f.dateStyle = .medium; f.timeStyle = .short
        return f.string(from: d)
    }
}

// Finger-drawn signature pad backed by [[CGPoint]]
struct SignaturePad: View {
    @Binding var strokes: [[CGPoint]]
    @State private var current: [CGPoint] = []

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12).fill(Color.white)
            RoundedRectangle(cornerRadius: 12).stroke(Theme.cardBorder, lineWidth: 1)
            // committed strokes
            ForEach(Array(strokes.enumerated()), id: \.offset) { _, stroke in
                StrokePath(points: stroke).stroke(Color(UIColor(rgb: 0x102A4A)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            }
            // live stroke
            StrokePath(points: current).stroke(Color(UIColor(rgb: 0x102A4A)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

            if strokes.isEmpty && current.isEmpty {
                Text("Sign here").font(.system(size: 13)).foregroundColor(Theme.textMuted)
            }
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in current.append(value.location) }
                .onEnded { _ in
                    if !current.isEmpty { strokes.append(current); current = [] }
                }
        )
    }
}

struct StrokePath: Shape {
    let points: [CGPoint]
    func path(in rect: CGRect) -> Path {
        var p = Path()
        guard let first = points.first else { return p }
        p.move(to: first)
        for pt in points.dropFirst() { p.addLine(to: pt) }
        return p
    }
}

import SwiftUI

// MARK: - 02. Run Photo Markup

struct RunPhotoMarkupScreen: View {
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil
    @State private var showPicker = false
    @State private var label = "Tree"
    @State private var severity = 2
    @State private var caption = ""

    var body: some View {
        RunGate { run in
            CalcContainer("Run Photo Markup", toast: $toast) {
                CalcSection("Photo the line", icon: "photo.fill") {
                    GeometryReader { geo in
                        ZStack {
                            if let data = run.wrappedValue.photo, let ui = UIImage(data: data) {
                                Image(uiImage: ui).resizable().scaledToFill()
                            } else {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12).fill(Theme.bgDepth)
                                    VStack(spacing: 6) {
                                        Image(systemName: "camera.fill").font(.system(size: 26)).foregroundColor(Theme.textMuted)
                                        Text("Tap below to add a photo, then tap to drop pins")
                                            .font(.system(size: 11)).foregroundColor(Theme.textMuted)
                                    }
                                }
                            }
                            // existing pins
                            ForEach(run.wrappedValue.markups) { m in
                                MarkupPin(label: m.label, tint: m.severity.tint)
                                    .position(x: geo.size.width * CGFloat(m.x), y: geo.size.height * CGFloat(m.y))
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0).onEnded { value in
                                let nx = min(max(0, value.location.x / geo.size.width), 1)
                                let ny = min(max(0, value.location.y / geo.size.height), 1)
                                var m = Markup(label: label, severityRaw: severity, caption: caption,
                                               x: Double(nx), y: Double(ny))
                                m.severityRaw = severity
                                run.markups.wrappedValue.append(m)
                                runStore.update(run.wrappedValue)
                                toast = "Pinned \(label)"
                            }
                        )
                    }
                    .frame(height: 200)

                    SecondaryButton(title: "Add Photo", icon: "camera.fill") { showPicker = true }
                }

                CalcSection("Markup details", icon: "mappin.and.ellipse") {
                    LabeledField(label: "Mark Obstacle", text: $label, placeholder: "Tree / Rock / Slope")
                    VStack(alignment: .leading, spacing: 7) {
                        Text("Severity").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                        SeverityPicker(severity: $severity)
                    }
                    LabeledField(label: "Caption", text: $caption, placeholder: "note")
                }

                if !run.wrappedValue.markups.isEmpty {
                    CalcSection("Pins (\(run.wrappedValue.markups.count))", icon: "list.bullet") {
                        ForEach(run.wrappedValue.markups) { m in
                            HStack {
                                Circle().fill(m.severity.tint).frame(width: 10, height: 10)
                                Text(m.label).font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.textPrimary)
                                Spacer()
                                Text("sev \(m.severity.label)").font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                                Button(action: {
                                    run.markups.wrappedValue.removeAll { $0.id == m.id }
                                    runStore.update(run.wrappedValue)
                                }) {
                                    Image(systemName: "trash").font(.system(size: 13)).foregroundColor(Theme.defect)
                                }
                            }
                        }
                    }
                }

                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep Markup", icon: "tray.and.arrow.down") {
                        runStore.update(run.wrappedValue); toast = "Saved"
                    }
                    GhostButton(title: "Clear Pins") {
                        run.markups.wrappedValue.removeAll(); runStore.update(run.wrappedValue); toast = "Cleared"
                    }
                }
                NavCard(icon: "line.diagonal", title: "Open Slope Handling",
                        subtitle: "Stepped or raked on a slope", tint: Theme.attention, fire: true) { SlopeHandlingScreen() }
            }
            .sheet(isPresented: $showPicker) {
                ImagePicker(sourceType: .photoLibrary) { data in
                    if let data = data { run.photo.wrappedValue = data; runStore.update(run.wrappedValue) }
                }
            }
        }
    }
}

struct MarkupPin: View {
    let label: String
    let tint: Color
    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: "mappin.circle.fill").font(.system(size: 24)).foregroundColor(tint)
                .background(Circle().fill(Color.white).frame(width: 14, height: 14))
            Text(label).font(.system(size: 9, weight: .bold)).foregroundColor(.white)
                .padding(.horizontal, 5).padding(.vertical, 2)
                .background(Capsule().fill(Color.black.opacity(0.55)))
        }
    }
}

struct SeverityPicker: View {
    @Binding var severity: Int
    var body: some View {
        HStack(spacing: 8) {
            ForEach(1...5, id: \.self) { i in
                Button(action: { withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { severity = i } }) {
                    Text("\(i)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(severity >= i ? Color(UIColor(rgb: 0x0E1B2C)) : Theme.textMuted)
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(severity >= i ? (Severity(rawValue: severity) ?? .three).tint : Theme.bgSoft))
                }
                .buttonStyle(ScaleButtonStyle(scale: 0.9))
            }
        }
    }
}

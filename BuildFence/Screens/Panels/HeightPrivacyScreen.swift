import SwiftUI

// MARK: - 09. Height & Privacy

struct HeightPrivacyScreen: View {
    @EnvironmentObject var runStore: RunStore
    @State private var toast: String? = nil

    var body: some View {
        RunGate { run in
            CalcContainer("Height & Privacy", toast: $toast) {
                CalcSection("Profile", icon: "ruler.fill") {
                    HeightProfile(height: run.wrappedValue.heightPrivacy.height,
                                  bottomGap: run.wrappedValue.heightPrivacy.bottomGap,
                                  privacy: run.wrappedValue.heightPrivacy.privacyLevel)
                        .frame(height: 130)
                    NumberField(label: "Fence Height", value: run.heightPrivacy.height, suffix: "m")
                    NumberField(label: "Bottom Gap", value: run.heightPrivacy.bottomGap, suffix: "m")
                    VStack(alignment: .leading, spacing: 7) {
                        Text("Privacy Level").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                        Slider(value: run.heightPrivacy.privacyLevel, in: 0...1)
                        Text("\(Int(run.wrappedValue.heightPrivacy.privacyLevel * 100))% solid")
                            .font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                    }
                    LabeledField(label: "Boundary Rule", text: run.heightPrivacy.boundaryRule, placeholder: "e.g. Agreed with neighbour, < 2 m")
                }

                CalcSection("Result", icon: "checkmark.seal.fill") {
                    ResultRow(label: "Above-ground height", value: String(format: "%.2f m", run.wrappedValue.heightPrivacy.height), tint: Theme.line)
                    ResultRow(label: "Bottom gap", value: String(format: "%.0f mm", run.wrappedValue.heightPrivacy.bottomGap * 1000), tint: Theme.secondary)
                    if run.wrappedValue.heightPrivacy.height > 2.0 {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.triangle.fill").foregroundColor(Theme.attention)
                            Text("Over 2 m often needs neighbour/planning agreement.").font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                        }
                    }
                }

                PrimaryButton(title: "Set Height", icon: "checkmark") { runStore.update(run.wrappedValue); toast = "Height set" }
                HStack(spacing: 12) {
                    SecondaryButton(title: "Keep Height", icon: "tray.and.arrow.down") { runStore.update(run.wrappedValue); toast = "Saved" }
                    GhostButton(title: "Clear") { run.heightPrivacy.wrappedValue = HeightPrivacy(); toast = "Reset" }
                }
                NavCard(icon: "wrench.and.screwdriver.fill", title: "Open Rail & Fixings", subtitle: "Rails, brackets, caps", tint: Theme.secondary) { RailFixingsScreen() }
            }
        }
    }
}

struct HeightProfile: View {
    let height: Double
    let bottomGap: Double
    let privacy: Double
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let ground = h - 16
            let fenceTop = max(16, ground - CGFloat(min(2.5, height) / 2.5) * (h - 30))
            let gapPx = CGFloat(min(0.3, bottomGap) / 0.3) * 18
            ZStack {
                Path { p in p.move(to: CGPoint(x: 10, y: ground)); p.addLine(to: CGPoint(x: w - 10, y: ground)) }
                    .stroke(Theme.textMuted, lineWidth: 2)
                // posts
                RoundedRectangle(cornerRadius: 2).fill(Theme.post).frame(width: 8, height: ground - fenceTop + 10).position(x: 30, y: (ground + fenceTop)/2)
                RoundedRectangle(cornerRadius: 2).fill(Theme.post).frame(width: 8, height: ground - fenceTop + 10).position(x: w - 30, y: (ground + fenceTop)/2)
                // panel
                RoundedRectangle(cornerRadius: 4).fill(Theme.line.opacity(0.25 + 0.5 * privacy))
                    .frame(width: w - 70, height: max(8, (ground - gapPx) - fenceTop))
                    .position(x: w/2, y: fenceTop + ((ground - gapPx) - fenceTop)/2)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4).stroke(Theme.line, lineWidth: 2)
                            .frame(width: w - 70, height: max(8, (ground - gapPx) - fenceTop))
                            .position(x: w/2, y: fenceTop + ((ground - gapPx) - fenceTop)/2)
                    )
                Text(String(format: "%.1f m", height)).font(.system(size: 11, weight: .bold)).foregroundColor(Theme.line).position(x: w/2, y: fenceTop - 8)
            }
        }
    }
}

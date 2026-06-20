import SwiftUI

// MARK: - "Walk the line" onboarding — 4 screens, each with a distinct interaction

enum StartMode: String, CaseIterable, Identifiable {
    case createNow = "Create Now"
    case useSample = "Use Sample"
    case startEmpty = "Start Empty"
    var id: String { rawValue }
}

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var runStore: RunStore

    @State private var page = 0

    // Collected selections
    @State private var fenceType: FenceType = .privacyPanel
    @State private var useFrequency: UseFrequency = .occasional
    @State private var spacingPref: SpacingPref = .standard
    @State private var runLength: Double = 20
    @State private var postMaterial: PostMaterial = .wood
    @State private var panelMaterial: PanelMaterial = .timber
    @State private var units: Units = .metric
    @State private var reminderStyle: String = "Quick Setup"
    @State private var startMode: StartMode = .createNow
    @State private var runTitle: String = "My Fence"
    @State private var priority: Priority = .normal

    @StateObject private var motion = MotionManager()

    private let pageCount = 4

    var body: some View {
        ZStack {
            Theme.bgGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar: Skip
                HStack {
                    Spacer()
                    Button(action: finish) {
                        Text("Skip")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Theme.textSecondary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                TabView(selection: $page) {
                    O1FenceType(fenceType: $fenceType, useFrequency: $useFrequency, spacingPref: $spacingPref).tag(0)
                    O2WalkLine(runLength: $runLength, spacingPref: $spacingPref, fenceType: fenceType).tag(1)
                    O3Material(postMaterial: $postMaterial, panelMaterial: $panelMaterial,
                               units: $units, reminderStyle: $reminderStyle, motion: motion).tag(2)
                    O4FirstRun(startMode: $startMode, runTitle: $runTitle, priority: $priority).tag(3)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))

                // Dots
                HStack(spacing: 8) {
                    ForEach(0..<pageCount, id: \.self) { i in
                        Capsule()
                            .fill(i == page ? Theme.primary : Theme.textMuted.opacity(0.4))
                            .frame(width: i == page ? 22 : 8, height: 8)
                            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: page)
                    }
                }
                .padding(.bottom, 14)

                // Bottom action
                HStack(spacing: 12) {
                    if page > 0 {
                        Button(action: { withAnimation { page -= 1 } }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(Theme.line)
                                .frame(width: 50, height: 50)
                                .background(Circle().stroke(Theme.line.opacity(0.5), lineWidth: 1.4))
                        }
                    }
                    PrimaryButton(title: primaryTitle, icon: page == pageCount - 1 ? "checkmark" : "arrow.right") {
                        if page < pageCount - 1 { withAnimation { page += 1 } }
                        else { finish() }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }
        .onAppear {
            // Seed from app defaults
            fenceType = appState.defaultFenceType
            spacingPref = appState.defaultSpacingPref
            units = appState.units
            motion.start()
        }
        .onDisappear { motion.stop() }
    }

    private var primaryTitle: String {
        switch page {
        case 0: return "Enter \(fenceType.rawValue)"
        case 1: return "Set the Run"
        case 2: return "Set Context"
        default: return "Create Run Record"
        }
    }

    private func finish() {
        // Persist onboarding selections to app prefs
        appState.defaultFenceType = fenceType
        appState.defaultSpacingPref = spacingPref
        appState.units = units
        appState.postMaterial = postMaterial
        appState.panelMaterial = panelMaterial
        appState.prefs.reminderStyle = reminderStyle

        // Create the first run depending on the chosen mode
        switch startMode {
        case .useSample:
            runStore.add(runStore.makeSampleRun())
        case .createNow:
            var run = runStore.makeRun(title: runTitle, type: fenceType, spacingPref: spacingPref,
                                       post: postMaterial, panel: panelMaterial, priority: priority)
            run.runLength = runLength
            runStore.recomputeSpacing(&run)
            runStore.recomputePanels(&run)
            runStore.recomputeConcrete(&run)
            runStore.add(run)
        case .startEmpty:
            break
        }

        motion.stop()
        withAnimation(.easeInOut(duration: 0.4)) { hasCompletedOnboarding = true }
    }
}

// MARK: - O1: Fence type (tap-to-trigger grow animation)

private struct O1FenceType: View {
    @Binding var fenceType: FenceType
    @Binding var useFrequency: UseFrequency
    @Binding var spacingPref: SpacingPref
    @State private var grow: CGFloat = 0.2
    @State private var tapped = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                OnboardHeader(title: "Fence Line Entry",
                              subtitle: "Turn a boundary into a clear fence plan.")

                // Tappable preview — tap to "grow" the section along the line
                FenceCard {
                    VStack(spacing: 10) {
                        GeometryReader { geo in
                            ZStack(alignment: .bottom) {
                                Path { p in
                                    p.move(to: CGPoint(x: 12, y: geo.size.height - 20))
                                    p.addLine(to: CGPoint(x: geo.size.width - 12, y: geo.size.height - 20))
                                }.stroke(Theme.line, style: StrokeStyle(lineWidth: 3, lineCap: .round))

                                HStack(alignment: .bottom, spacing: 6) {
                                    ForEach(0..<6, id: \.self) { _ in
                                        RoundedRectangle(cornerRadius: 3)
                                            .fill(sectionColor)
                                            .frame(height: (geo.size.height - 36) * grow)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.bottom, 20)
                            }
                        }
                        .frame(height: 120)

                        Text(tapped ? "Tap again to re-seat the \(fenceType.rawValue.lowercased())" : "Tap the preview to grow the section")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.textSecondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        tapped = true
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.55)) {
                            grow = grow > 0.7 ? 0.4 : 1.0
                        }
                    }
                }

                Text("Fence Type").fieldLabel()
                ChipRow(options: FenceType.allCases, title: { $0.rawValue }, selection: $fenceType, icon: { $0.iconName })
                    .onChange(of: fenceType) { _ in
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.6)) { grow = 1.0 }
                    }

                Text("Use Frequency").fieldLabel()
                ChipRow(options: UseFrequency.allCases, title: { $0.rawValue }, selection: $useFrequency)

                Text("Start Mode (Spacing)").fieldLabel()
                ChipRow(options: SpacingPref.allCases, title: { $0.rawValue }, selection: $spacingPref)
            }
            .padding(20)
        }
    }

    private var sectionColor: Color {
        switch fenceType {
        case .privacyPanel: return Theme.primary
        case .picket: return Theme.secondary
        case .ranchRail: return Theme.gate
        case .chainLink: return Theme.line
        }
    }
}

// MARK: - O2: Walk the line (drag to set the run)

private struct O2WalkLine: View {
    @Binding var runLength: Double
    @Binding var spacingPref: SpacingPref
    var fenceType: FenceType

    @State private var knobX: CGFloat = 0.6   // 0…1 of the canvas width

    private var computed: SpacingResult {
        SpacingEngine.compute(runLength: mappedLength,
                              desiredSpacing: SpacingEngine.desiredSpacing(for: fenceType, pref: spacingPref))
    }
    private var mappedLength: Double { 4 + Double(knobX) * 46 }   // 4…50 m

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                OnboardHeader(title: "Walk the Line",
                              subtitle: "Drop a start and an end — we'll space the posts.")

                FenceCard {
                    VStack(spacing: 14) {
                        GeometryReader { geo in
                            let w = geo.size.width
                            let baseY = geo.size.height * 0.6
                            let endX = 18 + (w - 36) * knobX
                            ZStack {
                                // line
                                Path { p in
                                    p.move(to: CGPoint(x: 18, y: baseY))
                                    p.addLine(to: CGPoint(x: endX, y: baseY))
                                }.stroke(Theme.line, style: StrokeStyle(lineWidth: 4, lineCap: .round))

                                // posts
                                ForEach(0..<computed.postCount, id: \.self) { i in
                                    let t = CGFloat(i) / CGFloat(max(1, computed.postCount - 1))
                                    let x = 18 + (endX - 18) * t
                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(Theme.post)
                                        .frame(width: 6, height: 34)
                                        .position(x: x, y: baseY - 17)
                                }

                                // start marker
                                Circle().fill(Theme.ok).frame(width: 16, height: 16).position(x: 18, y: baseY)
                                // end knob (draggable)
                                Circle().fill(Theme.primary)
                                    .frame(width: 26, height: 26)
                                    .overlay(Image(systemName: "arrow.left.and.right").font(.system(size: 11, weight: .bold)).foregroundColor(.white))
                                    .position(x: endX, y: baseY)
                                    .gesture(
                                        DragGesture(minimumDistance: 0)
                                            .onChanged { value in
                                                let nx = min(max(0, (value.location.x - 18) / (w - 36)), 1)
                                                knobX = nx
                                            }
                                    )
                            }
                        }
                        .frame(height: 130)

                        HStack {
                            StatPill(value: String(format: "%.1f m", mappedLength), label: "Run Length", tint: Theme.line)
                            StatPill(value: "\(computed.postCount)", label: "Posts", tint: Theme.primary)
                            StatPill(value: String(format: "%.2f m", computed.actualSpacing), label: "Spacing", tint: Theme.secondary)
                        }
                    }
                }

                Text("Spacing Pref").fieldLabel()
                ChipRow(options: SpacingPref.allCases, title: { $0.rawValue }, selection: $spacingPref)

                Text("Drag the orange knob to set the end point. Posts re-space evenly — no short last bay.")
                    .font(.system(size: 12))
                    .foregroundColor(Theme.textSecondary)
            }
            .padding(20)
        }
        .onChange(of: knobX) { _ in runLength = mappedLength }
        .onAppear { runLength = mappedLength }
    }
}

// MARK: - O3: Material & context (gyro parallax)

private struct O3Material: View {
    @Binding var postMaterial: PostMaterial
    @Binding var panelMaterial: PanelMaterial
    @Binding var units: Units
    @Binding var reminderStyle: String
    @ObservedObject var motion: MotionManager

    private let styles = ["Quick Setup", "Detailed Setup", "Photo First"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                OnboardHeader(title: "Material & Context",
                              subtitle: "Describe the materials and context.")

                // Parallax preview — layers shift with device tilt
                FenceCard(tint: Theme.bgDepth) {
                    ZStack {
                        Circle().fill(Theme.primary.opacity(0.18)).frame(width: 120, height: 120)
                            .offset(x: CGFloat(motion.roll) * 40, y: CGFloat(motion.pitch) * 30)
                        RoundedRectangle(cornerRadius: 6).fill(panelColor)
                            .frame(width: 120, height: 70)
                            .offset(x: CGFloat(motion.roll) * 22, y: CGFloat(motion.pitch) * 16)
                        RoundedRectangle(cornerRadius: 3).fill(Theme.post)
                            .frame(width: 12, height: 110)
                            .offset(x: CGFloat(motion.roll) * 10 - 70, y: CGFloat(motion.pitch) * 8)
                        RoundedRectangle(cornerRadius: 3).fill(Theme.post)
                            .frame(width: 12, height: 110)
                            .offset(x: CGFloat(motion.roll) * 10 + 70, y: CGFloat(motion.pitch) * 8)
                        Text("Tilt your phone")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(Theme.textSecondary)
                            .offset(y: 76)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 170)
                }

                Text("Post Material").fieldLabel()
                ChipRow(options: PostMaterial.allCases, title: { $0.rawValue }, selection: $postMaterial)

                Text("Panel Material").fieldLabel()
                ChipRow(options: PanelMaterial.allCases, title: { $0.rawValue }, selection: $panelMaterial)

                Text("Units").fieldLabel()
                ChipRow(options: Units.allCases, title: { $0.rawValue }, selection: $units)

                Text("Reminder Style").fieldLabel()
                ChipRow(options: styles, title: { $0 }, selection: $reminderStyle)
            }
            .padding(20)
        }
    }

    private var panelColor: Color {
        switch panelMaterial {
        case .timber: return Theme.gate
        case .composite: return Theme.primary
        case .vinyl: return Theme.cardAlt
        case .metal: return Theme.line
        }
    }
}

// MARK: - O4: First run record (long-press to commit)

private struct O4FirstRun: View {
    @Binding var startMode: StartMode
    @Binding var runTitle: String
    @Binding var priority: Priority
    @State private var pressProgress: CGFloat = 0
    @State private var committed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                OnboardHeader(title: "First Run Record",
                              subtitle: "Create one run now or start empty.")

                Text("Run Title").fieldLabel()
                LabeledField(label: "", text: $runTitle, placeholder: "e.g. Back garden")

                Text("Priority").fieldLabel()
                ChipRow(options: Priority.allCases, title: { $0.rawValue }, selection: $priority)

                Text("Start Mode").fieldLabel()
                VStack(spacing: 10) {
                    ForEach(StartMode.allCases) { mode in
                        Button(action: { withAnimation { startMode = mode } }) {
                            HStack {
                                Image(systemName: startMode == mode ? "largecircle.fill.circle" : "circle")
                                    .foregroundColor(startMode == mode ? Theme.primary : Theme.textMuted)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(mode.rawValue).font(.system(size: 15, weight: .semibold)).foregroundColor(Theme.textPrimary)
                                    Text(subtitle(mode)).font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                                }
                                Spacer()
                            }
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(startMode == mode ? Theme.cardAlt : Theme.card))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.cardBorder.opacity(0.5), lineWidth: 1))
                        }
                        .buttonStyle(ScaleButtonStyle(scale: 0.98))
                    }
                }

                // Long-press to commit (unique gesture)
                ZStack {
                    RoundedRectangle(cornerRadius: 14).fill(Theme.bgSoft)
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Theme.primary.opacity(0.25))
                        .scaleEffect(x: pressProgress, y: 1, anchor: .leading)
                    HStack(spacing: 8) {
                        Image(systemName: committed ? "checkmark.circle.fill" : "hand.point.up.left.fill")
                            .foregroundColor(committed ? Theme.ok : Theme.primary)
                        Text(committed ? "Locked in — hit the button below" : "Press & hold to confirm")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Theme.textPrimary)
                    }
                }
                .frame(height: 54)
                .gesture(
                    LongPressGesture(minimumDuration: 0.6)
                        .onChanged { _ in
                            withAnimation(.linear(duration: 0.6)) { pressProgress = 1 }
                        }
                        .onEnded { _ in
                            withAnimation(.spring()) { committed = true; pressProgress = 1 }
                        }
                )
            }
            .padding(20)
        }
    }

    private func subtitle(_ mode: StartMode) -> String {
        switch mode {
        case .createNow: return "Make a run from your picks"
        case .useSample: return "Load an L-shaped yard with a gate & slope"
        case .startEmpty: return "Just open the app, add runs later"
        }
    }
}

// MARK: - Shared onboarding header

private struct OnboardHeader: View {
    let title: String
    let subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 26, weight: .heavy))
                .foregroundColor(Theme.titleOnBg)
            Text(subtitle)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private extension Text {
    func fieldLabel() -> some View {
        self.font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textSecondary)
    }
}

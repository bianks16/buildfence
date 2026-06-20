import SwiftUI

// MARK: - Runs tab: run list + per-run tools

struct RunsHub: View {
    @EnvironmentObject var runStore: RunStore
    @EnvironmentObject var appState: AppState
    @State private var showNewRun = false

    var body: some View {
        NavigationView {
            ZStack {
                Theme.bgGradient.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        SectionHeader(title: "Runs", subtitle: "Every fence line you've planned")
                            .padding(.top, 8)

                        Button(action: { showNewRun = true }) {
                            HStack(spacing: 10) {
                                Image(systemName: "plus.circle.fill").font(.system(size: 20))
                                Text("New Run").fontWeight(.bold)
                                Spacer()
                            }
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(UIColor(rgb: 0x0E1B2C)))
                            .padding(.vertical, 15).padding(.horizontal, 16)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Theme.primaryGradient))
                            .shadow(color: Theme.primary.opacity(0.35), radius: 10, y: 5)
                        }
                        .buttonStyle(ScaleButtonStyle())

                        if runStore.runs.isEmpty {
                            emptyState
                        } else {
                            ForEach(runStore.runs) { run in
                                NavigationLink(destination: RunDetailScreen(runID: run.id)) {
                                    RunCard(run: run, isActive: run.id == runStore.activeRunID)
                                }
                                .buttonStyle(ScaleButtonStyle(scale: 0.98))
                                .simultaneousGesture(TapGesture().onEnded { runStore.setActive(run) })
                            }

                            Text("Run Tools — active run")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(Theme.textSecondary)
                                .padding(.top, 6)

                            NavCard(icon: "ruler.fill", title: "Run Dimension Capture",
                                    subtitle: "Length, terrain, boundary side", tint: Theme.line) { RunDimensionScreen() }
                            NavCard(icon: "photo.fill", title: "Run Photo Markup",
                                    subtitle: "Mark obstacles & slope on a photo", tint: Theme.gate) { RunPhotoMarkupScreen() }
                            NavCard(icon: "square.dashed", title: "Boundary & Setback",
                                    subtitle: "Property line + setback", tint: Theme.line) { BoundaryScreen() }
                            NavCard(icon: "square.grid.2x2.fill", title: "Layout Board",
                                    subtitle: "Top-down plan of the whole line", tint: Theme.primary) { LayoutBoardScreen() }
                            NavCard(icon: "exclamationmark.triangle.fill", title: "Defect Note",
                                    subtitle: "Log leaning posts, rot, loose panels", tint: Theme.defect) { DefectNoteScreen() }
                            NavCard(icon: "list.number", title: "Build Sequence",
                                    subtitle: "Right order, concrete-cure gated", tint: Theme.secondary, fire: true) { BuildSequenceScreen() }
                            NavCard(icon: "signature", title: "Approval Sign-off",
                                    subtitle: "Review evidence, record a decision", tint: Theme.ok) { ApprovalScreen() }
                        }

                        Color.clear.frame(height: 90)
                    }
                    .padding(.horizontal, 18)
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .sheet(isPresented: $showNewRun) {
            NewRunSheet().environmentObject(runStore).environmentObject(appState)
        }
    }

    private var emptyState: some View {
        FenceCard {
            VStack(spacing: 10) {
                Image(systemName: "map").font(.system(size: 38)).foregroundColor(Theme.primary.opacity(0.7))
                Text("No runs yet").font(.system(size: 16, weight: .bold)).foregroundColor(Theme.textPrimary)
                Text("Tap New Run to walk your first fence line.")
                    .font(.system(size: 13)).foregroundColor(Theme.textSecondary).multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
        }
    }
}

// MARK: Run card

struct RunCard: View {
    let run: FenceRun
    var isActive: Bool
    var body: some View {
        FenceCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(run.title).font(.system(size: 17, weight: .bold)).foregroundColor(Theme.textPrimary)
                        Text(run.fenceType.rawValue).font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                    }
                    Spacer()
                    StatusBadge(text: run.status.rawValue, tint: run.status.tint)
                }
                FenceLineView(postCount: max(2, run.postCount), showConcrete: true)
                    .frame(height: 60)
                HStack(spacing: 18) {
                    miniStat("\(run.postCount)", "posts")
                    miniStat(String(format: "%.0f m", run.runLength), "run")
                    miniStat("\(run.gates.count)", "gates")
                    if isActive { StatusBadge(text: "Active", tint: Theme.primary) }
                }
            }
        }
    }
    private func miniStat(_ v: String, _ l: String) -> some View {
        HStack(spacing: 4) {
            Text(v).font(.system(size: 14, weight: .bold)).foregroundColor(Theme.primary)
            Text(l).font(.system(size: 11)).foregroundColor(Theme.textMuted)
        }
    }
}

// MARK: New run sheet

struct NewRunSheet: View {
    @EnvironmentObject var runStore: RunStore
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode

    @State private var title = "New Run"
    @State private var type: FenceType = .privacyPanel
    @State private var spacing: SpacingPref = .standard
    @State private var priority: Priority = .normal
    @State private var length: Double = 20

    var body: some View {
        ZStack {
            Theme.bgGradient.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("New Run").font(.system(size: 24, weight: .heavy)).foregroundColor(Theme.titleOnBg).padding(.top, 10)

                    FenceCard {
                        VStack(alignment: .leading, spacing: 14) {
                            LabeledField(label: "Run Title", text: $title, placeholder: "e.g. Back garden")
                            NumberField(label: "Run Length (m)", value: $length, suffix: "m")
                            EnumPicker(label: "Fence Type", options: FenceType.allCases, title: { $0.rawValue }, selection: $type)
                            EnumPicker(label: "Spacing", options: SpacingPref.allCases, title: { $0.rawValue }, selection: $spacing)
                            EnumPicker(label: "Priority", options: Priority.allCases, title: { $0.rawValue }, selection: $priority)
                        }
                    }

                    PrimaryButton(title: "Create Run", icon: "checkmark") {
                        var run = runStore.makeRun(title: title, type: type, spacingPref: spacing,
                                                   post: appState.postMaterial, panel: appState.panelMaterial, priority: priority)
                        run.runLength = length
                        runStore.recomputeSpacing(&run)
                        runStore.recomputePanels(&run)
                        runStore.recomputeConcrete(&run)
                        runStore.add(run)
                        presentationMode.wrappedValue.dismiss()
                    }
                    GhostButton(title: "Cancel") { presentationMode.wrappedValue.dismiss() }
                }
                .padding(.horizontal, 18)
            }
        }
    }
}

import SwiftUI
import Combine

// MARK: - The single source of truth for all fence runs

final class RunStore: ObservableObject {

    @Published var runs: [FenceRun] { didSet { persist() } }
    @Published var activeRunID: UUID?

    init() {
        self.runs = Persistence.load([FenceRun].self, key: StoreKeys.runs) ?? []
        self.activeRunID = runs.first?.id
    }

    private func persist() {
        Persistence.save(runs, key: StoreKeys.runs)
    }

    // MARK: CRUD

    func add(_ run: FenceRun) {
        var r = run
        r.updatedAt = Date()
        runs.insert(r, at: 0)
        activeRunID = r.id
    }

    func update(_ run: FenceRun) {
        guard let idx = runs.firstIndex(where: { $0.id == run.id }) else { return }
        var r = run
        r.updatedAt = Date()
        runs[idx] = r
    }

    func delete(_ run: FenceRun) {
        runs.removeAll { $0.id == run.id }
        if activeRunID == run.id { activeRunID = runs.first?.id }
    }

    func delete(at offsets: IndexSet) {
        let ids = offsets.map { runs[$0].id }
        runs.remove(atOffsets: offsets)
        if let active = activeRunID, ids.contains(active) { activeRunID = runs.first?.id }
    }

    func duplicate(_ run: FenceRun) {
        var copy = run
        copy.id = UUID()
        copy.title = run.title + " copy"
        copy.createdAt = Date()
        copy.updatedAt = Date()
        runs.insert(copy, at: 0)
        activeRunID = copy.id
    }

    func clearAll() {
        runs.removeAll()
        activeRunID = nil
    }

    // MARK: Active run access

    var activeRun: FenceRun? {
        guard let id = activeRunID else { return runs.first }
        return runs.first { $0.id == id } ?? runs.first
    }

    /// A binding to the active run so detail screens edit it live.
    func binding(for id: UUID) -> Binding<FenceRun>? {
        guard let idx = runs.firstIndex(where: { $0.id == id }) else { return nil }
        return Binding(
            get: { self.runs[idx] },
            set: { newValue in
                guard let i = self.runs.firstIndex(where: { $0.id == id }) else { return }
                var v = newValue
                v.updatedAt = Date()
                self.runs[i] = v
            }
        )
    }

    func setActive(_ run: FenceRun) { activeRunID = run.id }

    // MARK: Engine application — recompute & store results onto a run

    func recomputeSpacing(_ run: inout FenceRun) {
        run.desiredSpacing = SpacingEngine.desiredSpacing(for: run.fenceType, pref: run.spacingPref)
        if run.desiredSpacing <= 0 { run.desiredSpacing = run.fenceType.defaultSpacing }
        let r = SpacingEngine.compute(runLength: run.runLength, desiredSpacing: run.desiredSpacing)
        run.postCount = r.postCount
        run.actualSpacing = r.actualSpacing
        run.endAdjust = r.remnantAvoided
    }

    func recomputePanels(_ run: inout FenceRun) {
        if run.postCount < 2 { recomputeSpacing(&run) }
        let res = PanelPicketEngine.compute(sectionType: run.sectionType,
                                            sectionCount: run.sectionCount,
                                            sectionWidth: run.actualSpacing,
                                            picketWidth: run.picketWidth,
                                            gap: run.picketGap)
        run.panelsOrPickets = res.totalUnits
        if res.sectionType == .picket { run.picketGap = res.actualGap }
    }

    func recomputeConcrete(_ run: inout FenceRun) {
        let c = ConcreteEngine.compute(fenceHeight: run.heightPrivacy.height,
                                       soil: run.soil,
                                       postCount: run.postCount)
        run.postHole.depth = c.depth
        run.postHole.diameter = c.diameter
        run.postHole.concretePerHole = c.volumePerHole
    }

    func recomputeRailFixings(_ run: inout FenceRun) {
        let rf = RailFixingEngine.compute(railsPerSection: run.railFixings.railsPerSection,
                                          sectionCount: run.sectionCount,
                                          postCount: run.postCount,
                                          picketCount: run.sectionType == .picket ? run.panelsOrPickets : 0)
        run.railFixings.brackets = rf.brackets
        run.railFixings.screws = rf.screws
        run.railFixings.postCaps = rf.postCaps
    }

    func rebuildBuildSequence(_ run: inout FenceRun) {
        if run.buildSteps.isEmpty {
            run.buildSteps = BuildSequenceEngine.steps(for: run)
        }
    }

    /// Run every engine in order — used by "Use Sample" and material/cost screens.
    func recomputeAll(_ run: inout FenceRun) {
        recomputeSpacing(&run)
        recomputePanels(&run)
        recomputeConcrete(&run)
        recomputeRailFixings(&run)
        run.materials = MaterialEngine.build(for: run)
        rebuildBuildSequence(&run)
    }

    // MARK: Sample / empty run builders

    func makeRun(title: String, type: FenceType, spacingPref: SpacingPref,
                 post: PostMaterial, panel: PanelMaterial, priority: Priority) -> FenceRun {
        var run = FenceRun()
        run.title = title.isEmpty ? "New Run" : title
        run.fenceType = type
        run.spacingPref = spacingPref
        run.sectionType = type.isPanelStyle ? .panel : .picket
        run.priority = priority
        recomputeSpacing(&run)
        recomputePanels(&run)
        recomputeConcrete(&run)
        return run
    }

    /// The L-shaped sample with a gate and a slope, loaded by "Use Sample".
    func makeSampleRun() -> FenceRun {
        var run = FenceRun()
        run.title = "Sample — L-shaped yard"
        run.fenceType = .privacyPanel
        run.sectionType = .panel
        run.runLength = 32
        run.terrain = .slope
        run.cornerPosts = 1
        run.endPosts = 2
        run.soil = .clay
        run.slope = SlopeConfig(slopePercent: 8, method: .stepped, stepHeight: 0.15, sectionAdjust: 0)
        run.heightPrivacy = HeightPrivacy(height: 1.8, bottomGap: 0.05, boundaryRule: "Agreed with neighbour", privacyLevel: 0.85)
        run.boundary = Boundary(lineNote: "South fence line", setback: 0.1, side: .south)
        run.gates = [Gate(name: "Drive gate", width: 3.0, leaf: .double, swing: .inward, hardwareNote: "Heavy hinges + drop bolt", position: 0.7)]
        run.priority = .high
        run.status = .inProgress
        recomputeAll(&run)
        return run
    }
}

import Foundation

// MARK: - Correct build order, with panels gate-locked until concrete cures

enum BuildSequenceEngine {

    /// Generate the canonical build steps. Panel/gate steps stay locked until the
    /// "set posts" step is done AND the cure wait has elapsed.
    static func steps(for run: FenceRun) -> [BuildStep] {
        let cure = max(1, run.cureDays)
        return [
            BuildStep(index: 0, title: "Mark out the line",
                      detail: "String the run, mark every post at \(fmt(run.actualSpacing)) m."),
            BuildStep(index: 1, title: "Dig post holes",
                      detail: "\(run.postCount) holes, \(fmt(run.postHole.depth)) m deep."),
            BuildStep(index: 2, title: "Set posts in concrete",
                      detail: "Plumb each post, brace, pour concrete."),
            BuildStep(index: 3, title: "Cure wait (\(cure) days)",
                      detail: "Let the footings reach strength before loading.", isLocked: false),
            BuildStep(index: 4, title: "Fit rails / framework",
                      detail: "\(run.railFixings.railsPerSection) rails per bay.", isLocked: true),
            BuildStep(index: 5, title: "Hang panels / pickets",
                      detail: "\(run.panelsOrPickets) \(run.sectionType == .panel ? "panels" : "pickets") with even gaps.", isLocked: true),
            BuildStep(index: 6, title: "Hang gates",
                      detail: run.hasGate ? "\(run.gates.count) gate(s) + hardware." : "No gates on this run.", isLocked: true)
        ]
    }

    /// Re-evaluate which steps should be locked given current completion + cure flag.
    static func relock(_ steps: [BuildStep], cureDone: Bool) -> [BuildStep] {
        let postsSet = steps.first(where: { $0.index == 2 })?.isDone ?? false
        return steps.map { step in
            var s = step
            if step.index >= 4 {
                s.isLocked = !(postsSet && cureDone)
            }
            return s
        }
    }

    private static func fmt(_ v: Double) -> String {
        if v == v.rounded() { return String(Int(v)) }
        return String(format: "%.2f", v)
    }
}

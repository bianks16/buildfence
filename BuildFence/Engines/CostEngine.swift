import Foundation

// MARK: - Cost estimate from materials + gates + labor

struct UnitPrices {
    var post: Double = 18
    var panel: Double = 42
    var picket: Double = 3.5
    var rail: Double = 9
    var bracket: Double = 1.2
    var screw: Double = 0.05
    var postCap: Double = 2.5
    var concreteBag: Double = 6
    var gateKit: Double = 65
}

struct CostResult {
    var lines: [CostLine]
    var subtotal: Double
    var reserve: Double
    var total: Double
}

enum CostEngine {

    /// Compute a priced breakdown for the run. Quantities come from the material engine.
    static func compute(for run: FenceRun, prices: UnitPrices = UnitPrices()) -> CostResult {
        var lines: [CostLine] = []

        let rf = RailFixingEngine.compute(railsPerSection: run.railFixings.railsPerSection,
                                          sectionCount: run.sectionCount,
                                          postCount: run.postCount,
                                          picketCount: run.sectionType == .picket ? run.panelsOrPickets : 0)

        let c = ConcreteEngine.compute(fenceHeight: run.heightPrivacy.height,
                                       soil: run.soil,
                                       postCount: run.postCount,
                                       overrideDepth: run.postHole.depth > 0 ? run.postHole.depth : nil,
                                       overrideDiameter: run.postHole.diameter > 0 ? run.postHole.diameter : nil)

        lines.append(CostLine(label: "Posts (\(run.postCount))", amount: Double(run.postCount) * prices.post))

        if run.sectionType == .panel {
            lines.append(CostLine(label: "Panels (\(run.panelsOrPickets))", amount: Double(run.panelsOrPickets) * prices.panel))
        } else {
            lines.append(CostLine(label: "Pickets (\(run.panelsOrPickets))", amount: Double(run.panelsOrPickets) * prices.picket))
        }

        lines.append(CostLine(label: "Rails (\(rf.rails))", amount: Double(rf.rails) * prices.rail))
        lines.append(CostLine(label: "Fixings", amount: Double(rf.brackets) * prices.bracket + Double(rf.screws) * prices.screw + Double(rf.postCaps) * prices.postCap))
        lines.append(CostLine(label: "Concrete (\(c.totalBags) bags)", amount: Double(c.totalBags) * prices.concreteBag))

        if run.hasGate {
            lines.append(CostLine(label: "Gates (\(run.gates.count))", amount: Double(run.gates.count) * prices.gateKit))
        }

        if run.laborCost > 0 {
            lines.append(CostLine(label: "Labor", amount: run.laborCost))
        }

        let subtotal = lines.reduce(0) { $0 + $1.amount }
        let reserve = subtotal * (max(0, run.reservePercent) / 100.0)
        let total = subtotal + reserve

        return CostResult(lines: lines, subtotal: subtotal, reserve: reserve, total: total)
    }
}

import Foundation

// MARK: - Full bill of materials for a run (with a waste reserve)

enum MaterialEngine {

    /// Build the complete material list, padding consumables by the reserve %.
    static func build(for run: FenceRun) -> [MaterialItem] {
        var items: [MaterialItem] = []
        let reserve = 1.0 + max(0, run.reservePercent) / 100.0

        // Posts (standard + special split out as a note)
        let posts = run.postCount
        items.append(MaterialItem(name: "Posts", quantity: Double(posts), unit: "pcs",
                                  note: "incl. \(run.totalSpecialPosts) reinforced (corner/end/gate)"))

        // Panels or pickets
        if run.sectionType == .panel {
            items.append(MaterialItem(name: "Panels", quantity: ceilQty(Double(run.panelsOrPickets) * reserve),
                                      unit: "pcs", note: run.fenceType.rawValue))
        } else {
            items.append(MaterialItem(name: "Pickets", quantity: ceilQty(Double(run.panelsOrPickets) * reserve),
                                      unit: "pcs", note: "with even gap"))
        }

        // Rails & fixings
        let rf = RailFixingEngine.compute(railsPerSection: run.railFixings.railsPerSection,
                                          sectionCount: run.sectionCount,
                                          postCount: run.postCount,
                                          picketCount: run.sectionType == .picket ? run.panelsOrPickets : 0)
        items.append(MaterialItem(name: "Rails", quantity: Double(rf.rails), unit: "pcs"))
        items.append(MaterialItem(name: "Brackets", quantity: ceilQty(Double(rf.brackets) * reserve), unit: "pcs"))
        items.append(MaterialItem(name: "Screws", quantity: ceilQty(Double(rf.screws) * reserve), unit: "pcs"))
        items.append(MaterialItem(name: "Post caps", quantity: Double(rf.postCaps), unit: "pcs"))

        // Concrete
        let c = ConcreteEngine.compute(fenceHeight: run.heightPrivacy.height,
                                       soil: run.soil,
                                       postCount: run.postCount,
                                       overrideDepth: run.postHole.depth > 0 ? run.postHole.depth : nil,
                                       overrideDiameter: run.postHole.diameter > 0 ? run.postHole.diameter : nil)
        items.append(MaterialItem(name: "Concrete", quantity: roundQty(c.totalVolume), unit: "m³",
                                  note: "\(c.totalBags) bags (20 kg)"))

        // Gate hardware
        if run.hasGate {
            let g = GateEngine.totals(for: run.gates)
            items.append(MaterialItem(name: "Hinges", quantity: Double(g.hinges), unit: "pcs", note: "gates"))
            items.append(MaterialItem(name: "Latches", quantity: Double(g.latches), unit: "pcs"))
            if g.dropBolts > 0 {
                items.append(MaterialItem(name: "Drop bolts", quantity: Double(g.dropBolts), unit: "pcs"))
            }
        }

        return items
    }

    private static func ceilQty(_ v: Double) -> Double { (v).rounded(.up) }
    private static func roundQty(_ v: Double) -> Double { (v * 100).rounded() / 100 }
}
